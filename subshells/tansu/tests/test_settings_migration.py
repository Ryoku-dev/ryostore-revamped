"""The subshell owns settings; migration never rewrites an existing copy."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "bin/migrate-settings"


class SettingsMigration(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.config = Path(self.temp.name)
        self.old = self.config / "ryoku/barstyle-tansu.json"
        self.new = self.config / "ryoku/subshells/tansu/config.json"
        self.old.parent.mkdir()

    def tearDown(self):
        self.temp.cleanup()

    def migrate(self):
        subprocess.run(["python3", str(SCRIPT)], env=dict(os.environ, XDG_CONFIG_HOME=str(self.config)),
                       check=True, capture_output=True)

    def test_copies_every_byte_and_unknown_key_without_changing_legacy(self):
        original = '{"bar.scale":0.8,"future":{"nested":[1,2]},"unknown":null}\n'
        self.old.write_text(original)
        self.migrate()
        self.assertEqual(self.new.read_text(), original)
        self.assertEqual(self.old.read_text(), original)

    def test_never_overwrites_new_settings_even_if_empty(self):
        self.old.write_text('{"bar.scale":0.8}')
        self.new.parent.mkdir(parents=True)
        self.new.write_text('')
        self.migrate()
        self.migrate()
        self.assertEqual(self.new.read_bytes(), b'')

    def test_missing_legacy_creates_only_the_canonical_directory(self):
        self.migrate()
        self.assertTrue(self.new.parent.is_dir())
        self.assertFalse(self.new.exists())
        self.assertFalse(self.old.exists())

    def test_existing_dangling_symlink_is_never_replaced(self):
        self.old.write_text('{"bar.scale":0.8}')
        self.new.parent.mkdir(parents=True)
        destination = self.config / "owner-managed.json"
        self.new.symlink_to(destination)
        self.migrate()
        self.assertTrue(self.new.is_symlink())
        self.assertEqual(self.new.readlink(), destination)
        self.assertFalse(destination.exists())

    def test_simultaneous_entries_copy_one_complete_private_file(self):
        original = b'{"future":{"preserved":true},"bar.scale":0.8}\n'
        self.old.write_bytes(original)
        children = [subprocess.Popen(["python3", str(SCRIPT)],
                    env=dict(os.environ, XDG_CONFIG_HOME=str(self.config)),
                    stdout=subprocess.PIPE, stderr=subprocess.PIPE) for _ in range(6)]
        for child in children:
            _, errors = child.communicate(timeout=10)
            self.assertEqual(child.returncode, 0, errors)
        self.assertEqual(self.new.read_bytes(), original)
        self.assertEqual(self.old.read_bytes(), original)
        self.assertEqual(self.new.stat().st_mode & 0o777, 0o600)
        self.assertEqual(list(self.new.parent.glob(".migrate-*")), [])


if __name__ == "__main__":
    unittest.main()
