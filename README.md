# Onyxshell

A minimal, fast **Hyprland + Quickshell** desktop setup with dynamic Material You theming, Lua and Python helpers, and multi-distro installation support (**Arch Linux**, **Fedora**, **openSUSE**).

![Onyxshell Desktop](assets/desktop.png)

## Highlights

- **Quickshell Notch Bar & Widgets** — Workspaces, active window, MPRIS media, clock/calendar, quick settings, notifications, tray, and power menu.
- **Window Overview** — Tap left Super to browse regular workspaces on the focused display. Search by app, window title or workspace number. Use arrows or Tab to select, Enter to switch and Escape to dismiss. Click × to request window closure. The selected preview is live and other visible cards use snapshots.
- **Built-in Pickers** — App launcher (`ALT + SPACE`), Alt+Tab switcher, clipboard history (`SUPER + V`), emoji picker (`SUPER + ,`), and dropdown terminal (`SUPER + Q`).
- **Quickshell services** — PipeWire audio, Wi-Fi discovery and connections, Alt+Tab, and wallpaper indexing use Quickshell and Qt APIs. Use Quickshell 0.3.2 with Networking support and Qt's FolderListModel. Brightness uses brightnessctl. Power profiles and media use native Quickshell APIs. Night Light uses hyprsunset.
- **Shortcuts and clipboard** — Hyprland Lua handles the dropdown terminal. Python 3 scripts manage floating window geometry and binary clipboard previews using only the standard library, `cliphist` and `wl-copy`. No compiler or pip packages are required. Previews are private to the user under `$XDG_RUNTIME_DIR/onyxshell-clipboard`.

## Install

```bash
git clone https://github.com/sadid56/onyxshell.git ~/onyxshell
cd ~/onyxshell
./install.sh
```

The installer detects your distro, installs official-repo packages (no AUR helper required on Arch), backs up existing configs to `~/.config/onyxshell_backup_<timestamp>`, and optionally configures `greetd` (if no display manager is enabled), `fish`, and suggests Colloid icons. Required commands are checked before replacing configs. Fedora and openSUSE may require additional repositories.

## KDE Plasma and Hyprland

Choose one desktop at a time in SDDM. Log out fully before switching. Simultaneous sessions under one account share the user bus, secrets service and other resources.

- The installer backs up and replaces `~/.config/hypr`, `~/.config/qs` and `~/.config/xdg-desktop-portal/hyprland-portals.conf`. Plasma detection skips greeter, login shell and icon setup even with `--yes`.
- Super+Return and the dropdown use private Kitty and Fish settings under `~/.config/hypr/onyx`. Matugen writes there and to the Hyprland and Quickshell palettes. Open a new terminal to see updated terminal colors. Launching Kitty directly uses your normal settings.
- Apps keep the same profiles and data across desktops. Existing Chrome flags are preserved. On Plasma systems with no flags file the installer sets shared Chrome flags for Wayland, Wayland IME, dark mode and KWallet 6. Both sessions need access to the same unlocked wallet. Avoid changing the backend of an existing encrypted profile. Shared GTK, Qt, fonts and file associations stay untouched. Onyxshell does not start a secrets daemon. Apps may still use your account’s D-Bus services. The Arch package step can install system-wide dependencies and fonts.
- On upgrade, an unchanged legacy `environment.d/qs.conf` moves into the backup. Review any custom copy. Restore shared settings changed by older installers from your original backups if needed. Restart the user session before testing.
- Verify Plasma appearance and defaults, log out, then check `hyprctl configerrors`, wallpaper, terminal, screen sharing and logout in Hyprland. Log back into Plasma and compare settings.

## Shell appearance and accessibility

[Design.qml](.config/qs/design/Design.qml) defines spacing, corner sizes, icon sizes, type scales and motion. Matugen supplies semantic colors through [Theme.qml](.config/qs/theme/Theme.qml). Change font size and corner radius under Appearance. The Animations switch under Layout controls shell transitions, loading effects and Hyprland animations. Toast timeouts remain independent.

Use Tab and Shift+Tab to move between settings controls, Space or Enter to activate buttons, and the arrows, Home or End to adjust sliders. The settings sidebar uses icons on narrow screens.

Run `python3 tests/design.py` with PySide6 to check shared controls and the settings layout offscreen. Set `QT_SCALE_FACTOR=1.25` to test fractional scaling. The test substitutes Qt items for Quickshell windows and services.

## Session behavior

- SUPER + SHIFT + V clears the current clipboard, cliphist history, image previews and pins. Pins store cliphist IDs. History itself may contain sensitive text.
- Hypridle runs in a transient user unit named onyx-idle-INSTANCE.service. If the user manager is unavailable at login, direct startup keeps idle locking available but new timeout settings require a fresh session.
- Set output-specific rules in ~/.config/hypr/monitors.local.lua using hl.monitor with an explicit output name. The Settings scale applies to unmatched displays.
- After an upgrade, log out and start a fresh Hyprland session. Verify automatic lock, suspend and resume before relying on the new settings.

## Selective uninstall

> **Warning:** `uninstall.sh` can archive personal configs and remove system-wide packages (which may already have been installed or used by KDE/other users). Review [uninstall.sh](uninstall.sh) and always run `--dry-run` first to verify what will be touched before confirming `UNINSTALL`.

Log out of Hyprland and run from Plasma or a TTY as your normal user.

```bash
./uninstall.sh --dry-run
./uninstall.sh
```

Choose numbers separated by spaces in each menu. Enter skips a menu and `q` cancels. Nothing is preselected. Review the plan and type `UNINSTALL` to apply it.

- Selected configs move to `~/.config/onyxshell_uninstall_<unique-id>/` with their relative paths intact. Selecting `hypr` includes **all** personal edits and nested configs. Select individual private folders instead to keep the rest. To restore, move an archived item back under `~/.config` after checking that its destination is free. Earlier installation backups remain separate.
- The portal file is offered only if identical to the repository copy. Chrome flags and browser data are preserved. Shared desktop configs and linked paths are skipped.
- Package candidates may predate Onyxshell or be used by other users. Keep anything you still need. Login shells, core audio and networking packages, fonts and shared portal backends are excluded.
- Arch and derivatives use Pacman. Fedora and openSUSE use RPM directly to check and remove only the selected packages. RPM runs a test transaction before archiving and has no additional confirmation after `UNINSTALL`. Matugen installed by Cargo appears separately as `cargo:matugen` on Fedora and openSUSE.
- If removal fails or Pacman is cancelled, configs stay archived. Unrecognized distributions can archive configs only.

## Keybindings & Sync

- Full keybindings list: [KEYBINDS.md](KEYBINDS.md)
- Sync live `~/.config/` changes back to this repo:
  ```bash
  ./update.sh
  ```
