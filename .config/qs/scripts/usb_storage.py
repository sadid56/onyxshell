#!/usr/bin/env python3
"""Safe UDisks2 removable storage listing, mount, unmount, and power-off helper."""
from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

DEV_PATH_RE = re.compile(r"^/dev/[A-Za-z0-9_.-]+$")
SYSTEM_MOUNTS = {"/", "/boot", "/boot/efi", "/efi", "/home", "/usr", "/var", "/etc", "/opt", "/nix", "[SWAP]"}
IGNORED_FSTYPES = {"swap", "squashfs", "iso9660_internal", ""}


def is_truthy(val) -> bool:
    if isinstance(val, bool):
        return val
    if isinstance(val, (int, float)):
        return val != 0
    return str(val).strip().lower() in ("1", "true", "yes")


def format_bytes(size_bytes: int) -> str:
    size = float(max(0, size_bytes))
    for unit in ("B", "KB", "MB", "GB", "TB"):
        if size < 1024.0 or unit == "TB":
            return f"{size:.1f} {unit}" if unit != "B" else f"{int(size)} B"
        size /= 1024.0
    return f"{int(size_bytes)} B"


def first_mountpoint(node: dict) -> str:
    mps = node.get("mountpoints")
    if isinstance(mps, list):
        for mp in mps:
            if mp:
                return str(mp)
    mp = node.get("mountpoint")
    return str(mp) if mp else ""


def contains_system_mount(node: dict) -> bool:
    mp = first_mountpoint(node)
    if mp in SYSTEM_MOUNTS:
        return True
    for child in node.get("children") or []:
        if contains_system_mount(child):
            return True
    return False


def parse_blockdevices(raw_data: dict) -> list[dict]:
    drives: list[dict] = []
    for disk in raw_data.get("blockdevices") or []:
        dtype = str(disk.get("type") or "")
        tran = str(disk.get("tran") or "").lower()
        name = str(disk.get("name") or "")
        disk_path = str(disk.get("path") or (f"/dev/{name}" if name else ""))

        if dtype != "disk" or not DEV_PATH_RE.match(disk_path):
            continue
        if name.startswith(("loop", "zram", "ram", "dm-", "md", "sr")):
            continue

        removable = is_truthy(disk.get("rm")) or is_truthy(disk.get("hotplug")) or tran in ("usb", "mmc")
        if not removable:
            continue
        if contains_system_mount(disk):
            continue

        children = disk.get("children") or []
        partitions: list[dict] = []

        candidates = children if children else [disk]
        for part in candidates:
            ptype = str(part.get("type") or "")
            if children and ptype not in ("part", "crypt"):
                continue
            ppath = str(part.get("path") or (f"/dev/{part.get('name')}" if part.get("name") else ""))
            if not DEV_PATH_RE.match(ppath):
                continue
            fstype = str(part.get("fstype") or "").strip().lower()
            if fstype == "swap":
                continue
            # Skip unformatted partition entries only when disk has multiple partitions
            if children and not fstype and not first_mountpoint(part):
                continue

            mp = first_mountpoint(part)
            size_bytes = int(part.get("size") or 0)
            label = str(part.get("label") or part.get("partlabel") or disk.get("model") or part.get("name") or "Removable Drive").strip()
            partitions.append({
                "path": ppath,
                "name": str(part.get("name") or ""),
                "label": label,
                "fstype": fstype,
                "sizeBytes": size_bytes,
                "sizeLabel": format_bytes(size_bytes),
                "mounted": bool(mp),
                "mountpoint": mp,
                "parentDisk": disk_path,
            })

        if not partitions:
            continue

        any_mounted = any(p["mounted"] for p in partitions)
        disk_size = int(disk.get("size") or 0)
        drives.append({
            "diskPath": disk_path,
            "model": str(disk.get("model") or disk.get("name") or "USB Drive").strip(),
            "tran": tran or "usb",
            "sizeBytes": disk_size,
            "sizeLabel": format_bytes(disk_size),
            "anyMounted": any_mounted,
            "canPowerOff": not any_mounted,
            "partitions": partitions,
        })

    return drives


def fetch_drives(lsblk_json: str | None = None) -> list[dict]:
    if lsblk_json:
        data = json.loads(Path(lsblk_json).read_text(encoding="utf-8"))
        return parse_blockdevices(data)
    if not shutil.which("lsblk"):
        return []
    proc = subprocess.run(
        [
            "lsblk", "-J", "-b",
            "-o", "NAME,PATH,LABEL,PARTLABEL,MODEL,SIZE,MOUNTPOINTS,RM,HOTPLUG,TRAN,TYPE,FSTYPE",
        ],
        capture_output=True,
        text=True,
        check=True,
        timeout=5,
    )
    return parse_blockdevices(json.loads(proc.stdout or "{}"))


def validate_partition(dev_path: str, drives: list[dict]) -> dict | None:
    if not DEV_PATH_RE.match(dev_path):
        return None
    for d in drives:
        for p in d["partitions"]:
            if p["path"] == dev_path:
                return p
    return None


def validate_disk(disk_path: str, drives: list[dict]) -> dict | None:
    if not DEV_PATH_RE.match(disk_path):
        return None
    for d in drives:
        if d["diskPath"] == disk_path:
            return d
    return None


def run_udisks(args: list[str]) -> tuple[bool, str]:
    if not shutil.which("udisksctl"):
        return False, "udisksctl is not installed (install udisks2)"
    proc = subprocess.run(["udisksctl"] + args, capture_output=True, text=True, timeout=30)
    out = (proc.stdout or "").strip()
    err = (proc.stderr or "").strip()
    if proc.returncode == 0:
        return True, out
    return False, err or out or f"udisksctl exited with code {proc.returncode}"


def cmd_list(args: list[str]) -> int:
    override = args[1] if len(args) >= 2 and args[0] == "--lsblk-json" else None
    try:
        drives = fetch_drives(override)
        print(json.dumps({"ok": True, "available": bool(shutil.which("udisksctl")), "drives": drives}))
        return 0
    except Exception as exc:
        print(json.dumps({"ok": False, "error": str(exc), "drives": []}))
        return 1


def cmd_mount(args: list[str]) -> int:
    if not args:
        print(json.dumps({"ok": False, "error": "Missing device path"}))
        return 2
    dev_path = args[0]
    override = args[2] if len(args) >= 3 and args[1] == "--lsblk-json" else None
    drives = fetch_drives(override)
    part = validate_partition(dev_path, drives)
    if not part:
        print(json.dumps({"ok": False, "error": f"Refusing to mount non-removable or unknown device: {dev_path}"}))
        return 1
    if part["mounted"]:
        print(json.dumps({"ok": True, "mountpoint": part["mountpoint"], "message": "Already mounted"}))
        return 0
    ok, msg = run_udisks(["mount", "--no-user-interaction", "-b", dev_path])
    if not ok and "NotAuthorized" in msg:
        # Retry allowing Polkit authentication prompt
        ok, msg = run_udisks(["mount", "-b", dev_path])
    print(json.dumps({"ok": ok, "message": msg if ok else "", "error": "" if ok else msg}))
    return 0 if ok else 1


def cmd_unmount(args: list[str]) -> int:
    if not args:
        print(json.dumps({"ok": False, "error": "Missing device path"}))
        return 2
    dev_path = args[0]
    override = args[2] if len(args) >= 3 and args[1] == "--lsblk-json" else None
    drives = fetch_drives(override)
    part = validate_partition(dev_path, drives)
    if not part:
        print(json.dumps({"ok": False, "error": f"Refusing to unmount non-removable or unknown device: {dev_path}"}))
        return 1
    if not part["mounted"]:
        print(json.dumps({"ok": True, "message": "Already unmounted"}))
        return 0
    # Never force-unmount busy devices
    ok, msg = run_udisks(["unmount", "-b", dev_path])
    print(json.dumps({"ok": ok, "message": msg if ok else "", "error": "" if ok else msg}))
    return 0 if ok else 1


def cmd_eject(args: list[str]) -> int:
    if not args:
        print(json.dumps({"ok": False, "error": "Missing disk path"}))
        return 2
    disk_path = args[0]
    override = args[2] if len(args) >= 3 and args[1] == "--lsblk-json" else None
    drives = fetch_drives(override)
    disk = validate_disk(disk_path, drives)
    if not disk:
        print(json.dumps({"ok": False, "error": f"Refusing to eject non-removable or unknown disk: {disk_path}"}))
        return 1
    if disk["anyMounted"]:
        print(json.dumps({"ok": False, "error": "Unmount all partitions on this drive before safely removing it"}))
        return 1
    ok, msg = run_udisks(["power-off", "-b", disk_path])
    print(json.dumps({"ok": ok, "message": msg if ok else "", "error": "" if ok else msg}))
    return 0 if ok else 1


def main() -> int:
    if len(sys.argv) < 2:
        print(json.dumps({"ok": False, "error": "Missing command"}))
        return 2
    cmd = sys.argv[1]
    rest = sys.argv[2:]
    if cmd == "list":
        return cmd_list(rest)
    if cmd == "mount":
        return cmd_mount(rest)
    if cmd == "unmount":
        return cmd_unmount(rest)
    if cmd == "eject":
        return cmd_eject(rest)
    print(json.dumps({"ok": False, "error": f"Unknown command: {cmd}"}))
    return 2


if __name__ == "__main__":
    sys.exit(main())
