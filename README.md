# Onyxshell

A minimal, fast **Hyprland + Quickshell** desktop setup with dynamic Material You theming, native C helpers, and multi-distro installation support (**Arch Linux**, **Fedora**, **openSUSE**).

![Onyxshell Desktop](assets/desktop.png)

## Highlights

- **Quickshell Notch Bar & Widgets** — Workspaces, active window, MPRIS media, clock/calendar, quick settings, notifications, tray, and power menu.
- **Built-in Pickers** — App launcher (`ALT + SPACE`), Alt+Tab switcher, clipboard history (`SUPER + V`), emoji picker (`SUPER + ,`), and dropdown terminal (`SUPER + Q`).
- **Native C Helpers (`c_tools`)** — `quick_stats`, `toggle_float`, `hypr_dropdown`, `alt_tab_clients`, `wifi_fast_scan`, `fast_wallpapers`, and `decode_clip`.
- **Daily-Driver Defaults** — XWayland enabled, Firefox shortcut, NetworkManager, dynamic AC detection in `hypridle`, Quickshell crash watchdog (`start_qs.sh`), and Steam/gaming rules.

## Install

```bash
git clone https://github.com/sadid56/onyxshell.git ~/onyxshell
cd ~/onyxshell
./install.sh
```

The installer detects your distro, installs official-repo packages (no AUR helper required on Arch), backs up existing configs to `~/.config/onyxshell_backup_<timestamp>`, compiles `c_tools`, and optionally configures `greetd` (if no display manager is enabled), `fish`, and Colloid icons.

## KDE Plasma and Hyprland

Choose one desktop at a time in SDDM. Log out fully before switching. Simultaneous sessions under one account share the user bus, secrets service and other resources.

- The installer backs up and replaces `~/.config/hypr`, `~/.config/qs` and `~/.config/xdg-desktop-portal/hyprland-portals.conf`. Plasma detection skips greeter, login shell and icon setup even with `--yes`.
- Super+Return and the dropdown use private Kitty and Fish settings under `~/.config/hypr/onyx`. Matugen writes there and to the Hyprland and Quickshell palettes. Open a new terminal to see updated terminal colors. Launching Kitty directly uses your normal settings.
- Shared GTK, Qt, fonts, browser and file associations stay untouched. Onyxshell does not start a secrets daemon. Apps may still use your account’s D-Bus services. The Arch package step can install system-wide dependencies and fonts.
- On upgrade, an unchanged legacy `environment.d/qs.conf` moves into the backup. Review any custom copy. Restore shared settings changed by older installers from your original backups if needed. Restart the user session before testing.
- Verify Plasma appearance and defaults, log out, then check `hyprctl configerrors`, wallpaper, terminal, screen sharing and logout in Hyprland. Log back into Plasma and compare settings.

## Selective uninstall

> **Warning:** `uninstall.sh` can archive personal configs and remove system-wide packages (which may already have been installed or used by KDE/other users). Review [uninstall.sh](uninstall.sh) and always run `--dry-run` first to verify what will be touched before confirming `UNINSTALL`.

Log out of Hyprland and run from Plasma or a TTY as your normal user.

```bash
./uninstall.sh --dry-run
./uninstall.sh
```

Choose numbers separated by spaces in each menu. Enter skips a menu and `q` cancels. Nothing is preselected. Review the plan and type `UNINSTALL` to apply it.

- Selected configs move to `~/.config/onyxshell_uninstall_<unique-id>/` with their relative paths intact. Selecting `hypr` includes **all** personal edits and nested configs. Select individual private folders instead to keep the rest. To restore, move an archived item back under `~/.config` after checking that its destination is free. Earlier installation backups remain separate.
- The portal file and Chrome flags are offered only if identical to the repository copies. Shared desktop configs and linked paths are skipped.
- Package candidates may predate Onyxshell or be used by other users. Keep anything you still need. Login shells, core audio and networking packages, fonts and shared portal backends are excluded.
- Arch and derivatives use Pacman. Fedora and openSUSE use RPM directly to check and remove only the selected packages. RPM runs a test transaction before archiving and has no additional confirmation after `UNINSTALL`. Matugen installed by Cargo appears separately as `cargo:matugen` on Fedora and openSUSE.
- If removal fails or Pacman is cancelled, configs stay archived. Unrecognized distributions can archive configs only.

## Keybindings & Sync

- Full keybindings list: [KEYBINDS.md](KEYBINDS.md)
- Sync live `~/.config/` changes back to this repo:
  ```bash
  ./update.sh
  ```
