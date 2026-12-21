import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import "core"
import "theme"
import "design"
import "services"
import "modules/bar"
import "modules/bar/components"
import "components/ui"
import "modules/wallpaper"
import "modules/notifications"

QtObject {
    id: root

    property Binding designPreferences: Binding {
        target: Design
        property: "preferences"
        value: root.settingsService
    }

    property bool dndEnabled: false
    property bool isReady: false
    property var startupGraceTimer: Timer {
        id: startupGraceTimer
        interval: 350
        running: true
        repeat: false
        onTriggered: root.isReady = true
    }
    readonly property var activeNotifs: notifServer.trackedNotifications.values
    property var clipboardService: clipService
    property MediaService mediaService: MediaService { id: mediaService }
    property Config shellConfig: Config { id: shellConfig }
    property Paths paths: Paths { id: paths }
    property SettingsService settingsService: settingsService
    property AppService appService: appService
    property Theme rootTheme: rootTheme
    property alias theme: rootTheme

    property var wallpaperBackground: null
    property alias dashboardLoader: popupManager.dashboardLoader
    property alias mediaLoader: popupManager.mediaLoader
    property alias notifsLoader: popupManager.notifsLoader
    property alias calendarLoader: popupManager.calendarLoader
    property alias wifiLoader: popupManager.wifiLoader
    property alias clipboardLoader: popupManager.clipboardLoader
    property alias wallpaperSelectorLoader: popupManager.wallpaperSelectorLoader
    property alias powerMenuLoader: popupManager.powerMenuLoader
    property alias settingsLoader: popupManager.settingsLoader
    property alias emojiLoader: popupManager.emojiLoader
    property alias altTab: popupManager.altTab
    property alias toastNotificationPopup: toastPopup

    property alias errorPopup: popupManager.errorPopup
    property alias trayMenuPopup: popupManager.trayMenuPopup
    property alias confirmationModal: popupManager.confirmationModal
    property alias osdPopup: popupManager.osdPopup

    function confirm(options) {
        if (popupManager && popupManager.confirmationModal) {
            popupManager.confirmationModal.ask(options);
        }
    }

    function closeAllPopupsExcept(excludeLoader) {
        popupManager.closeAllPopupsExcept(excludeLoader);
    }

    function showTrayMenu(trayItem, centerX) {
        popupManager.showTrayMenu(trayItem, centerX);
    }

    function hideTrayMenu() {
        popupManager.hideTrayMenu();
    }

    function toggleLoaderActive(loader, targetXVal) {
        popupManager.toggleLoaderActive(loader, targetXVal);
    }

    function stopLoaderTimerAndActivate(loader, targetXVal) {
        popupManager.stopLoaderTimerAndActivate(loader, targetXVal);
    }

    function restartLoaderTimer(loader) {
        popupManager.restartLoaderTimer(loader);
    }

    function clearAllNotifications() {
        for (const notification of root.activeNotifs.slice()) notification.dismiss();
    }

    function clearNotificationGroup(groupName) {
        for (const notification of root.activeNotifs.slice()) {
            if ((notification.appName || "Other") === groupName) notification.dismiss();
        }
    }

    function setLoaderInactive(loader) {
        popupManager.setLoaderInactive(loader);
    }

    function setWallpaper(filePath) {
        if (wallpaperBackground && typeof wallpaperBackground.setWallpaper === "function") {
            wallpaperBackground.setWallpaper(filePath);
        }
    }

    property var reloadConnection: Connections {
        target: Quickshell

        function onReloadCompleted() {
            Quickshell.inhibitReloadPopup();
            Qt.callLater(() => {
                if (statusBar && typeof statusBar.showNotification === "function") {
                    var cfg = shellConfig;
                    statusBar.showNotification({
                        appName: "Quickshell",
                        summary: "Configuration Reloaded",
                        body: "Quickshell reloaded successfully.",
                        appIcon: cfg ? cfg.getIcon("system/info.svg") : ""
                    });
                }
            });
        }
    }

    property list<QtObject> shellObjects: [
        Theme {
            id: rootTheme
        },

        SysStats {
            id: sysStats
        },

        Clipboard {
            id: clipService
        },

        SettingsService {
            id: settingsService
            rootTheme: rootTheme
        },

        AppService {
            id: appService
        },

        PopupManager {
            id: popupManager
            theme: rootTheme
            statusBar: statusBar
            mediaService: root.mediaService
            clipboardService: root.clipboardService
            activeNotifs: root.activeNotifs
            settingsService: settingsService
            appService: appService
            sysStats: sysStats
        },

        IpcService {
            id: ipcService
            popupManager: popupManager
            statusBar: statusBar
            theme: rootTheme
        },

        Bar {
            id: statusBar
            theme: rootTheme
            sysStats: sysStats
            mediaService: root.mediaService
            popupManager: popupManager
            notifCount: root.activeNotifs.length

            toggleLauncher: () => { popupManager.toggleLoaderActive(popupManager.dashboardLoader); }
            toggleNotifications: () => { popupManager.toggleLoaderActive(popupManager.notifsLoader, statusBar.getNotifX()); }
            toggleCalendar: () => { popupManager.toggleLoaderActive(popupManager.calendarLoader, statusBar.getClockX()); }
            toggleWifi: () => { popupManager.toggleLoaderActive(popupManager.wifiLoader, statusBar.getWifiX()); }
            toggleMedia: () => { popupManager.toggleLoaderActive(popupManager.mediaLoader, statusBar.getMediaX()); }
        },

        ScreenCorners {
            id: screenCorners
            showTop: settingsService.barPosition === "bottom"
            showBottom: !showTop
            radius: (settingsService && settingsService.cornerRadius !== undefined) ? settingsService.cornerRadius : shellConfig.cornerRadius
            color: rootTheme.getColor("surface")
        },

        NotificationToast {
            id: toastPopup
            theme: rootTheme
        },

        NotificationServer {
            id: notifServer
            bodySupported: true
            actionsSupported: true
            imageSupported: true
            onNotification: notification => {
                if (!root.isReady) {
                    notification?.dismiss?.();
                    return;
                }

                if (settingsService && (settingsService.isAppMuted(notification) || settingsService.isAppMuted(notification.appName) || settingsService.isAppMuted(notification.applicationName) || settingsService.isAppMuted(notification.desktopEntry) || settingsService.isAppMuted(notification.appIcon))) {
                    notification?.dismiss?.();
                    return;
                }

                if (root.dndEnabled || (settingsService && settingsService.dndEnabled)) {
                    notification?.dismiss?.();
                    return;
                }

                notification.tracked = true;
                if (root.activeNotifs.length >= 50) root.activeNotifs[0].dismiss();
                if (toastPopup) {
                    toastPopup.showNotification(notification);
                } else if (statusBar && typeof statusBar.showNotification === "function") {
                    statusBar.showNotification(notification);
                }
            }
        }
    ]
}
