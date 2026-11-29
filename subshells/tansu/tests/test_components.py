"""Tansu's public component and compatibility contract."""
from pathlib import Path
import tomllib
import unittest

ITEM = Path(__file__).resolve().parents[1]


class ComponentContract(unittest.TestCase):
    def setUp(self):
        self.item = tomllib.loads((ITEM / "item.toml").read_text())

    def test_only_real_components_are_declared(self):
        shell = self.item["shell"]
        self.assertEqual(shell["barEntry"], "qml/bar/Main.qml")
        self.assertNotEqual(shell["entry"], shell["barEntry"])
        self.assertTrue(shell["standaloneBar"])
        self.assertEqual(shell["owns"], [])
        self.assertEqual(shell["subshellOwns"], ["notifications"])
        self.assertTrue(shell["settings"]["requiresSubshell"])
        self.assertEqual(set(self.item["provides"]), {"launcher"})
        launcher, = self.item["provides"]["launcher"]
        self.assertEqual(shell["preset"], {"launcher": launcher["id"]})
        for entry in (shell["entry"], shell["barEntry"], launcher["entry"], launcher["preview"]):
            self.assertTrue((ITEM / entry).is_file(), entry)

    def test_downloads_wait_for_current_measurements_and_owner(self):
        self.assertTrue(self.item.get("downloadPaused"))
        self.assertIn("measurements", self.item["downloadPauseReason"])
        self.assertIn("owner", self.item["downloadPauseReason"])

    def test_the_existing_settings_file_has_one_owner(self):
        owners = [path for path in (ITEM / "qml").rglob("*.qml")
                  if "FileView {" in path.read_text() and '"/ryoku/subshells/tansu/config.json"' in path.read_text()]
        self.assertEqual(owners, [ITEM / "qml/shared/services/SettingsService.qml"])

    def test_component_imports_do_not_reach_sibling_entries(self):
        bar = (ITEM / "qml/bar/Main.qml").read_text()
        launcher = (ITEM / "qml/launcher/Main.qml").read_text()
        self.assertNotIn("QuickPanel {", bar)
        self.assertNotIn("LauncherFace {", bar)
        self.assertNotIn("QuickPanel {", launcher)
        self.assertNotIn("Bar {", launcher)


if __name__ == "__main__":
    unittest.main()
