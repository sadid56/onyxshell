# Onyxshell

A minimal **Hyprland + Quickshell** desktop with Material You theming (Matugen), Lua + Python helpers, and **Arch / Fedora / openSUSE** support.

| ![Quick Settings](assets/quick-settings.jpg) | ![Settings](assets/settings.jpg) |
| :---: | :---: |
| ![Window Overview](assets/overview.jpg) | ![Clipboard History](assets/clipboard.jpg) |

## Features

| Category | Included |
| :--- | :--- |
| **Bar & Quick Settings** | Workspaces, MPRIS media, clock/calendar, Wi-Fi/Bluetooth, audio input/output + per-app mixer, tray, notifications, power menu (with suspend) |
| **Overview** | `Left SUPER` (current workspace + Move 1–9), `SUPER + A` (all workspaces) |
| **Daily & Privacy** | Battery alerts (`20%`/`10%`/`5%`), Caffeine, PipeWire mic & screen-capture indicators, UDisks2 USB popup |
| **Gaming & Display** | Gaming Mode, fullscreen auto DND, per-monitor refresh rate switcher (15s rollback), screen recording (`gpu-screen-recorder` / `wf-recorder`) |
| **Pickers & Settings** | Launcher (`ALT + SPACE`), Alt+Tab (`ALT + TAB`), clipboard (`SUPER + V`), emoji (`SUPER + ,`), dropdown (`SUPER + Q`), keybinds (`SUPER + /`), Settings (`SUPER + I`) |

## Install & Update

```bash
git clone https://github.com/sadid56/onyxshell.git ~/onyxshell
cd ~/onyxshell
./install.sh
```

To update later while keeping personal settings, overrides, and generated palettes:

```bash
git pull
./update.sh --dry-run   # preview changes
./update.sh             # apply & reload
```

## KDE Plasma Coexistence

Log out fully before switching sessions. Only `~/.config/hypr`, `~/.config/qs`, and `xdg-desktop-portal/hyprland-portals.conf` are replaced; terminal theming stays isolated under `~/.config/hypr/onyx`. Shared GTK/Qt/KDE configs, browser profiles, and KWallet 6 remain untouched. Custom monitor rules go in `~/.config/hypr/monitors.local.lua`.

## Uninstall

> **Warning:** `uninstall.sh` can archive personal configs and remove system-wide packages (which may be shared with KDE or other users). Review [uninstall.sh](uninstall.sh) and always run `--dry-run` first.

Run outside Hyprland:

```bash
./uninstall.sh --dry-run
./uninstall.sh
```

## Links

- Keybindings: [KEYBINDS.md](KEYBINDS.md)
- Sync live `~/.config/` back to repo: `./sync.sh`
