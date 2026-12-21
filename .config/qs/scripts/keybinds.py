#!/usr/bin/env python3
import json
import re
import sys
from pathlib import Path

IPC_LABELS = {
    "toggleOverview": "Window Overview",
    "toggleOverview current": "Window Overview (Current Workspace)",
    "toggleOverview all": "Window Overview (All Workspaces)",
    "toggleDashboard": "Application Launcher",
    "toggleBar": "Toggle Bar Visibility",
    "togglePowerMenu": "Power Menu",
    "toggleSettings": "Onyxshell Settings",
    "toggleKeybinds": "Keyboard Shortcuts Popup",
    "toggleClipboard": "Clipboard History",
    "toggleClipboardSensitive": "Toggle Clipboard Sensitive Mode",
    "toggleCaffeine": "Toggle Caffeine (Idle Inhibitor)",
    "toggleGamingMode": "Toggle Gaming Mode",
    "toggleRecording": "Toggle Screen Recording",
    "toggleEmoji": "Emoji Picker",
    "toggleNotifications": "Quick Settings & Notifications",
    "toggleWallpaperSelector": "Wallpaper Selector",
    "confirmShutdown": "Confirm Shutdown",
    "clearClipboard": "Clear Clipboard, Pins and History",
    "media next": "Media Next",
    "media previous": "Media Previous",
    "media toggle": "Media Play / Pause",
    "brightness up": "Brightness Up",
    "brightness down": "Brightness Down",
}

DIR_LABELS = {"l": "Left", "r": "Right", "u": "Up", "d": "Down"}


def clean_keys(expr: str, mods: dict[str, str]) -> str:
    parts = re.split(r"\s*\.\.\s*", expr.strip())
    out = []
    for part in parts:
        part = part.strip()
        if part in mods:
            out.append(mods[part])
        elif len(part) >= 2 and part[0] == part[-1] and part[0] in ("'", '"'):
            out.append(part[1:-1])
        elif part == "i":
            out.append("1..9")
        else:
            out.append(part)
    text = "".join(out)
    text = re.sub(r"\s*\+\s*", " + ", text).strip()
    return text.replace("comma", ",").replace("backslash", "\\").replace("slash", "/").replace("bracketleft", "[").replace("bracketright", "]")


def describe_action(action: str) -> str:
    a = " ".join(action.split())

    if m := re.search(r"qs ipc call shell (\w+(?: \w+)?)", a):
        return IPC_LABELS.get(m.group(1), m.group(1))
    if "step(-1)" in a:
        return "Switch Windows (Previous)"
    if "step(1)" in a:
        return "Switch Windows (Next)"
    if "toggleDropdown" in a:
        return "Toggle Dropdown Terminal"
    if "hl.dsp.exec_cmd(terminal)" in a:
        return "Open Terminal"
    if "hl.dsp.exec_cmd(fileManager)" in a:
        return "Open File Manager"
    if "hl.dsp.exec_cmd(browser)" in a:
        return "Open Browser"
    if "hyprlock" in a:
        return "Lock Screen"
    if "reload.sh" in a:
        return "Reload Hyprland & Shell"
    if "toggle_float.py all" in a:
        return "Toggle Floating (Workspace)"
    if "toggle_float.py" in a:
        return "Toggle Floating (Window)"
    if "screenshot.sh -m region" in a:
        return "Screenshot Region"
    if "screenshot.sh -m window" in a:
        return "Screenshot Active Window"
    if "screenshot.sh -m output" in a:
        return "Screenshot Full Monitor"
    if "wpctl set-volume" in a and "+" in a:
        return "Volume Up"
    if "wpctl set-volume" in a and "-" in a:
        return "Volume Down"
    if "wpctl set-mute @DEFAULT_AUDIO_SINK@" in a:
        return "Mute Audio"
    if "wpctl set-mute @DEFAULT_AUDIO_SOURCE@" in a:
        return "Mute Microphone"
    if "hl.dsp.window.close" in a:
        return "Close Focused Window"
    if "hl.dsp.window.fullscreen" in a:
        return "Toggle Fullscreen / Maximize"
    if "hl.dsp.window.drag" in a:
        return "Drag / Move Window (Mouse)"
    if "hl.dsp.window.resize" in a:
        return "Resize Window"
    if "hl.dsp.layout(" in a:
        return "Toggle Split Direction"
    if "hl.dsp.group.toggle" in a:
        return "Toggle Window Group"
    if "hl.dsp.group.next" in a:
        return "Next Window in Group"
    if "hl.dsp.group.prev" in a:
        return "Previous Window in Group"
    if "toggle_special" in a:
        return "Toggle Scratchpad (Magic)"
    if "special:magic" in a:
        return "Send Window to Scratchpad"
    if 'workspace = "+0"' in a:
        return "Return Window from Scratchpad"
    if m := re.search(r'hl\.dsp\.focus\(\{\s*direction\s*=\s*["\'](\w+)["\']', a):
        return f"Focus Window ({DIR_LABELS.get(m.group(1), m.group(1))})"
    if m := re.search(r'hl\.dsp\.window\.move\(\{\s*direction\s*=\s*["\'](\w+)["\']', a):
        return f"Move Window ({DIR_LABELS.get(m.group(1), m.group(1))})"
    if 'workspace = "previous"' in a:
        return "Previous Workspace"
    if 'workspace = "e+1"' in a:
        return "Next Workspace (Scroll)"
    if 'workspace = "e-1"' in a:
        return "Previous Workspace (Scroll)"
    if "hl.dsp.focus({ workspace = i" in a:
        return "Switch to Workspace 1–9"
    if "hl.dsp.window.move({ workspace = i" in a:
        return "Move Window to Workspace 1–9"
    if m := re.search(r"hl\.dsp\.focus\(\{\s*workspace\s*=\s*(\d+)", a):
        return f"Switch to Workspace {m.group(1)}"
    if m := re.search(r"hl\.dsp\.window\.move\(\{\s*workspace\s*=\s*(\d+)", a):
        return f"Move Window to Workspace {m.group(1)}"
    if m := re.search(r'hl\.dsp\.exec_cmd\(["\']([^"\']+)["\']\)', a):
        return m.group(1)
    return a[:60]


def split_top_level(args: str) -> tuple[str, str]:
    depth = 0
    quote = None
    escaped = False
    for idx, ch in enumerate(args):
        if escaped:
            escaped = False
            continue
        if ch == "\\" and quote:
            escaped = True
            continue
        if quote:
            if ch == quote:
                quote = None
            continue
        if ch in ("'", '"'):
            quote = ch
        elif ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == "," and depth == 0:
            return args[:idx].strip(), args[idx + 1 :].strip()
    return args.strip(), ""


def parse_keybinds(path: Path) -> list[dict[str, str]]:
    if not path.is_file():
        return []

    text = path.read_text(encoding="utf-8", errors="replace")
    mods: dict[str, str] = {}
    for m in re.finditer(r'local\s+(\w+)\s*=\s*["\']([^"\']+)["\']', text):
        mods[m.group(1)] = m.group(2)

    results: list[dict[str, str]] = []
    seen: set[tuple[str, str]] = set()
    group = "General"

    # Track section headings and hl.bind(...) spans
    lines = text.splitlines(keepends=True)
    line_offsets = []
    acc = 0
    for line in lines:
        line_offsets.append((acc, line))
        acc += len(line)

    headings = [
        (offset, line.strip().lstrip("-").strip())
        for offset, line in line_offsets
        if line.strip().startswith("-- ") and not line.strip().startswith("-- Delay")
    ]

    for m in re.finditer(r"\bhl\.bind\s*\(", text):
        start = m.end()
        for h_off, h_title in headings:
            if h_off < m.start():
                group = h_title
            else:
                break

        depth = 1
        quote = None
        escaped = False
        i = start
        while i < len(text) and depth > 0:
            ch = text[i]
            if escaped:
                escaped = False
            elif ch == "\\" and quote:
                escaped = True
            elif quote:
                if ch == quote:
                    quote = None
            elif ch in ("'", '"'):
                quote = ch
            elif ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
            i += 1

        if depth != 0:
            continue

        body = text[start : i - 1]
        key_expr, rest = split_top_level(body)
        if not key_expr or not rest or key_expr == "key":
            continue

        keys = clean_keys(key_expr, mods)
        desc = describe_action(rest)
        pair = (keys, desc)
        if pair not in seen:
            seen.add(pair)
            results.append({"group": group, "keys": keys, "desc": desc})

    return results


def main() -> None:
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.home() / ".config/hypr/lua/keybinds.lua"
    print(json.dumps(parse_keybinds(target)))


if __name__ == "__main__":
    main()
