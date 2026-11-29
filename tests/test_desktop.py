import os
from pathlib import Path
import shutil
import unittest
from unittest.mock import patch

from ryostore_tools.desktop import Desktop


class PrivateDesktopEnvironment(unittest.TestCase):
    def test_session_cannot_inherit_host_control_or_audio_sockets(self):
        with patch.dict(os.environ, {"RYOKU_SHELL_SOCKET":"/host/shell", "NIRI_SOCKET":"/host/compositor", "PULSE_SERVER":"/host/audio", "PIPEWIRE_REMOTE":"host-audio", "DBUS_SESSION_BUS_ADDRESS":"unix:path=/host/bus"}):
            desktop = Desktop(Path("/source/core"), Path("/source/demo"))
        try:
            for key in ("RYOKU_SHELL_SOCKET", "NIRI_SOCKET", "PULSE_SERVER", "PIPEWIRE_REMOTE"):
                self.assertNotIn(key, desktop.env)
            self.assertTrue(desktop.env["DBUS_SESSION_BUS_ADDRESS"].startswith("unix:path=" + str(desktop.root)))
            a, b = desktop.home("a"), desktop.home("b")
            self.assertNotEqual(a["HOME"], b["HOME"])
            self.assertTrue(a["XDG_CONFIG_HOME"].startswith(str(desktop.root)))
            self.assertEqual(a["XDG_RUNTIME_DIR"], str(desktop.runtime))
        finally:
            shutil.rmtree(desktop.root)
