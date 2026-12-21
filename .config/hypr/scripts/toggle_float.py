#!/usr/bin/env python3
import fcntl
import json
import os
import re
import socket
import sys
import time
from pathlib import Path
from tempfile import NamedTemporaryFile


def request(instance, command):
    with socket.socket(socket.AF_UNIX) as client:
        client.settimeout(3)
        client.connect(str(instance / ".socket.sock"))
        client.sendall(command.encode())
        with client.makefile("rb") as stream:
            reply = stream.read()

    if command.startswith("j/"):
        return json.loads(reply)
    if reply.strip() not in (b"", b"ok"):
        print(reply.decode(errors="replace"), file=sys.stderr)


def clamp(value, low, high):
    return min(max(value, low), high)


def monitor_bounds(monitor):
    width, height = monitor["width"], monitor["height"]
    if monitor.get("transform", 0) % 2:
        width, height = height, width
    scale = monitor.get("scale", 1)
    return monitor["x"], monitor["y"], round(width / scale), round(height / scale)


def geometry(bounds, saved, index, count):
    x, y, width, height = bounds
    max_w, max_h = max(1, width - 40), max(1, height - 70)

    if saved:
        w = clamp(saved["w"], 450, max_w)
        h = clamp(saved["h"], 350, max_h)
        left, top = saved["x"], saved["y"]
    elif count == 0:
        w = clamp(int(width * 0.68), 750, min(1350, max_w))
        h = clamp(int(height * 0.68), 500, min(850, max_h))
        left, top = x + (width - w) // 2, y + (height - h) // 2
    else:
        w = clamp(int(width * (0.70 if count == 1 else 0.62)), 780, min(1300, max_w))
        h = clamp(int(height * (0.70 if count == 1 else 0.64)), 520, min(820, max_h))
        right, bottom = width - w - 35, height - h - 30
        middle = (width - w) // 2
        anchors = (
            (35, 55), (right, bottom), (right, 55), (35, bottom),
            (middle, 55), (middle, bottom), (middle, (height - h) // 2),
        )
        cycle, slot = divmod(index, len(anchors))
        dx, dy = anchors[slot]
        left, top = x + dx + cycle * 45, y + dy + cycle * 35

    return w, h, clamp(left, x + 20, x + width - w - 20), clamp(top, y + 45, y + height - h - 20)


def load_cache(path):
    try:
        data = json.loads(path.read_text())
    except (OSError, ValueError):
        return {}

    if not isinstance(data, dict):
        return {}

    return {
        key: entry for key, entry in data.items()
        if isinstance(entry, dict) and all(type(entry.get(k)) is int for k in "whxy")
        and entry["w"] > 0 and entry["h"] > 0
    }


def save_cache(path, cache):
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    tmp_path = None
    try:
        with NamedTemporaryFile("w", dir=path.parent, delete=False) as tmp:
            tmp_path = tmp.name
            json.dump(dict(list(cache.items())[-512:]), tmp, indent=2)
        os.replace(tmp_path, path)
    except Exception:
        if tmp_path:
            Path(tmp_path).unlink(missing_ok=True)
        raise


def cache_keys(window):
    app = window.get("class", "")
    yield window["address"]
    if app:
        yield f"{app}:{window.get('title', '')}"
        yield app


def toggle(instance, all_windows):
    if all_windows:
        workspace = request(instance, "j/activeworkspace")["id"]
        windows = [
            w for w in request(instance, "j/clients")
            if w["workspace"]["id"] == workspace and not w.get("hidden") and w.get("mapped", True)
        ]
    else:
        active = request(instance, "j/activewindow")
        windows = [active] if active else []

    if not windows or not all(re.fullmatch(r"0x[0-9a-fA-F]+", w.get("address", "")) for w in windows):
        return

    path = Path.home() / ".cache/hypr_float_geometry.json"
    cache = load_cache(path)
    floating = any(not w["floating"] for w in windows)
    commands = []

    if floating:
        monitors = request(instance, "j/monitors")
        monitor = next((m for m in monitors if m["id"] == windows[0]["monitor"]), None)
        if not monitor:
            return
        bounds = monitor_bounds(monitor)
        if not all_windows and len(windows[0].get("grouped", [])) > 1:
            commands.append("hl.dispatch(hl.dsp.group.toggle())")

    for index, window in enumerate(windows):
        target = f'window = "address:{window["address"]}"'
        action = "on" if floating else "off"
        commands.append(f'hl.dispatch(hl.dsp.window.float({{ {target}, action = "{action}" }}))')

        if not floating:
            for key in cache_keys(window):
                cache.pop(key, None)
                cache[key] = dict(zip("whxy", window["size"] + window["at"]))
            continue

        saved = next((cache[k] for k in cache_keys(window) if k in cache), None)
        w, h, x, y = geometry(bounds, saved, index, len(windows) if all_windows else 0)
        for operation, a, b in (("resize", w, h), ("move", x, y)):
            args = f"{target}, x = {a}, y = {b}, relative = false"
            commands.append(f"hl.dispatch(hl.dsp.window.{operation}({{ {args} }}))")

    if floating:
        commands.append(f"hl.dispatch(hl.dsp.focus({{ {target} }}))")
    else:
        save_cache(path, cache)

    request(instance, "eval " + "\n".join(commands))


def main():
    instance = Path(os.environ["XDG_RUNTIME_DIR"]) / "hypr" / os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
    with (instance / "onyx-float.lock").open("a+") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return

        lock.seek(0)
        now = time.monotonic()
        if now - float(lock.read() or 0) < 0.18:
            return
        lock.truncate(0)
        lock.write(str(now))
        toggle(instance, sys.argv[1:] == ["all"])


if __name__ == "__main__":
    main()
