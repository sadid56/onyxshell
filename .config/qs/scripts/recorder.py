#!/usr/bin/env python3
"""User-controlled Wayland screen recording helper (gpu-screen-recorder or wf-recorder)."""
from __future__ import annotations

import argparse
import datetime
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import time
from pathlib import Path

VALID_BACKENDS = ("gpu-screen-recorder", "wf-recorder")
OUTPUT_NAME_RE = re.compile(r"^[A-Za-z0-9_.:-]+$")


def state_dir() -> Path:
    base = Path(os.environ.get("XDG_RUNTIME_DIR") or "/tmp")
    sig = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE")
    target = base / "hypr" / sig if sig else base / "onyxshell"
    target.mkdir(parents=True, exist_ok=True)
    try:
        os.chmod(target, 0o700)
    except OSError:
        pass
    return target


def state_file() -> Path:
    return state_dir() / "onyx-recording.json"


def detect_backend() -> str:
    for tool in VALID_BACKENDS:
        if shutil.which(tool):
            return tool
    return ""


def pid_matches_backend(pid: int, backend: str) -> bool:
    if pid <= 1 or backend not in VALID_BACKENDS:
        return False
    try:
        os.kill(pid, 0)
    except OSError:
        return False
    cmdline_path = Path(f"/proc/{pid}/cmdline")
    if cmdline_path.exists():
        try:
            raw = cmdline_path.read_bytes().decode("utf-8", errors="ignore")
            return backend in raw
        except OSError:
            return False
    # Non-Linux test fallback
    return True


def read_state() -> dict | None:
    sf = state_file()
    if not sf.exists():
        return None
    try:
        data = json.loads(sf.read_text(encoding="utf-8"))
    except Exception:
        sf.unlink(missing_ok=True)
        return None
    pid = int(data.get("pid") or 0)
    backend = str(data.get("backend") or "")
    if not pid_matches_backend(pid, backend):
        sf.unlink(missing_ok=True)
        return None
    return data


def write_state(data: dict) -> None:
    sf = state_file()
    fd = os.open(sf, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as fh:
        json.dump(data, fh)


def resolve_output_dir(raw_dir: str | None) -> Path:
    if raw_dir and raw_dir.strip():
        expanded = os.path.expanduser(raw_dir.strip())
        target = Path(expanded)
    else:
        target = Path.home() / "Videos"
    target.mkdir(parents=True, exist_ok=True)
    return target


def collision_safe_path(directory: Path, prefix: str = "recording", ext: str = ".mp4") -> Path:
    stamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    candidate = directory / f"{prefix}_{stamp}{ext}"
    counter = 1
    while candidate.exists():
        candidate = directory / f"{prefix}_{stamp}_{counter}{ext}"
        counter += 1
    return candidate


def focused_monitor() -> str:
    if not shutil.which("hyprctl"):
        return ""
    try:
        proc = subprocess.run(["hyprctl", "monitors", "-j"], capture_output=True, text=True, check=True, timeout=3)
        for mon in json.loads(proc.stdout or "[]"):
            if mon.get("focused") and OUTPUT_NAME_RE.match(str(mon.get("name") or "")):
                return str(mon["name"])
        for mon in json.loads(proc.stdout or "[]"):
            if OUTPUT_NAME_RE.match(str(mon.get("name") or "")):
                return str(mon["name"])
    except Exception:
        pass
    return ""


def default_audio_source(kind: str) -> str:
    if not shutil.which("pactl"):
        return ""
    try:
        if kind == "system":
            sink = subprocess.run(["pactl", "get-default-sink"], capture_output=True, text=True, check=True, timeout=2).stdout.strip()
            return f"{sink}.monitor" if sink else ""
        if kind == "mic":
            return subprocess.run(["pactl", "get-default-source"], capture_output=True, text=True, check=True, timeout=2).stdout.strip()
    except Exception:
        pass
    return ""


def build_command(
    backend: str,
    mode: str,
    output_file: Path,
    monitor: str,
    geometry: str,
    system_audio: bool,
    mic: bool,
    quality: str,
    software_fallback: bool = False,
) -> list[str]:
    if backend == "gpu-screen-recorder":
        window_target = monitor if monitor else "screen"
        if mode == "region" and geometry:
            # gpu-screen-recorder expects WxH+X+Y from slurp's "X,Y WxH"
            m = re.match(r"^(\d+),(\d+)\s+(\d+)x(\d+)$", geometry.strip())
            if m:
                x, y, w, h = m.groups()
                cmd = ["gpu-screen-recorder", "-w", "region", "-region", f"{w}x{h}+{x}+{y}"]
            else:
                cmd = ["gpu-screen-recorder", "-w", window_target]
        else:
            cmd = ["gpu-screen-recorder", "-w", window_target]

        q_val = "very_high" if quality == "high" else "high"
        cmd.extend(["-f", "60", "-q", q_val, "-o", str(output_file)])
        if system_audio:
            cmd.extend(["-a", "default_output"])
        if mic:
            cmd.extend(["-a", "default_input"])
        return cmd

    # wf-recorder
    cmd = ["wf-recorder", "-f", str(output_file)]
    if mode == "region" and geometry:
        cmd.extend(["-g", geometry])
    elif monitor:
        cmd.extend(["-o", monitor])

    if not software_fallback and Path("/dev/dri/renderD128").exists():
        cmd.extend(["-c", "h264_vaapi", "-d", "/dev/dri/renderD128"])
    else:
        preset = "veryfast" if quality == "high" else "ultrafast"
        cmd.extend(["-c", "libx264", "-p", f"preset={preset}"])

    if system_audio:
        src = default_audio_source("system")
        if src:
            cmd.append(f"--audio={src}")
    elif mic:
        src = default_audio_source("mic")
        if src:
            cmd.append(f"--audio={src}")
    return cmd


def cmd_detect() -> int:
    backend = detect_backend()
    active = read_state()
    print(json.dumps({
        "ok": True,
        "available": bool(backend),
        "backend": backend,
        "regionSupported": bool(shutil.which("slurp")),
        "active": bool(active),
        "state": active,
    }))
    return 0


def cmd_start(ns: argparse.Namespace) -> int:
    existing = read_state()
    if existing:
        print(json.dumps({"ok": False, "error": "Recording is already active", "state": existing}))
        return 1

    backend = ns.backend or detect_backend()
    if backend not in VALID_BACKENDS or not shutil.which(backend):
        print(json.dumps({
            "ok": False,
            "error": "No Wayland screen recorder found. Install 'wf-recorder' or 'gpu-screen-recorder'.",
        }))
        return 1

    geometry = ""
    if ns.mode == "region":
        if not shutil.which("slurp"):
            print(json.dumps({"ok": False, "error": "'slurp' is required for region recording"}))
            return 1
        try:
            slurp = subprocess.run(["slurp"], capture_output=True, text=True, timeout=30)
        except subprocess.TimeoutExpired:
            print(json.dumps({"ok": False, "cancelled": True, "error": "Region selection timed out"}))
            return 0
        if slurp.returncode != 0 or not slurp.stdout.strip():
            print(json.dumps({"ok": False, "cancelled": True, "error": "Region selection cancelled"}))
            return 0
        geometry = slurp.stdout.strip()

    monitor = ns.monitor or (focused_monitor() if ns.mode == "monitor" else "")
    out_dir = resolve_output_dir(ns.output_dir)
    out_file = collision_safe_path(out_dir)

    cmd = build_command(
        backend,
        ns.mode,
        out_file,
        monitor,
        geometry,
        bool(ns.system_audio),
        bool(ns.mic),
        ns.quality,
        software_fallback=False,
    )

    proc = subprocess.Popen(
        cmd,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
        start_new_session=True,
    )
    time.sleep(0.35)

    # Automatic software fallback if VAAPI hardware encoder fails on wf-recorder
    if proc.poll() is not None and backend == "wf-recorder":
        out_file.unlink(missing_ok=True)
        cmd = build_command(
            backend,
            ns.mode,
            out_file,
            monitor,
            geometry,
            bool(ns.system_audio),
            bool(ns.mic),
            ns.quality,
            software_fallback=True,
        )
        proc = subprocess.Popen(
            cmd,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE,
            start_new_session=True,
        )
        time.sleep(0.35)

    if proc.poll() is not None:
        err_text = ""
        try:
            err_text = (proc.stderr.read() or b"").decode("utf-8", errors="ignore").strip().splitlines()[-1]
        except Exception:
            pass
        print(json.dumps({"ok": False, "error": err_text or f"{backend} exited unexpectedly"}))
        return 1

    state = {
        "pid": proc.pid,
        "backend": backend,
        "mode": ns.mode,
        "outputFile": str(out_file),
        "startedAt": time.time(),
        "systemAudio": bool(ns.system_audio),
        "mic": bool(ns.mic),
    }
    write_state(state)
    print(json.dumps({"ok": True, "state": state}))
    return 0


def cmd_stop() -> int:
    state = read_state()
    if not state:
        print(json.dumps({"ok": True, "stopped": False}))
        return 0

    pid = int(state["pid"])
    backend = str(state["backend"])
    if pid_matches_backend(pid, backend):
        try:
            os.kill(pid, signal.SIGINT)
        except OSError:
            pass
        deadline = time.monotonic() + 5.0
        while time.monotonic() < deadline and pid_matches_backend(pid, backend):
            time.sleep(0.1)
        if pid_matches_backend(pid, backend):
            try:
                os.kill(pid, signal.SIGTERM)
            except OSError:
                pass
            time.sleep(0.2)

    state_file().unlink(missing_ok=True)
    print(json.dumps({"ok": True, "stopped": True, "outputFile": state.get("outputFile", "")}))
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(add_help=True)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("detect")
    sub.add_parser("stop")

    p_start = sub.add_parser("start")
    p_start.add_argument("--mode", choices=["monitor", "region"], default="monitor")
    p_start.add_argument("--output-dir", default="")
    p_start.add_argument("--monitor", default="")
    p_start.add_argument("--backend", default="")
    p_start.add_argument("--system-audio", action="store_true")
    p_start.add_argument("--mic", action="store_true")
    p_start.add_argument("--quality", choices=["standard", "high"], default="standard")

    ns = parser.parse_args()
    if ns.command == "detect":
        return cmd_detect()
    if ns.command == "start":
        return cmd_start(ns)
    if ns.command == "stop":
        return cmd_stop()
    return 2


if __name__ == "__main__":
    sys.exit(main())
