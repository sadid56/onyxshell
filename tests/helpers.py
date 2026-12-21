"""Exercise shortcuts and clipboard operations without a Wayland session."""

import json
import os
import runpy
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1] / ".config"
FLOAT = ROOT / "hypr/scripts/toggle_float.py"
CLIPBOARD = ROOT / "qs/scripts/clipboard.py"


class FloatTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.toggle = runpy.run_path(str(FLOAT))["toggle"]
        self.active = {
            "address": "0x123",
            "class": "app",
            "title": 'a "quoted" title',
            "workspace": {"id": 1},
            "monitor": 2,
            "floating": True,
            "at": [140, 160],
            "size": [850, 580],
        }
        self.responses = {
            "j/activewindow": self.active,
            "j/activeworkspace": {"id": 1},
            "j/monitors": [{"id": 2, "width": 2400, "height": 1600, "scale": 2, "x": 0, "y": 0}],
        }

    def run_toggle(self, all_windows=False):
        commands = []

        def request(instance, command):
            if command.startswith("eval "):
                commands.append(command[5:])
            else:
                return self.responses[command]

        with patch.dict(os.environ, HOME=str(self.home)), patch.dict(self.toggle.__globals__, request=request):
            self.toggle(self.home, all_windows)

        return "\n".join(commands)

    def test_restore(self):
        self.assertIn('action = "off"', self.run_toggle())
        self.active.update(floating=False, grouped=["0x123", "0x234"])
        commands = self.run_toggle()
        self.assertIn("group.toggle()", commands)
        self.assertIn("x = 850, y = 580", commands)
        self.assertIn("x = 140, y = 160", commands)
        self.assertNotIn("quoted", commands)

    def test_workspace(self):
        self.responses["j/clients"] = [
            self.active,
            dict(self.active, address="0x2", floating=False),
            dict(self.active, address="0x3", hidden=True),
            dict(self.active, address="0x4", workspace={"id": 2}),
        ]
        commands = self.run_toggle(True)
        self.assertEqual(commands.count("window.resize"), 2)
        self.assertNotIn("address:0x3", commands)
        self.assertNotIn("address:0x4", commands)
        self.assertIn("x = 780, y = 520", commands)

        self.responses["j/clients"][1]["floating"] = True
        self.assertEqual(self.run_toggle(True).count('action = "off"'), 2)

    def test_invalid_address(self):
        self.active["address"] = "not a window"
        self.assertEqual(self.run_toggle(), "")


class ClipboardTests(unittest.TestCase):
    def test_binary_round_trip(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            env = {**os.environ, "XDG_RUNTIME_DIR": tmp, "PATH": f"{tmp}:{os.environ['PATH']}"}
            data = b"\x89PNG\x00\xff\n"
            (home / "image").write_bytes(data)
            (home / "list").write_text("5\t[[ binary data png ]]\n6\t'$(false)'\n")

            cliphist = home / "cliphist"
            cliphist.write_text("""#!/bin/sh
case "$1" in
    list) cat list ;;
    decode) test "$(cat)" = 5 && cat image ;;
    delete) cat > deleted ;;
    wipe) : > list ;;
    *) exit 1 ;;
esac
""")
            copier = home / "wl-copy"
            copier.write_text("#!/bin/sh\ncat > copied\n")
            cliphist.chmod(0o755)
            copier.chmod(0o755)

            def run(*args):
                return subprocess.check_output([CLIPBOARD, *args], cwd=home, env=env)

            entries, previews = map(json.loads, run("list").splitlines())
            self.assertEqual(entries["entries"][1], "6\t'$(false)'")
            image = Path(previews["images"]["5"])
            self.assertEqual(image.read_bytes(), data)
            self.assertEqual(image.parent.stat().st_mode & 0o777, 0o700)
            run("copy", "5")
            self.assertEqual((home / "copied").read_bytes(), data)
            run("delete", "5")
            self.assertEqual((home / "deleted").read_bytes(), b"5")
            self.assertFalse(image.exists())
            run("list")
            run("wipe")
            self.assertEqual((home / "copied").read_bytes(), b"")
            self.assertFalse(image.exists())


if __name__ == "__main__":
    unittest.main()
