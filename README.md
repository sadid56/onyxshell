# Onyxshell

A minimal, fast **Hyprland + Quickshell** desktop setup with Material You theming (Matugen), Lua + Python helpers, and multi-distro support (**Arch**, **Fedora**, **openSUSE**).

| ![Quick Settings](assets/quick-settings.jpg) | ![Settings](assets/settings.jpg) |
| :---: | :---: |
| ![Window Overview](assets/overview.jpg) | ![Clipboard History](assets/clipboard.jpg) |

## Features

- **Bar & Quick Settings** — Workspaces, active window, MPRIS media, clock/calendar, Wi-Fi/Bluetooth, audio input/output selector, per-app volume mixer, notifications, tray, and power menu (with suspend).
- **Window Overview** — `Left SUPER` (current workspace + hover/click Move to Workspace 1–9), `SUPER + A` (all workspaces).
- **Daily Driver & Privacy** — Low battery alerts (`20%`/`10%`/`5%`), Caffeine idle inhibitor, Clipboard Sensitive Mode, PipeWire mic & screen-capture indicators, and UDisks2 removable storage popup.
- **Gaming & Display** — Gaming Mode (temporary compositor overrides, auto DND, idle inhibit, optional performance profile), Fullscreen auto DND, per-monitor refresh rate switcher with 15s crash-safe rollback, and screen recording (`wf-recorder` / `gpu-screen-recorder`).
- **Pickers & Settings** — App launcher (`ALT + SPACE`), Alt+Tab (`ALT + TAB`), clipboard (`SUPER + V`), emoji (`SUPER + ,`), dropdown terminal (`SUPER + Q`), keybinds cheat sheet (`SUPER + /`), and GUI Settings (`SUPER + I`).

## Install

```bash
git clone https://github.com/sadid56/onyxshell.git ~/onyxshell
cd ~/onyxshell
./install.sh
```

Detects your distro, installs official-repo packages (no AUR helper needed on Arch), and backs up existing configs to `~/.config/onyxshell_backup_<timestamp>`.

- **Note**: Screen capture indicator tracks PipeWire video capture streams (Portal/OBS/WebRTC) and excludes OnyxShell previews and webcams; direct compositor capture without PipeWire cannot be detected.

## KDE Plasma Coexistence

Log out fully before switching sessions in SDDM.

- Only replaces `~/.config/hypr`, `~/.config/qs`, and `~/.config/xdg-desktop-portal/hyprland-portals.conf`.
- Terminal/shell theming is isolated under `~/.config/hypr/onyx`; shared GTK, Qt, fonts, KDE configs, and file associations stay untouched.
- Browser profiles, KWallet 6, and existing `~/.config/chrome-flags.conf` are preserved.
- Custom monitor rules go in `~/.config/hypr/monitors.local.lua`.

## Selective Uninstall

> **Warning:** `uninstall.sh` can archive personal configs and remove system-wide packages (which may be shared with KDE or other users). Review [uninstall.sh](uninstall.sh) and always run `--dry-run` first before confirming `UNINSTALL`.

Run from Plasma or a TTY (outside Hyprland):

```bash
./uninstall.sh --dry-run
./uninstall.sh
```

Archived configs move to `~/.config/onyxshell_uninstall_<unique-id>/`. Core system packages, fonts, and `udisks2` are excluded.

## Keybindings & Sync

- Shortcuts: [KEYBINDS.md](KEYBINDS.md)
- Sync live `~/.config/` changes back to repo: `./update.sh`
- Apply repo configs to `~/.config/` (keeps personal state & overrides): `./apply.sh`
- Run tests: `node tests/activation.js && node tests/logic.js && lua tests/dropdown.lua && lua tests/switcher.lua && python3 tests/helpers.py && python3 tests/features.py` (plus `python3 tests/design.py` with PySide6).
