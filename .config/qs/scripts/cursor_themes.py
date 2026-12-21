#!/usr/bin/env python3
import configparser
import json
import re
import subprocess
import sys
from pathlib import Path

HOME = Path.home()
ICON_DIRS = [
    HOME / ".local/share/icons",
    HOME / ".icons",
    Path("/usr/share/icons"),
]
EXCLUDED = {"default"}
FALLBACK_ORDER = ["Sweet-cursors", "breeze_cursors", "Breeze_Light", "Adwaita"]
SETTINGS_PATH = HOME / ".config/qs/user_settings.json"
KCMINPUT_PATH = HOME / ".config/kcminputrc"
GTK3_PATH = HOME / ".config/gtk-3.0/settings.ini"
GTK4_PATH = HOME / ".config/gtk-4.0/settings.ini"


def parse_theme_name(theme_dir: Path):
    index_file = theme_dir / "index.theme"
    if not index_file.is_file():
        return theme_dir.name
    cp = configparser.ConfigParser(interpolation=None)
    try:
        cp.read(index_file, encoding="utf-8")
        if cp.has_section("Icon Theme"):
            name = cp["Icon Theme"].get("Name", "").strip()
            if name:
                return name
    except Exception:
        pass
    return theme_dir.name


def list_themes():
    found = {}
    for base in ICON_DIRS:
        if not base.is_dir():
            continue
        try:
            entries = sorted(base.iterdir(), key=lambda p: p.name.lower())
        except Exception:
            continue
        for entry in entries:
            if not entry.is_dir():
                continue
            tid = entry.name
            if tid in EXCLUDED or tid in found:
                continue
            if not (entry / "cursors").is_dir():
                continue
            found[tid] = {"id": tid, "name": parse_theme_name(entry)}
    return sorted(found.values(), key=lambda x: x["name"].lower())


def read_ini_value(path: Path, section: str, key: str):
    if not path.is_file():
        return ""
    try:
        text = path.read_text(encoding="utf-8")
    except Exception:
        return ""
    in_section = False
    for line in text.splitlines():
        s = line.strip()
        if s.startswith("[") and s.endswith("]"):
            in_section = s[1:-1].strip().lower() == section.lower()
            continue
        if in_section and "=" in s and not s.startswith("#") and not s.startswith(";"):
            k, v = s.split("=", 1)
            if k.strip().lower() == key.lower():
                return v.strip()
    return ""


def write_ini_value(path: Path, section: str, key: str, value: str):
    if not path.is_file():
        return
    try:
        text = path.read_text(encoding="utf-8")
    except Exception:
        return
    lines = text.splitlines()
    out = []
    in_section = False
    section_found = False
    key_written = False

    for line in lines:
        s = line.strip()
        if s.startswith("[") and s.endswith("]"):
            if in_section and not key_written:
                out.append(f"{key}={value}")
                key_written = True
            in_section = s[1:-1].strip().lower() == section.lower()
            if in_section:
                section_found = True
            out.append(line)
            continue
        if in_section and "=" in s and not s.startswith("#") and not s.startswith(";"):
            k, _ = s.split("=", 1)
            if k.strip().lower() == key.lower():
                out.append(f"{key}={value}")
                key_written = True
                continue
        out.append(line)

    if in_section and not key_written:
        out.append(f"{key}={value}")
        key_written = True
    if not section_found:
        if out and out[-1].strip() != "":
            out.append("")
        out.append(f"[{section}]")
        out.append(f"{key}={value}")

    path.write_text("\n".join(out) + "\n", encoding="utf-8")


def detect_current():
    installed_ids = {t["id"] for t in list_themes()}

    if SETTINGS_PATH.is_file():
        try:
            data = json.loads(SETTINGS_PATH.read_text(encoding="utf-8"))
            cfg = str(data.get("cursorTheme", "")).strip()
            if cfg and cfg in installed_ids:
                return cfg
        except Exception:
            pass

    kcm_theme = read_ini_value(KCMINPUT_PATH, "Mouse", "cursorTheme")
    if kcm_theme and kcm_theme in installed_ids:
        return kcm_theme

    for gtk_path in (GTK3_PATH, GTK4_PATH):
        gtk_theme = read_ini_value(gtk_path, "Settings", "gtk-cursor-theme-name")
        if gtk_theme and gtk_theme in installed_ids:
            return gtk_theme

    for cand in FALLBACK_ORDER:
        if cand in installed_ids:
            return cand

    themes = list_themes()
    return themes[0]["id"] if themes else "Adwaita"


def apply_theme(theme_id: str, size: int = 24):
    if not theme_id or not re.match(r"^[A-Za-z0-9_. -]+$", theme_id):
        print("Invalid cursor theme name", file=sys.stderr)
        sys.exit(1)
    if theme_id == "auto":
        theme_id = detect_current()
    size = max(12, min(64, int(size)))

    write_ini_value(GTK3_PATH, "Settings", "gtk-cursor-theme-name", theme_id)
    write_ini_value(GTK3_PATH, "Settings", "gtk-cursor-theme-size", str(size))
    write_ini_value(GTK4_PATH, "Settings", "gtk-cursor-theme-name", theme_id)
    write_ini_value(GTK4_PATH, "Settings", "gtk-cursor-theme-size", str(size))
    write_ini_value(KCMINPUT_PATH, "Mouse", "cursorTheme", theme_id)
    write_ini_value(KCMINPUT_PATH, "Mouse", "cursorSize", str(size))

    try:
        subprocess.run(
            ["hyprctl", "setcursor", theme_id, str(size)],
            check=False,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    except FileNotFoundError:
        pass

    print(theme_id)


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "list"
    if cmd == "list":
        print(json.dumps(list_themes()))
    elif cmd == "current":
        print(detect_current())
    elif cmd == "apply" and len(sys.argv) > 2:
        sz = int(sys.argv[3]) if len(sys.argv) > 3 and sys.argv[3].isdigit() else 24
        apply_theme(sys.argv[2], sz)
    else:
        print("Usage: cursor_themes.py [list|current|apply <theme> [size]]", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
