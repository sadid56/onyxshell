#!/usr/bin/env python3
import fcntl
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from tempfile import NamedTemporaryFile, TemporaryFile


def cliphist(action, entry="", output=subprocess.PIPE):
    return subprocess.run(
        ["cliphist", action], input=entry.encode(), stdout=output, check=True
    ).stdout


def copy(entry):
    with TemporaryFile() as data:
        cliphist("decode", entry, data)
        data.seek(0)
        subprocess.run(["wl-copy"], stdin=data, check=True)


def is_sensitive_mode():
    base = Path(os.environ.get("XDG_RUNTIME_DIR", "/tmp"))
    sig = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE", "")
    state_dir = base / "hypr" / sig if sig else base / "onyxshell"
    return (state_dir / "onyx-clipboard-sensitive").exists()


def previews(cache, entries, allow_decode=True):
    images = {}
    for line in entries:
        entry, _, label = line.partition("\t")
        if not re.fullmatch(r"[0-9]+", entry) or not label.startswith(("[[ binary data", "[[binary data")):
            continue

        image = cache / entry
        if not image.exists():
            if not allow_decode:
                continue
            with NamedTemporaryFile(dir=cache) as tmp:
                try:
                    cliphist("decode", entry, tmp)
                except subprocess.CalledProcessError:
                    continue
                if not tmp.tell():
                    continue
                os.link(tmp.name, image)
        images[entry] = str(image)

    for path in cache.iterdir():
        if path.name.isdecimal() and path.name not in images:
            path.unlink(missing_ok=True)
    return images


def main(args):
    action = args[0] if args else "list"
    entry = args[1] if len(args) > 1 else ""
    if action in ("copy", "delete") and not re.fullmatch(r"[0-9]+", entry):
        raise SystemExit("Invalid clipboard ID")
    if action == "copy":
        copy(entry)
        return

    cache = Path(os.environ["XDG_RUNTIME_DIR"]) / "onyxshell-clipboard"
    cache.mkdir(mode=0o700, exist_ok=True)
    with (cache / ".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if action == "list":
            entries = cliphist("list").decode(errors="replace").splitlines()
            print(json.dumps({"entries": entries}), flush=True)
            print(json.dumps({"images": previews(cache, entries, allow_decode=not is_sensitive_mode())}))
        elif action == "delete":
            cliphist("delete", entry)
            (cache / entry).unlink(missing_ok=True)
        elif action == "wipe":
            subprocess.run(["wl-copy", "--clear"], stdin=subprocess.DEVNULL, check=True)
            cliphist("wipe")
            previews(cache, [])
        else:
            raise SystemExit("Expected list, copy, delete or wipe")


if __name__ == "__main__":
    main(sys.argv[1:])
