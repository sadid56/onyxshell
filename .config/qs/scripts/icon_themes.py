#!/usr/bin/env python3
import configparser
import json
import os
import re
import sys
from pathlib import Path

HOME = Path.home()
ICON_DIRS = [
    HOME / ".local/share/icons",
    HOME / ".icons",
    Path("/usr/share/icons"),
]
EXCLUDED = {"hicolor", "default", "HighContrast", "AdwaitaLegacy", "locolor"}
FALLBACK_ORDER = ["Papirus-Dark", "Papirus", "Colloid-Dark", "Colloid", "breeze-dark", "breeze", "Adwaita"]
SETTINGS_PATH = HOME / ".config/qs/user_settings.json"
KDEGLOBALS_PATH = HOME / ".config/kdeglobals"
GTK3_PATH = HOME / ".config/gtk-3.0/settings.ini"
GTK4_PATH = HOME / ".config/gtk-4.0/settings.ini"


def parse_index_theme(theme_dir: Path):
    index_file = theme_dir / "index.theme"
    if not index_file.is_file():
        return None
    cp = configparser.ConfigParser(interpolation=None)
    try:
        cp.read(index_file, encoding="utf-8")
    except Exception:
        return None
    if not cp.has_section("Icon Theme"):
        return None
    sec = cp["Icon Theme"]
    if not sec.get("Directories", "").strip():
        return None
    if sec.get("Hidden", "").strip().lower() == "true":
        return None
    name = sec.get("Name", theme_dir.name).strip() or theme_dir.name
    return name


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
            display_name = parse_index_theme(entry)
            if display_name is None:
                continue
            found[tid] = {"id": tid, "name": display_name}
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

    # 1. Onyxshell user_settings.json
    if SETTINGS_PATH.is_file():
        try:
            data = json.loads(SETTINGS_PATH.read_text(encoding="utf-8"))
            cfg = str(data.get("iconTheme", "")).strip()
            if cfg and cfg in installed_ids:
                return cfg
        except Exception:
            pass

    # 2. KDE kdeglobals
    kde_theme = read_ini_value(KDEGLOBALS_PATH, "Icons", "Theme")
    if kde_theme and kde_theme in installed_ids:
        return kde_theme

    # 3. GTK settings
    for gtk_path in (GTK3_PATH, GTK4_PATH):
        gtk_theme = read_ini_value(gtk_path, "Settings", "gtk-icon-theme-name")
        if gtk_theme and gtk_theme in installed_ids:
            return gtk_theme

    # 4. Fallback to first installed popular theme
    for cand in FALLBACK_ORDER:
        if cand in installed_ids:
            return cand

    # 5. Any installed theme
    themes = list_themes()
    return themes[0]["id"] if themes else "Adwaita"


def apply_theme(theme_id: str):
    if not theme_id or not re.match(r"^[A-Za-z0-9_. -]+$", theme_id):
        print("Invalid icon theme name", file=sys.stderr)
        sys.exit(1)
    if theme_id == "auto":
        theme_id = detect_current()
    write_ini_value(GTK3_PATH, "Settings", "gtk-icon-theme-name", theme_id)
    write_ini_value(GTK4_PATH, "Settings", "gtk-icon-theme-name", theme_id)
    write_ini_value(KDEGLOBALS_PATH, "Icons", "Theme", theme_id)
    print(theme_id)


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "list"
    if cmd == "list":
        print(json.dumps(list_themes()))
    elif cmd == "current":
        print(detect_current())
    elif cmd == "apply" and len(sys.argv) > 2:
        apply_theme(sys.argv[2])
    else:
        print("Usage: icon_themes.py [list|current|apply <theme>]", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
