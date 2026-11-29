from __future__ import annotations

import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream.merge import merge_bytes, plan_update
from ryostore_tools.upstream.model import Integration, UpstreamError


class Source:
    def __init__(self, before, after, changes=None):
        self.before, self.after = before, after
        self.head = "b" * 40
        self._changes = changes

    def ancestor(self, old, new):
        return True

    def changes(self, old, new):
        if self._changes is not None:
            return self._changes
        return [{"status": "M" if p in self.before and p in self.after else "A" if p in self.after else "D", "old": p, "new": p}
                for p in sorted(self.before.keys() | self.after.keys()) if self.before.get(p) != self.after.get(p)]

    def read(self, revision, path):
        return (self.before if revision == "a" * 40 else self.after).get(path)

    def commits(self, old, new):
        return [{"sha": "c" * 40, "author": "Upstream Contributor", "subject": "Improve clock", "url": "https://github.com/example/shell/commit/" + "c" * 40}]


class UpstreamTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.item = self.root / "subshells/test-shell"
        (self.item / "qml").mkdir(parents=True)
        self.config = {"schema": 1, "enabled": True, "reason": "", "repository": "example/shell", "branch": "main", "revision": "a" * 40,
                       "roots": ["src/"], "mappings": {"src/Clock.qml": "qml/Clock.qml"}, "protected": [], "excluded": {}, "bindingSources": []}

    def tearDown(self):
        self.temp.cleanup()

    def plan(self, source, ours=b"header\nlocal\nfooter\n"):
        (self.item / "qml/Clock.qml").write_bytes(ours)
        return plan_update(self.item, Integration.parse(self.config), source)

    def test_three_way_retains_disjoint_local_contribution(self):
        merged, problem = merge_bytes(b"top\n1\n2\n3\nbase\nend\n", b"top\n1\n2\n3\nRyoku\nend\n", b"new top\n1\n2\n3\nbase\nend\n")
        self.assertIsNone(problem)
        self.assertEqual(merged, b"new top\n1\n2\n3\nRyoku\nend\n")

    def test_conflict_is_transactional_and_pin_does_not_advance(self):
        source = Source({"src/Clock.qml": b"header\nbase\nfooter\n"}, {"src/Clock.qml": b"header\nupstream\nfooter\n"})
        result = self.plan(source)
        self.assertTrue(result.blockers)
        self.assertEqual(result.writes, {})
        self.assertEqual(result.revision, "a" * 40)
        self.assertEqual((self.item / "qml/Clock.qml").read_bytes(), b"header\nlocal\nfooter\n")

    def test_protected_adapter_is_reported_never_overwritten(self):
        self.config["protected"] = ["qml/Clock.qml"]
        result = self.plan(Source({"src/Clock.qml": b"old"}, {"src/Clock.qml": b"new"}))
        self.assertIn("protected", " ".join(result.blockers).lower())
        self.assertFalse(result.writes)

    def test_new_unmapped_file_is_not_silently_dropped(self):
        result = self.plan(Source({}, {"src/New.qml": b"Item {}"}))
        self.assertIn("unmapped", " ".join(result.blockers).lower())

    def test_shortcut_added_to_previously_ordinary_ui_is_not_silently_merged(self):
        result = self.plan(Source({"src/Clock.qml": b"Item {}\n"}, {"src/Clock.qml": b'Item {\n Style.Shortcut { name: "override" }\n}\n'}), b"Item {}\n")
        self.assertIn("shortcut", " ".join(result.blockers).lower())
        self.assertFalse(result.writes)

    def test_reviewed_ledger_does_not_authorize_registering_a_reserved_qml_chord(self):
        import hashlib
        from ryostore_tools.keybindings import RESERVED, binding_inventory
        content = b'Item {\n Shortcut { sequence: "Meta+W" }\n}\n'
        inventory = binding_inventory("src/Clock.qml", content)
        bindings = [dict(id=v["id"], chord=k, command=v["command"], status="platform", reason="Ryoku owns it") for k, v in RESERVED.items()]
        for row in inventory:
            bindings.append({"id": "extra-" + row["id"], "sourceId": row["id"], "chord": "SUPER+W", "command": RESERVED["SUPER+W"]["command"], "status": "platform", "reason": "Claimed reviewed"})
        (self.item / "data").mkdir()
        (self.item / "data/keybindings.json").write_text(json.dumps({"schema": 1, "sources": [{"path": "src/Clock.qml", "sha256": hashlib.sha256(content).hexdigest(), "inventory": inventory}], "bindings": bindings}))
        result = self.plan(Source({"src/Clock.qml": b"Item {}\n"}, {"src/Clock.qml": content}), b"Item {}\n")
        self.assertIn("reserved", " ".join(result.blockers).lower())
        self.assertFalse(result.writes)

    def test_empty_sway_inventory_cannot_advance_a_reviewed_pin(self):
        import hashlib
        from ryostore_tools.keybindings import RESERVED
        before, incoming = b'# keymap\n', b'bindsym $mod+W exec upstream-wallpaper\n'
        self.config["mappings"] = {"config/sway/keybinds": "data/sway-keybinds"}
        self.config["bindingSources"] = ["config/sway/keybinds"]
        (self.item / "data").mkdir()
        (self.item / "data/sway-keybinds").write_bytes(before)
        bindings = [dict(id=v["id"], chord=k, command=v["command"], status="platform", reason="Ryoku owns it") for k, v in RESERVED.items()]
        (self.item / "data/keybindings.json").write_text(json.dumps({"schema": 1, "sources": [{"path": "config/sway/keybinds", "sha256": hashlib.sha256(incoming).hexdigest(), "inventory": []}], "bindings": bindings}))
        result = plan_update(self.item, Integration.parse(self.config), Source({"config/sway/keybinds": before}, {"config/sway/keybinds": incoming}))
        self.assertEqual(result.revision, "a" * 40)
        self.assertTrue(result.blockers)
        self.assertFalse(result.writes)

    def test_deleted_locally_changed_file_is_a_conflict(self):
        result = self.plan(Source({"src/Clock.qml": b"upstream"}, {}), b"local contribution")
        self.assertTrue(result.blockers)
        self.assertTrue((self.item / "qml/Clock.qml").exists())

    def test_matching_delete_is_planned_without_touching_source(self):
        result = self.plan(Source({"src/Clock.qml": b"same"}, {}), b"same")
        self.assertFalse(result.blockers)
        self.assertEqual(result.writes, {"qml/Clock.qml": None})
        self.assertTrue((self.item / "qml/Clock.qml").exists())

    def test_authors_and_commit_links_are_kept(self):
        result = self.plan(Source({"src/Clock.qml": b"same"}, {"src/Clock.qml": b"new"}), b"same")
        self.assertEqual(result.commits[0]["author"], "Upstream Contributor")
        self.assertIn("/commit/", result.commits[0]["url"])

    def test_disabled_caelestia_refuses_updates(self):
        self.config.update(enabled=False, reason="Awaiting repair and owner testing")
        result = self.plan(Source({"src/Clock.qml": b"same"}, {"src/Clock.qml": b"new"}))
        self.assertTrue(result.disabled)
        self.assertFalse(result.writes)
        self.assertEqual(result.commits, [])

    def test_rewritten_upstream_is_blocked(self):
        source = Source({}, {})
        source.ancestor = lambda old, new: False
        result = self.plan(source)
        self.assertIn("history", " ".join(result.blockers))

    def test_source_map_rejects_escape_and_owned_metadata(self):
        for value in ["../outside", "item.toml", "NOTICE", "data/upstream/integration.json", "qml/../Scene.qml"]:
            with self.subTest(value=value):
                self.config["mappings"] = {"src/A.qml": value}
                with self.assertRaises(UpstreamError):
                    Integration.parse(self.config)

    def test_malformed_policy_fields_have_actionable_errors(self):
        for key, value in [("repository", []), ("revision", None), ("roots", [None]), ("mappings", {"src/A": {}}), ("schema", True)]:
            with self.subTest(key=key):
                changed = dict(self.config, **{key: value})
                with self.assertRaises(UpstreamError):
                    Integration.parse(changed)

    def test_symlinked_local_parent_is_refused(self):
        outside = self.root / "outside"
        outside.mkdir()
        (self.item / "qml/link").symlink_to(outside, target_is_directory=True)
        self.config["mappings"] = {"src/Clock.qml": "qml/link/Clock.qml"}
        with self.assertRaises(UpstreamError):
            plan_update(self.item, Integration.parse(self.config), Source({"src/Clock.qml": b"a"}, {"src/Clock.qml": b"b"}))

    def test_renamed_file_is_announced_for_mapping_review(self):
        result = self.plan(Source({"src/Clock.qml": b"same"}, {"src/New.qml": b"same"}, [{"status": "R100", "old": "src/Clock.qml", "new": "src/New.qml"}]))
        self.assertTrue(result.blockers)
        self.assertIn("rename", " ".join(result.blockers).lower())


if __name__ == "__main__":
    unittest.main()
