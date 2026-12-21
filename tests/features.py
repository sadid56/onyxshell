"""Regression tests for clipboard sensitive mode, display rollback, screen recording, and USB storage safety."""
import json
import os
import stat
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CLIP_WATCH = ROOT / ".config/hypr/scripts/clipboard_watch.sh"
CLIP_PY = ROOT / ".config/qs/scripts/clipboard.py"
DISPLAY_PY = ROOT / ".config/qs/scripts/display_modes.py"
RECORDER_PY = ROOT / ".config/qs/scripts/recorder.py"
USB_PY = ROOT / ".config/qs/scripts/usb_storage.py"


class ClipboardSensitiveTests(unittest.TestCase):
    def test_sensitive_mode_no_global_pkill_and_persists_state(self):
        script_text = CLIP_WATCH.read_text(encoding="utf-8")
        self.assertNotIn("pkill", script_text)
        self.assertNotIn("killall", script_text)

        with tempfile.TemporaryDirectory() as tmp:
            env = dict(os.environ, XDG_RUNTIME_DIR=tmp, HYPRLAND_INSTANCE_SIGNATURE="test-sig")

            # Initial status is active
            res = subprocess.run([str(CLIP_WATCH), "status"], env=env, capture_output=True, text=True, check=True)
            self.assertEqual(res.stdout.strip(), "active")

            # Enable sensitive mode -> persists across separate invocations (reload safe)
            subprocess.run([str(CLIP_WATCH), "pause"], env=env, check=True)
            res = subprocess.run([str(CLIP_WATCH), "status"], env=env, capture_output=True, text=True, check=True)
            self.assertEqual(res.stdout.strip(), "sensitive")

            # clipboard.py skips decoding image previews when sensitive mode is enabled
            flag = Path(tmp) / "hypr/test-sig/onyx-clipboard-sensitive"
            self.assertTrue(flag.exists())
            fake_bin = Path(tmp) / "bin"
            fake_bin.mkdir()
            (fake_bin / "cliphist").write_text("#!/bin/sh\necho '1\t[[ binary data 12 KiB png 10x10 ]]'\n")
            (fake_bin / "cliphist").chmod(0o755)
            env_with_bin = dict(env, PATH=f"{fake_bin}:{env.get('PATH', '')}")
            out = subprocess.run([sys.executable, str(CLIP_PY), "list"], env=env_with_bin, capture_output=True, text=True, check=True)
            rows = [json.loads(line) for line in out.stdout.splitlines() if line.strip()]
            self.assertEqual(len(rows), 2)
            self.assertEqual(rows[1]["images"], {})

            # Resume clears flag
            subprocess.run([str(CLIP_WATCH), "resume"], env=env, check=True)
            res = subprocess.run([str(CLIP_WATCH), "status"], env=env, capture_output=True, text=True, check=True)
            self.assertEqual(res.stdout.strip(), "active")


class DisplayRollbackTests(unittest.TestCase):
    SAMPLE_MONITORS = [
        {
            "name": "DP-1",
            "description": "Gaming Monitor",
            "width": 2560,
            "height": 1440,
            "refreshRate": 59.95,
            "x": 1920,
            "y": 0,
            "scale": 1.25,
            "transform": 0,
            "vrr": True,
            "disabled": False,
            "availableModes": [
                "2560x1440@165.00Hz",
                "2560x1440@143.98Hz",
                "2560x1440@59.95Hz",
                "1920x1080@144.00Hz",
            ],
        }
    ]

    def test_list_filters_current_resolution_and_preserves_fractional_rates(self):
        with tempfile.TemporaryDirectory() as tmp:
            mfile = Path(tmp) / "monitors.json"
            mfile.write_text(json.dumps(self.SAMPLE_MONITORS))
            res = subprocess.run(
                [sys.executable, str(DISPLAY_PY), "list", "--monitors-json", str(mfile)],
                capture_output=True,
                text=True,
                check=True,
            )
            data = json.loads(res.stdout)
            self.assertTrue(data["ok"])
            mon = data["monitors"][0]
            modes = [m["mode"] for m in mon["modes"]]
            self.assertEqual(modes, ["2560x1440@165.00", "2560x1440@143.98", "2560x1440@59.95"])
            self.assertEqual(mon["scale"], 1.25)
            self.assertEqual(mon["x"], 1920)
            self.assertTrue(mon["vrr"])

    def test_rejects_unsupported_mode_and_reverts_when_unconfirmed(self):
        with tempfile.TemporaryDirectory() as tmp:
            mfile = Path(tmp) / "monitors.json"
            mfile.write_text(json.dumps(self.SAMPLE_MONITORS))
            env = dict(os.environ, XDG_RUNTIME_DIR=tmp, HYPRLAND_INSTANCE_SIGNATURE="disp-sig")

            # Unsupported mode must fail
            bad = subprocess.run(
                [sys.executable, str(DISPLAY_PY), "apply", "DP-1", "2560x1440@240.00", "--monitors-json", str(mfile), "--dry-run"],
                env=env,
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(bad.returncode, 0)
            self.assertFalse(json.loads(bad.stdout)["ok"])

            # Valid mode with 1s timeout auto-reverts via detached watchdog
            ok = subprocess.run(
                [sys.executable, str(DISPLAY_PY), "apply", "DP-1", "2560x1440@143.98", "--timeout", "1", "--monitors-json", str(mfile), "--dry-run"],
                env=env,
                capture_output=True,
                text=True,
                check=True,
            )
            self.assertTrue(json.loads(ok.stdout)["ok"])
            reverted_marker = Path(tmp) / "hypr/disp-sig/onyx-display-reverted.json"
            deadline = time.monotonic() + 4.0
            while time.monotonic() < deadline and not reverted_marker.exists():
                time.sleep(0.1)
            self.assertTrue(reverted_marker.exists(), "Detached rollback watchdog did not revert unconfirmed display mode")
            reverted = json.loads(reverted_marker.read_text())
            self.assertEqual(reverted["previousMode"], "2560x1440@59.95")

            # Confirmed change cancels rollback
            reverted_marker.unlink()
            subprocess.run(
                [sys.executable, str(DISPLAY_PY), "apply", "DP-1", "2560x1440@165.00", "--timeout", "1", "--monitors-json", str(mfile), "--dry-run"],
                env=env,
                check=True,
                capture_output=True,
            )
            subprocess.run([sys.executable, str(DISPLAY_PY), "confirm"], env=env, check=True, capture_output=True)
            time.sleep(1.3)
            self.assertFalse(reverted_marker.exists(), "Confirmed display mode should not revert")


class RecordingLifecycleTests(unittest.TestCase):
    def test_start_prevent_duplicate_spaces_in_path_and_sigint_stop(self):
        with tempfile.TemporaryDirectory() as tmp:
            fake_bin = Path(tmp) / "bin"
            fake_bin.mkdir()
            signal_log = Path(tmp) / "sig.log"
            args_log = Path(tmp) / "args.log"

            # Fake wf-recorder that handles SIGINT cleanly and writes the output file
            fake_rec = fake_bin / "wf-recorder"
            fake_rec.write_text(
                "#!/usr/bin/env python3\n"
                "import signal, sys, time\n"
                f"open({str(args_log)!r}, 'w').write(' '.join(sys.argv[1:]))\n"
                "def handler(signum, frame):\n"
                f"    open({str(signal_log)!r}, 'w').write(str(signum))\n"
                "    sys.exit(0)\n"
                "signal.signal(signal.SIGINT, handler)\n"
                "while True:\n"
                "    time.sleep(0.05)\n"
            )
            fake_rec.chmod(stat.S_IRWXU)

            out_dir = Path(tmp) / "My Videos & Clips"
            env = dict(os.environ, XDG_RUNTIME_DIR=tmp, HYPRLAND_INSTANCE_SIGNATURE="rec-sig", PATH=f"{fake_bin}:{os.environ.get('PATH', '')}")

            det = json.loads(subprocess.check_output([sys.executable, str(RECORDER_PY), "detect"], env=env, text=True))
            self.assertTrue(det["available"])
            self.assertEqual(det["backend"], "wf-recorder")
            self.assertFalse(det["active"])

            # Start recording into directory with spaces and special chars
            start = json.loads(subprocess.check_output(
                [sys.executable, str(RECORDER_PY), "start", "--backend", "wf-recorder", "--output-dir", str(out_dir)],
                env=env,
                text=True,
            ))
            self.assertTrue(start["ok"])
            self.assertIn("My Videos & Clips", start["state"]["outputFile"])
            self.assertFalse(start["state"]["mic"])

            # Duplicate recording must be rejected
            dup = subprocess.run(
                [sys.executable, str(RECORDER_PY), "start", "--backend", "wf-recorder", "--output-dir", str(out_dir)],
                env=env,
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(dup.returncode, 0)

            # Reload recovery via detect sees active session
            det2 = json.loads(subprocess.check_output([sys.executable, str(RECORDER_PY), "detect"], env=env, text=True))
            self.assertTrue(det2["active"])

            # Stop sends SIGINT cleanly and clears state
            stop = json.loads(subprocess.check_output([sys.executable, str(RECORDER_PY), "stop"], env=env, text=True))
            self.assertTrue(stop["ok"])
            self.assertTrue(stop["stopped"])
            self.assertEqual(signal_log.read_text().strip(), str(int(2)))  # SIGINT == 2

            det3 = json.loads(subprocess.check_output([sys.executable, str(RECORDER_PY), "detect"], env=env, text=True))
            self.assertFalse(det3["active"])


class UsbStorageSafetyTests(unittest.TestCase):
    SAMPLE_LSBLK = {
        "blockdevices": [
            {
                "name": "nvme0n1",
                "path": "/dev/nvme0n1",
                "type": "disk",
                "rm": False,
                "hotplug": False,
                "tran": "nvme",
                "size": 1000000000000,
                "children": [
                    {"name": "nvme0n1p1", "path": "/dev/nvme0n1p1", "type": "part", "fstype": "vfat", "mountpoints": ["/boot/efi"], "size": 536870912},
                    {"name": "nvme0n1p2", "path": "/dev/nvme0n1p2", "type": "part", "fstype": "btrfs", "mountpoints": ["/"], "size": 999000000000},
                ],
            },
            {
                "name": "sda",
                "path": "/dev/sda",
                "type": "disk",
                "rm": True,
                "hotplug": True,
                "tran": "usb",
                "model": "SanDisk Extreme",
                "size": 64000000000,
                "children": [
                    {"name": "sda1", "path": "/dev/sda1", "type": "part", "label": "PROJECTS", "fstype": "exfat", "mountpoints": ["/run/media/user/PROJECTS"], "size": 32000000000},
                    {"name": "sda2", "path": "/dev/sda2", "type": "part", "label": "BACKUP", "fstype": "ext4", "mountpoints": [None], "size": 32000000000},
                ],
            },
            {
                "name": "sdb",
                "path": "/dev/sdb",
                "type": "disk",
                "rm": True,
                "hotplug": True,
                "tran": "usb",
                "model": "Boot USB",
                "size": 16000000000,
                "children": [
                    {"name": "sdb1", "path": "/dev/sdb1", "type": "part", "label": "BOOT", "fstype": "vfat", "mountpoints": ["/home"], "size": 16000000000},
                ],
            },
        ]
    }

    def test_filters_system_drives_and_blocks_unsafe_operations(self):
        with tempfile.TemporaryDirectory() as tmp:
            jfile = Path(tmp) / "lsblk.json"
            jfile.write_text(json.dumps(self.SAMPLE_LSBLK))

            res = json.loads(subprocess.check_output(
                [sys.executable, str(USB_PY), "list", "--lsblk-json", str(jfile)],
                text=True,
            ))
            self.assertTrue(res["ok"])
            # Only /dev/sda should appear (nvme0n1 is non-removable, sdb contains /home system mount!)
            self.assertEqual(len(res["drives"]), 1)
            drive = res["drives"][0]
            self.assertEqual(drive["diskPath"], "/dev/sda")
            self.assertTrue(drive["anyMounted"])
            self.assertFalse(drive["canPowerOff"])
            self.assertEqual(len(drive["partitions"]), 2)

            # Refuses to mount internal system partition
            bad_mount = subprocess.run(
                [sys.executable, str(USB_PY), "mount", "/dev/nvme0n1p2", "--lsblk-json", str(jfile)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(bad_mount.returncode, 0)

            # Refuses to eject physical disk while sibling partition sda1 is mounted
            bad_eject = subprocess.run(
                [sys.executable, str(USB_PY), "eject", "/dev/sda", "--lsblk-json", str(jfile)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(bad_eject.returncode, 0)
            self.assertIn("Unmount all partitions", json.loads(bad_eject.stdout)["error"])

            # Rejects shell injection paths
            inj = subprocess.run(
                [sys.executable, str(USB_PY), "mount", "/dev/sda1;rm -rf /", "--lsblk-json", str(jfile)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(inj.returncode, 0)


if __name__ == "__main__":
    unittest.main()
