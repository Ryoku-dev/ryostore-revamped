"""Gokko's public package contract; runtime checks live in the QML harness."""
import pathlib
import tomllib
import unittest

ITEM = pathlib.Path(__file__).resolve().parents[1]


class ComponentContract(unittest.TestCase):
    def setUp(self):
        self.item = tomllib.loads((ITEM / "item.toml").read_text())

    def test_bundle_has_independent_bar_dock_and_launcher(self):
        shell = self.item["shell"]
        self.assertNotEqual(shell["entry"], shell["barEntry"])
        self.assertEqual(shell["subshellOwns"], ["widgets"])
        self.assertNotIn("dock", shell["owns"])
        for kind in ("dock", "launcher"):
            part = self.item["provides"][kind][0]
            self.assertEqual(shell["preset"][kind], part["id"])
            self.assertTrue((ITEM / part["entry"]).is_file())
        self.assertTrue((ITEM / shell["barEntry"]).is_file())

    def test_full_bundle_identity_owns_icon_changes(self):
        script = (ITEM / "bin" / "gokko-icons.py").read_text()
        self.assertIn("get('subshell')", script)
        self.assertNotIn("get('barStyle')", script)


if __name__ == "__main__":
    unittest.main()
