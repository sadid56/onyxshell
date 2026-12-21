#!/usr/bin/env python3
"""Dynamic Hyprland monitor mode listing and crash-safe 15-second rollback switcher."""
from __future__ import annotations

import json
import os
import re
import secrets
import subprocess
import sys
import time
from pathlib import Path

MODE_RE = re.compile(r"^(\d+)x(\d+)@(\d+(?:\.\d+)?)(?:Hz)?$")
OUTPUT_RE = re.compile(r"^[A-Za-z0-9_.:-]+$")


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


def token_file() -> Path:
    return state_dir() / "onyx-display-rollback.json"


def parse_mode(mode_str: str):
    m = MODE_RE.match(str(mode_str).strip())
    if not m:
        return None
    return int(m.group(1)), int(m.group(2)), float(m.group(3))


def format_mode(width: int, height: int, refresh: float) -> str:
    return f"{width}x{height}@{refresh:.2f}"


def parse_monitors(raw_monitors: list[dict]) -> list[dict]:
    result = []
    for mon in raw_monitors:
        name = str(mon.get("name") or "")
        if not OUTPUT_RE.match(name) or mon.get("disabled"):
            continue
        width = int(mon.get("width") or 0)
        height = int(mon.get("height") or 0)
        refresh = float(mon.get("refreshRate") or 60.0)
        if width <= 0 or height <= 0:
            continue

        seen_rates: dict[str, float] = {}
        for raw_mode in mon.get("availableModes") or []:
            parsed = parse_mode(raw_mode)
            if not parsed:
                continue
            mw, mh, mr = parsed
            if mw == width and mh == height and mr > 0:
                key = f"{mr:.2f}"
                if key not in seen_rates:
                    seen_rates[key] = mr

        current_key = f"{refresh:.2f}"
        if current_key not in seen_rates:
            seen_rates[current_key] = refresh

        rates = [
            {"mode": format_mode(width, height, r), "rate": round(r, 2), "label": f"{r:.2f} Hz"}
            for _, r in sorted(seen_rates.items(), key=lambda kv: kv[1], reverse=True)
        ]

        result.append({
            "name": name,
            "description": str(mon.get("description") or name),
            "width": width,
            "height": height,
            "refreshRate": round(refresh, 2),
            "currentMode": format_mode(width, height, refresh),
            "x": int(mon.get("x") or 0),
            "y": int(mon.get("y") or 0),
            "scale": float(mon.get("scale") or 1.0),
            "transform": int(mon.get("transform") or 0),
            "vrr": bool(mon.get("vrr")),
            "modes": rates,
        })
    return result


def fetch_monitors(json_override: str | None = None) -> list[dict]:
    if json_override:
        data = json.loads(Path(json_override).read_text(encoding="utf-8"))
        return parse_monitors(data)
    proc = subprocess.run(
        ["hyprctl", "monitors", "-j"],
        capture_output=True,
        text=True,
        check=True,
        timeout=5,
    )
    return parse_monitors(json.loads(proc.stdout or "[]"))


def lua_escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace('"', '\\"')


def build_monitor_lua(output: str, mode: str, x: int, y: int, scale: float, transform: int, vrr: bool) -> str:
    if not OUTPUT_RE.match(output):
        raise ValueError(f"Invalid monitor output: {output}")
    parsed = parse_mode(mode)
    if not parsed:
        raise ValueError(f"Invalid monitor mode: {mode}")
    w, h, r = parsed
    safe_mode = format_mode(w, h, r)
    vrr_num = 1 if vrr else 0
    return (
        f'hl.monitor({{ output = "{lua_escape(output)}", '
        f'mode = "{safe_mode}", '
        f'position = "{int(x)}x{int(y)}", '
        f'scale = "{float(scale):.4g}", '
        f'transform = {int(transform)}, '
        f'vrr = {vrr_num} }})'
    )


def apply_lua_monitor(output: str, mode: str, x: int, y: int, scale: float, transform: int, vrr: bool) -> None:
    expr = build_monitor_lua(output, mode, x, y, scale, transform, vrr)
    subprocess.run(["hyprctl", "eval", expr], capture_output=True, text=True, check=True, timeout=5)


def write_private_json(path: Path, payload: dict) -> None:
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as fh:
        json.dump(payload, fh)


def cmd_list(args: list[str]) -> int:
    override = args[1] if len(args) >= 2 and args[0] == "--monitors-json" else None
    try:
        monitors = fetch_monitors(override)
        print(json.dumps({"ok": True, "monitors": monitors}))
        return 0
    except Exception as exc:
        print(json.dumps({"ok": False, "error": str(exc), "monitors": []}))
        return 1


def cmd_apply(args: list[str]) -> int:
    if len(args) < 2:
        print(json.dumps({"ok": False, "error": "Usage: apply <output> <mode> [timeout]"}))
        return 2
    output = args[0]
    requested_mode = args[1]
    timeout_sec = 15
    json_override = None
    dry_run = False

    idx = 2
    while idx < len(args):
        if args[idx] == "--timeout" and idx + 1 < len(args):
            timeout_sec = max(1, min(60, int(args[idx + 1])))
            idx += 2
        elif args[idx] == "--monitors-json" and idx + 1 < len(args):
            json_override = args[idx + 1]
            idx += 2
        elif args[idx] == "--dry-run":
            dry_run = True
            idx += 1
        else:
            idx += 1

    try:
        monitors = fetch_monitors(json_override)
    except Exception as exc:
        print(json.dumps({"ok": False, "error": f"Unable to inspect monitors: {exc}"}))
        return 1

    target = next((m for m in monitors if m["name"] == output), None)
    if not target:
        print(json.dumps({"ok": False, "error": f"Monitor '{output}' not found"}))
        return 1

    valid_modes = {m["mode"] for m in target["modes"]}
    parsed = parse_mode(requested_mode)
    if not parsed:
        print(json.dumps({"ok": False, "error": f"Invalid mode format: {requested_mode}"}))
        return 1
    normalized_mode = format_mode(*parsed)
    if normalized_mode not in valid_modes:
        print(json.dumps({"ok": False, "error": f"Mode '{normalized_mode}' is not supported at current resolution"}))
        return 1

    previous_mode = target["currentMode"]
    nonce = secrets.token_hex(8)
    tfile = token_file()
    payload = {
        "nonce": nonce,
        "output": output,
        "previousMode": previous_mode,
        "appliedMode": normalized_mode,
        "x": target["x"],
        "y": target["y"],
        "scale": target["scale"],
        "transform": target["transform"],
        "vrr": target["vrr"],
        "expiresAt": time.time() + timeout_sec,
        "dryRun": dry_run,
    }

    if not dry_run:
        try:
            apply_lua_monitor(
                output,
                normalized_mode,
                target["x"],
                target["y"],
                target["scale"],
                target["transform"],
                target["vrr"],
            )
        except Exception as exc:
            print(json.dumps({"ok": False, "error": f"Failed to apply mode: {exc}"}))
            return 1

    write_private_json(tfile, payload)

    # Independent rollback watchdog survives shell crash or reload
    subprocess.Popen(
        [sys.executable, str(Path(__file__).resolve()), "_rollback-wait", str(tfile), nonce, str(timeout_sec)],
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    )

    print(json.dumps({
        "ok": True,
        "output": output,
        "previousMode": previous_mode,
        "appliedMode": normalized_mode,
        "timeout": timeout_sec,
        "token": str(tfile),
    }))
    return 0


def cmd_confirm() -> int:
    tfile = token_file()
    data = None
    if tfile.exists():
        try:
            data = json.loads(tfile.read_text(encoding="utf-8"))
        except Exception:
            data = None
        tfile.unlink(missing_ok=True)
    print(json.dumps({"ok": True, "confirmed": data}))
    return 0


def revert_from_payload(payload: dict) -> None:
    if payload.get("dryRun"):
        marker = state_dir() / "onyx-display-reverted.json"
        write_private_json(marker, payload)
        return
    apply_lua_monitor(
        payload["output"],
        payload["previousMode"],
        payload["x"],
        payload["y"],
        payload["scale"],
        payload["transform"],
        payload["vrr"],
    )


def cmd_revert() -> int:
    tfile = token_file()
    if not tfile.exists():
        print(json.dumps({"ok": True, "reverted": False}))
        return 0
    try:
        payload = json.loads(tfile.read_text(encoding="utf-8"))
    except Exception as exc:
        tfile.unlink(missing_ok=True)
        print(json.dumps({"ok": False, "error": str(exc)}))
        return 1
    tfile.unlink(missing_ok=True)
    try:
        revert_from_payload(payload)
        print(json.dumps({"ok": True, "reverted": True, "output": payload.get("output"), "mode": payload.get("previousMode")}))
        return 0
    except Exception as exc:
        print(json.dumps({"ok": False, "error": str(exc)}))
        return 1


def cmd_rollback_wait(args: list[str]) -> int:
    if len(args) < 3:
        return 2
    tfile = Path(args[0])
    nonce = args[1]
    timeout_sec = max(1, int(args[2]))
    deadline = time.monotonic() + timeout_sec

    while time.monotonic() < deadline:
        if not tfile.exists():
            return 0
        try:
            current = json.loads(tfile.read_text(encoding="utf-8"))
            if current.get("nonce") != nonce:
                return 0
        except Exception:
            return 0
        time.sleep(0.2)

    if not tfile.exists():
        return 0
    try:
        current = json.loads(tfile.read_text(encoding="utf-8"))
        if current.get("nonce") != nonce:
            return 0
        tfile.unlink(missing_ok=True)
        revert_from_payload(current)
    except Exception:
        return 1
    return 0


def main() -> int:
    if len(sys.argv) < 2:
        print(json.dumps({"ok": False, "error": "Missing command"}))
        return 2
    cmd = sys.argv[1]
    rest = sys.argv[2:]
    if cmd == "list":
        return cmd_list(rest)
    if cmd == "apply":
        return cmd_apply(rest)
    if cmd == "confirm":
        return cmd_confirm()
    if cmd == "revert":
        return cmd_revert()
    if cmd == "_rollback-wait":
        return cmd_rollback_wait(rest)
    print(json.dumps({"ok": False, "error": f"Unknown command: {cmd}"}))
    return 2


if __name__ == "__main__":
    sys.exit(main())
