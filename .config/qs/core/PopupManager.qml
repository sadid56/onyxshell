import QtQuick
import Quickshell
import Quickshell.Wayland
import "../modules/notifications"
import "../modules/calendar"
import "../modules/clipboard"
import "../modules/overview"
import "../modules/app_launcher"
import "../modules/power_menu"
import "../modules/settings"
import "../modules/keybinds"
import "../modules/emoji"
import "../modules/wallpaper"
import "../components/modals"
import "../modules/bar/components"
import "../components/ui"
import "../services"
import "../design"

QtObject {
    id: popupManager
    readonly property var manager: popupManager

    property var theme: null
    property var statusBar: null
    property var mediaService: null
    property var clipboardService: null
    property var settingsService: null
    property var shellState: null
    property var recordingService: null
    property var displayService: null
    property var usbStorageService: null
    property string distroIcon: ""
    property string quickshellDir: Quickshell.env("HOME") + "/.config/qs"
    signal clearNotificationsRequested
    signal wallpaperRequested(string path)
    property var appService: null
    property var sysStats: null
    property var activeNotifs: []

    property alias dashboardLoader: dashboardLoader
    property alias mediaLoader: mediaLoader
    property alias notifsLoader: notifsLoader
    property alias calendarLoader: calendarLoader
    property alias wifiLoader: wifiLoader
    property alias clipboardLoader: clipboardLoader
    property alias wallpaperSelectorLoader: wallpaperSelectorLoader
    property alias powerMenuLoader: powerMenuLoader
    property alias settingsLoader: settingsLoader
    property alias keybindsLoader: keybindsLoader
    property alias emojiLoader: emojiLoader
    property alias overviewLoader: overviewLoader
    property alias usbStorageLoader: usbStorageLoader
    property alias errorPopup: errorPopup
    property alias trayMenuPopup: trayMenuPopup
    property alias confirmationModal: confirmationModal
    property alias osdPopup: osdPopup

    property real activeCenterPopupWidth: 0

    function updateCenterPopupWidth() {
        if (dashboardLoader.loaded && dashboardLoader.item && dashboardLoader.item.active) {
            activeCenterPopupWidth = dashboardLoader.item.popupWidth || Tokens.panel.launcherWidth
            return
        }
        if (calendarLoader.loaded && calendarLoader.item && calendarLoader.item.active) {
            activeCenterPopupWidth = calendarLoader.item.popupWidth || Tokens.panel.wide
            return
        }
        if (clipboardLoader.loaded && clipboardLoader.item && clipboardLoader.item.active) {
            activeCenterPopupWidth = clipboardLoader.item.popupWidth || Tokens.panel.wide
            return
        }
        activeCenterPopupWidth = 0
    }

    function showNotification(notif) {
        if (statusBar && typeof statusBar.showNotification === "function") {
            statusBar.showNotification(notif)
        }
    }

    function closeAllPopupsExcept(excludeLoader) {
        var loaders = [dashboardLoader, notifsLoader, calendarLoader, wifiLoader, clipboardLoader, wallpaperSelectorLoader, powerMenuLoader, settingsLoader, keybindsLoader, emojiLoader, mediaLoader, overviewLoader, usbStorageLoader]
        for (var i = 0; i < loaders.length; i++) {
            var l = loaders[i]
            if (l !== excludeLoader && l.loaded && l.item)
                l.item.active = false
        }
        if (trayMenuPopup && trayMenuPopup !== excludeLoader && trayMenuPopup.active) {
            trayMenuPopup.active = false
        }
        updateCenterPopupWidth()
    }

    function showTrayMenu(trayItem, centerX) {
        closeAllPopupsExcept(trayMenuPopup)
        trayMenuPopup.closeTimer.stop()
        if (trayItem && trayItem.menu && trayItem.menu.menu)
            trayItem.menu.menu.updateLayout()
        trayMenuPopup.activeTrayItem = trayItem
        trayMenuPopup.targetX = centerX
        trayMenuPopup.active = true
    }

    function hideTrayMenu() {
        trayMenuPopup.closeTimer.restart()
    }

    function toggleOverview(mode) {
        const targetMode = mode === "all" ? "all" : "current"
        if (!overviewLoader.loaded) {
            closeAllPopupsExcept(overviewLoader)
            overviewLoader.loaded = true
            Qt.callLater(() => {
                if (overviewLoader.item) {
                    overviewLoader.item.mode = targetMode
                    overviewLoader.item.active = true
                }
                updateCenterPopupWidth()
            })
            return
        }
        const item = overviewLoader.item
        if (!item)
            return
        if (item.active && item.mode === targetMode) {
            item.active = false
        } else {
            if (!item.active)
                closeAllPopupsExcept(overviewLoader)
            item.mode = targetMode
            item.active = true
        }
        updateCenterPopupWidth()
    }

    function toggleLoaderActive(loader, targetXVal) {
        if (!loader.loaded) {
            closeAllPopupsExcept(loader)
            loader.loaded = true
            Qt.callLater(() => {
                if (loader.item) {
                    if (targetXVal !== undefined && "targetX" in loader.item)
                        loader.item.targetX = targetXVal
                    loader.item.active = true
                }
                updateCenterPopupWidth()
            })
        } else if (loader.item) {
            if (targetXVal !== undefined && "targetX" in loader.item)
                loader.item.targetX = targetXVal
            var nextState = !loader.item.active
            if (nextState)
                closeAllPopupsExcept(loader)
            loader.item.active = nextState
            updateCenterPopupWidth()
        }
    }

    function stopLoaderTimerAndActivate(loader, targetXVal) {
        closeAllPopupsExcept(loader)
        if (!loader.loaded) {
            loader.loaded = true
            Qt.callLater(() => {
                if (loader.item) {
                    if (targetXVal !== undefined && "targetX" in loader.item)
                        loader.item.targetX = targetXVal
                    loader.item.closeTimer?.stop?.()
                    loader.item.active = true
                }
                updateCenterPopupWidth()
            })
        } else if (loader.item) {
            if (targetXVal !== undefined && "targetX" in loader.item)
                loader.item.targetX = targetXVal
            loader.item.closeTimer?.stop?.()
            loader.item.active = true
            updateCenterPopupWidth()
        }
    }

    function restartLoaderTimer(loader) {
        if (loader.loaded && loader.item && loader.item.closeTimer && typeof loader.item.closeTimer.restart === "function") {
            loader.item.closeTimer.restart()
        }
    }

    function openMicControls(targetXVal) {
        stopLoaderTimerAndActivate(notifsLoader, targetXVal)
        Qt.callLater(() => {
            if (notifsLoader.item) {
                notifsLoader.item.micExpanded = true
            }
        })
    }

    function setLoaderInactive(loader) {
        if (loader.loaded && loader.item) {
            loader.item.active = false
            updateCenterPopupWidth()
        }
    }

    property list<QtObject> elements: [
        AutoUnloadLoader {
            id: mediaLoader
            sourceComponent: MediaPopup {
                theme: popupManager.theme
                mediaService: popupManager.mediaService
            }
        },
        AutoUnloadLoader {
            id: notifsLoader
            sourceComponent: NotificationCenter {
                theme: popupManager.theme
                statusBar: popupManager.statusBar
                shellState: popupManager.shellState
                settingsService: popupManager.settingsService
                recordingService: popupManager.recordingService
                activeNotifs: popupManager.activeNotifs
                onSettingsRequested: popupManager.toggleLoaderActive(settingsLoader)
                onClearRequested: popupManager.clearNotificationsRequested()
                onBrightnessRequested: value => osdPopup.showBrightness(value)
                onNightLightRequested: (value, enabled) => osdPopup.showNightLight(value, enabled)
            }
        },
        AutoUnloadLoader {
            id: calendarLoader
            onItemInitialized: item => {
                item.activeChanged.connect(() => {
                    popupManager.updateCenterPopupWidth()
                })
            }
            sourceComponent: CalendarPopup {
                theme: popupManager.theme
            }
        },
        AutoUnloadLoader {
            id: wifiLoader
            sourceComponent: WifiPopup {
                theme: popupManager.theme
            }
        },
        AutoUnloadLoader {
            id: clipboardLoader
            onItemInitialized: item => {
                item.activeChanged.connect(() => {
                    popupManager.updateCenterPopupWidth()
                })
            }
            sourceComponent: ClipboardManager {
                theme: popupManager.theme
                clipService: popupManager.clipboardService
            }
        },
        AutoUnloadLoader {
            id: wallpaperSelectorLoader
            sourceComponent: WallpaperSelector {
                theme: popupManager.theme
                settingsService: popupManager.settingsService
                quickshellDir: popupManager.quickshellDir
                onWallpaperRequested: path => popupManager.wallpaperRequested(path)
            }
        },
        AutoUnloadLoader {
            id: dashboardLoader
            onItemInitialized: item => {
                item.activeChanged.connect(() => {
                    popupManager.updateCenterPopupWidth()
                })
            }
            sourceComponent: AppLauncher {
                theme: popupManager.theme
                appService: popupManager.appService
            }
        },
        AutoUnloadLoader {
            id: powerMenuLoader
            sourceComponent: PowerMenuPopup {
                theme: popupManager.theme
                suspendSupported: powerService.suspendSupported
                onActionRequested: action => powerService.execute(action)
            }
        },
        AutoUnloadLoader {
            id: settingsLoader
            sourceComponent: SettingsWindow {
                theme: manager.theme
                settingsService: manager.settingsService
                recordingService: manager.recordingService
                displayService: manager.displayService
                shellState: manager.shellState
                distroIcon: manager.distroIcon
                onWallpaperRequested: manager.toggleLoaderActive(wallpaperSelectorLoader)
                onEditRequested: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/scripts/terminal.sh", "-e", "nvim", manager.quickshellDir + "/user_settings.json"])
                onReloadRequested: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/scripts/reload.sh"])
                onResetRequested: confirmationModal.ask({
                    title: "Reset Settings",
                    message: "Restore default Appearance, Layout, Input, and Notification settings?",
                    icon: "categories/category-settings.svg",
                    confirmText: "Reset",
                    cancelText: "Cancel",
                    isDanger: true,
                    onConfirm: () => manager.settingsService?.resetToDefaults()
                })
                sysStats: manager.sysStats
                appService: manager.appService
            }
        },
        AutoUnloadLoader {
            id: keybindsLoader
            sourceComponent: KeybindsPopup {
                theme: popupManager.theme
            }
        },
        AutoUnloadLoader {
            id: emojiLoader
            sourceComponent: EmojiPicker {
                theme: popupManager.theme
                emojisPath: popupManager.quickshellDir + "/assets/emojis.json"
            }
        },
        PowerService {
            id: powerService
        },
        WindowService {
            id: windowServiceObj
        },
        AutoUnloadLoader {
            id: overviewLoader
            loaded: true
            autoUnloadEnabled: false
            sourceComponent: Overview {
                wallpaperPath: popupManager.quickshellDir + "/current_wallpaper"
                theme: popupManager.theme
                windowService: windowServiceObj
                appService: popupManager.appService
            }
        },
        AutoUnloadLoader {
            id: usbStorageLoader
            sourceComponent: UsbStoragePopup {
                usbStorageService: popupManager.usbStorageService
                theme: popupManager.theme
            }
        },
        ErrorPopup {
            id: errorPopup
            theme: popupManager.theme
            onCopyRequested: text => Quickshell.execDetached(["wl-copy", "--", text])
        },
        TrayMenuPopup {
            id: trayMenuPopup
            theme: popupManager.theme
        },
        ConfirmationModal {
            id: confirmationModal
            theme: popupManager.theme
        },
        OsdPopup {
            id: osdPopup
            theme: popupManager.theme
        }
    ]
}
