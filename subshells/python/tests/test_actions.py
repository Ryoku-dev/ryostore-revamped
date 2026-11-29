"""Keep literal UI actions inside Python's public routing vocabulary."""
import json
from pathlib import Path
import re
import unittest

QML = Path(__file__).resolve().parents[1] / "qml"


class ActionRouting(unittest.TestCase):
    def test_visual_controls_use_valid_in_process_commands(self):
        targets = {"", "guide", "settings", "network", "volume", "calendar", "music", "system", "notifications", "launcher", "clipboard", "applauncher", "agents"}
        checked = 0
        for path in QML.rglob("*.qml"):
            source = path.read_text()
            self.assertNotIn("qs_manager.sh", source, str(path))
            for args in re.findall(r'Runtime\.command\(("(?:\\.|[^"\\])*"\s*,\s*"(?:\\.|[^"\\])*"\s*,\s*"(?:\\.|[^"\\])*")\)', source):
                values = json.loads("[" + args + "]")
                self.assertEqual(len(values), 3, str(path))
                self.assertIn(values[0], {"open", "toggle", "close"}, str(path))
                self.assertIn(values[1], targets, str(path))
                checked += 1
        self.assertGreater(checked, 20)


if __name__ == "__main__":
    unittest.main()
