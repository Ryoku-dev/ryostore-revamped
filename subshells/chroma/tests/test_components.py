"""Validate the independent component and recorded native-media contract."""
import json
from pathlib import Path
import tomllib
import unittest

ITEM = Path(__file__).resolve().parents[1]


class ComponentContract(unittest.TestCase):
    def test_focused_bar_entry(self):
        metadata = tomllib.loads((ITEM / "item.toml").read_text())
        shell = metadata["shell"]
        self.assertEqual(shell["entry"], "qml/bar/Main.qml")
        self.assertTrue(shell["standaloneBar"])
        self.assertNotIn("barEntry", shell)
        self.assertNotIn("preset", shell)
        self.assertNotIn("dock", metadata.get("provides", {}))
        self.assertTrue(metadata["downloadPaused"])

    def test_native_unload_evidence(self):
        evidence = json.loads((ITEM / "screenshots/capture.json").read_text())
        self.assertTrue(evidence["passed"])
        self.assertFalse(evidence["initial"]["launcher"])
        self.assertFalse(any(evidence["unloadedAll"]["report"]["resources"].values()))
        self.assertEqual([row["namespace"] for row in evidence["unloadedAll"]["layers"]], ["bar-native-wallpaper"])

    def test_declared_media_exists(self):
        metadata = tomllib.loads((ITEM / "item.toml").read_text())
        paths = [*metadata["screenshots"], *metadata["shell"]["barScreenshots"]]
        for contribution in metadata.get("provides", {}).get("launcher", []):
            paths.extend(contribution["screenshots"])
            self.assertTrue((ITEM / contribution["entry"]).is_file())
            self.assertTrue((ITEM / contribution["preview"]).is_file())
            evidence = json.loads((ITEM / "screenshots/launcher-capture.json").read_text())
            self.assertFalse(evidence["initial"]["bar"])
            self.assertTrue(evidence["initial"]["launcher"]["shown"])
            self.assertEqual(evidence["states"]["launcher-search"]["report"]["launcher"]["query"], "term")
        for path in paths:
            self.assertTrue((ITEM / path).is_file(), path)


if __name__ == "__main__":
    unittest.main()
