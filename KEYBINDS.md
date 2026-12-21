# ⌨️ Onyxshell Keybindings

Comprehensive list of all default keyboard shortcuts and mouse gestures configured in Onyxshell.

> [!TIP]
> - `SUPER` refers to the Windows / Command key.
> - `ALT` refers to the Alt / Option key.
> - Keybindings can be customized in [`~/.config/hypr/lua/keybinds.lua`](.config/hypr/lua/keybinds.lua).

---

## 🚀 Application Launchers & Desktop Navigation

| Keybinding | Action |
| :--- | :--- |
| `Left SUPER` (tap alone) | Toggle **Current Workspace Overview** (with Move to Workspace 1–9 selector) |
| `SUPER + A` | Toggle **All Workspaces Overview** (grouped by workspace, search by app/title/workspace) |
| `ESC` (in Overview) | Close expanded workspace selector first, then close Overview |
| `SUPER + RETURN` | Open Default Terminal (Kitty) |
| `ALT + SPACE` | **Open Quickshell Application Launcher** |
| `SUPER + Q` | Toggle Dropdown Scratchpad Terminal |
| `SUPER + E` | Open File Manager (Dolphin / Nautilus) |
| `SUPER + B` | Launch Default Browser |
| `SUPER + ALT + L` | Lock Screen (Hyprlock) |
| `SUPER + M` | Open Power Menu (`L` Lock, `S` Suspend, `O` Logout, `R` Reboot, `P` Power Off) |
| `SUPER + I` | Open Onyxshell Settings |
| `SUPER + /` | Open Keyboard Shortcuts Cheat Sheet Popup |
| `SUPER + SHIFT + R` | Reload Hyprland & Desktop Shell |
| `SUPER + SHIFT + B` | Toggle Top Bar Visibility |

---

## 📋 Clipboard, Emoji & Notifications

| Keybinding | Action |
| :--- | :--- |
| `SUPER + V` | Open Clipboard History Manager |
| `SUPER + SHIFT + V` | Wipe Clipboard History |
| `SUPER + ,` (Comma) | Open Emoji Picker |
| `SUPER + N` | Open Notification Center & Quick Settings |

---

## 🪟 Window Management

| Keybinding | Action |
| :--- | :--- |
| `SUPER + X` | Close Focused Window |
| `SUPER + SPACE` | Toggle Single Window Floating |
| `SUPER + SHIFT + SPACE` | Toggle All Windows on Workspace Floating |
| `SUPER + F` | Toggle Fullscreen / Maximized |
| `SUPER + \` | Toggle Split Direction |
| `ALT + TAB` | Cycle & Switch Windows (Alt+Tab Switcher) |
| `ALT + SHIFT + TAB` | Cycle Windows Backward |
| `SUPER + G` | Toggle Window Group (Tabbed Mode) |
| `SUPER + ]` / `SUPER + [` | Next / Previous Window in Group |
| `SUPER + Left / Down / Up / Right` | Focus Window (or `SUPER + H / J / K / L`) |
| `SUPER + Left Mouse Click` | Drag / Move Window |
| `SUPER + Right Mouse Click` | Resize Window |

---

## ↔️ Window Resizing & Moving

| Keybinding | Action |
| :--- | :--- |
| `SUPER + SHIFT + H / J / K / L` | Resize Window (Left / Down / Up / Right) |
| `SUPER + SHIFT + Arrow Keys` | Resize Window (Left / Down / Up / Right) |
| `SUPER + CTRL + H / J / K / L` | Move Window in Direction |
| `SUPER + CTRL + Arrow Keys` | Move Window in Direction |

---

## 🌌 Workspaces & Scratchpad

| Keybinding | Action |
| :--- | :--- |
| `SUPER + 1..9, 0` | Switch to Workspace 1..10 |
| `SUPER + SHIFT + 1..9, 0` | Move Focused Window to Workspace 1..10 |
| `SUPER + TAB` | Switch to Previous Workspace |
| `SUPER + Scroll Up / Down` | Cycle through Workspaces |
| `SUPER + S` | **Toggle Special Workspace (Scratchpad)** |
| `SUPER + CTRL + S` | **Move Window into Special Workspace** |
| `SUPER + CTRL + Y` | **Move Window out of Special Workspace** |

---

## 📸 Screenshots & System Tools

| Keybinding | Action |
| :--- | :--- |
| `SUPER + SHIFT + S` | Interactive Region Screenshot (Grim + Slurp) |
| `PRINT` | Interactive Region Screenshot |
| `SUPER + PRINT` | Active Window Screenshot |
| `SUPER + SHIFT + PRINT` | Full Monitor / Output Screenshot |
| `SUPER + SHIFT + W` | Open Wallpaper Selector |
| `SUPER + SHIFT + E` | Open Shutdown Confirmation Modal |

---

## 🔊 Hardware & Media Keys

| Keybinding | Action |
| :--- | :--- |
| `XF86AudioRaiseVolume` | Increase Volume (+5%) |
| `XF86AudioLowerVolume` | Decrease Volume (-5%) |
| `XF86AudioMute` | Toggle Output Audio Mute |
| `XF86AudioMicMute` | Toggle Microphone Mute |
| `XF86MonBrightnessUp` | Increase Screen Brightness (+5%) |
| `XF86MonBrightnessDown` | Decrease Screen Brightness (-5%) |
| `XF86AudioPlay` / `Pause` | Play / Pause Media |
| `XF86AudioNext` / `Prev` | Next / Previous Media Track |
