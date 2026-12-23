import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import Quickshell.Services.SystemTray
import Quickshell.Hyprland
import "core"
import "core/StateLogic.js" as StateLogic
import "utils/NotificationUtils.js" as NotificationUtils
import "theme"
import "design"
import "services"
import "modules/bar"
import "modules/bar/widgets" as BarWidgets
import "modules/bar/components"
import "components/ui"
import "modules/notifications"

ShellRoot {
    id: root

    property bool dndEnabled: false
    property bool isReady: false
    property var wallpaperBackground: null

    readonly property var activeNotifs: notifServerInst && notifServerInst.trackedNotifications ? notifServerInst.trackedNotifications.values : []

    readonly property alias clipboardService: clipServiceInst
    readonly property alias shellState: shellStateInst
    readonly property alias batteryMonitor: batteryMonitorInst
    readonly property alias privacyService: privacyServiceInst
    readonly property alias recordingService: recordingServiceInst
    readonly property alias displayService: displayServiceInst
    readonly property alias usbStorageService: usbStorageServiceInst
    readonly property alias mediaService: mediaServiceInst
    readonly property alias shellConfig: shellConfigInst
    readonly property alias settingsService: settingsServiceInst
    readonly property alias appService: appServiceInst
    readonly property alias rootTheme: rootThemeInst
    readonly property alias theme: rootThemeInst

    property alias dashboardLoader: popupManagerInst.dashboardLoader
    property alias mediaLoader: popupManagerInst.mediaLoader
    property alias notifsLoader: popupManagerInst.notifsLoader
    property alias calendarLoader: popupManagerInst.calendarLoader
    property alias wifiLoader: popupManagerInst.wifiLoader
    property alias clipboardLoader: popupManagerInst.clipboardLoader
    property alias wallpaperSelectorLoader: popupManagerInst.wallpaperSelectorLoader
    property alias powerMenuLoader: popupManagerInst.powerMenuLoader
    property alias settingsLoader: popupManagerInst.settingsLoader
    property alias keybindsLoader: popupManagerInst.keybindsLoader
    property alias emojiLoader: popupManagerInst.emojiLoader
    property alias usbStorageLoader: popupManagerInst.usbStorageLoader
    property alias altTab: popupManagerInst.altTab
    property alias toastNotificationPopup: toastPopupInst

    property alias errorPopup: popupManagerInst.errorPopup
    property alias trayMenuPopup: popupManagerInst.trayMenuPopup
    property alias confirmationModal: popupManagerInst.confirmationModal
    property alias osdPopup: popupManagerInst.osdPopup

    function confirm(options) {
        if (popupManagerInst && popupManagerInst.confirmationModal) {
            popupManagerInst.confirmationModal.ask(options)
        }
    }

    function closeAllPopupsExcept(excludeLoader) {
        if (popupManagerInst)
            popupManagerInst.closeAllPopupsExcept(excludeLoader)
    }

    function showTrayMenu(trayItem, centerX) {
        if (popupManagerInst)
            popupManagerInst.showTrayMenu(trayItem, centerX)
    }

    function hideTrayMenu() {
        if (popupManagerInst)
            popupManagerInst.hideTrayMenu()
    }

    function toggleLoaderActive(loader, targetXVal) {
        if (popupManagerInst)
            popupManagerInst.toggleLoaderActive(loader, targetXVal)
    }

    function stopLoaderTimerAndActivate(loader, targetXVal) {
        if (popupManagerInst)
            popupManagerInst.stopLoaderTimerAndActivate(loader, targetXVal)
    }

    function restartLoaderTimer(loader) {
        if (popupManagerInst)
            popupManagerInst.restartLoaderTimer(loader)
    }

    function setLoaderInactive(loader) {
        if (popupManagerInst)
            popupManagerInst.setLoaderInactive(loader)
    }

    function clearAllNotifications() {
        var notifs = NotificationUtils.snapshot(root.activeNotifs)
        for (var i = 0; i < notifs.length; i++) {
            notifs[i].dismiss()
        }
    }

    function clearNotificationGroup(groupName) {
        var notifs = NotificationUtils.snapshot(root.activeNotifs)
        for (var i = 0; i < notifs.length; i++) {
            if ((notifs[i].appName || "Other") === groupName) {
                notifs[i].dismiss()
            }
        }
    }

    function setWallpaper(filePath) {
        if (wallpaperBackground && typeof wallpaperBackground.setWallpaper === "function") {
            wallpaperBackground.setWallpaper(filePath)
        }
    }

    Binding {
        target: Tokens
        property: "preferences"
        value: settingsServiceInst
        when: Boolean(Tokens && settingsServiceInst)
    }

    Binding {
        target: Tokens
        property: "reduceMotionOverride"
        value: !shellStateInst.effectiveAnimationsEnabled
        when: Boolean(Tokens && shellStateInst)
    }

    Binding {
        target: Tokens
        property: "shadowsEnabled"
        value: shellStateInst.effectiveShadowsEnabled
        when: Boolean(Tokens && shellStateInst)
    }

    Timer {
        id: startupGraceTimerInst
        interval: 350
        running: true
        repeat: false
        onTriggered: root.isReady = true
    }

    Connections {
        target: Quickshell

        function onReloadFailed(error) {
            Quickshell.inhibitReloadPopup()
            root.errorPopup.errorText = error || "Failed to load configuration."
            root.errorPopup.active = true
        }

        function onReloadCompleted() {
            root.errorPopup.active = false
            Quickshell.inhibitReloadPopup()
            Qt.callLater(() => {
                var payload = {
                    appName: "Quickshell",
                    summary: "Configuration Reloaded",
                    body: "Quickshell reloaded successfully.",
                    appIcon: UiIcons.getIcon("system/info.svg")
                }

                if (statusBarInst && typeof statusBarInst.showNotification === "function") {
                    statusBarInst.showNotification(payload)
                } else if (toastPopupInst && typeof toastPopupInst.showNotification === "function") {
                    toastPopupInst.showNotification(payload)
                }
            })
        }
    }

    Config {
        id: shellConfigInst
    }

    MediaService {
        id: mediaServiceInst
    }

    Theme {
        id: rootThemeInst
        colorsJsonPath: shellConfigInst.quickshellDir + "/colors.json"
        fontFamily: settingsServiceInst.fontFamily
        fontMono: settingsServiceInst.fontMono
        fontSize: settingsServiceInst.fontSize
    }

    Binding {
        target: UiDefaults
        property: "theme"
        value: rootThemeInst
    }

    Binding {
        target: UiIcons
        property: "iconBase"
        value: "file://" + shellConfigInst.iconsDir
    }

    VolumeMonitor {
        onVolumeChanged: (percent, muted) => root.osdPopup.showVolume(percent, muted)
    }

    SysStats {
        id: sysStatsInst
    }

    Clipboard {
        id: clipServiceInst
    }

    SettingsService {
        id: settingsServiceInst
        configDir: shellConfigInst.quickshellDir
        cornerRadius: shellConfigInst.cornerRadius
        onPaletteUpdated: rootThemeInst.reloadColors()
    }

    AppService {
        id: appServiceInst
    }

    ShellStateService {
        id: shellStateInst
        settingsService: settingsServiceInst
        manualDndOverride: root.dndEnabled
    }

    RecordingService {
        id: recordingServiceInst
        settingsService: settingsServiceInst
        notifyCallback: payload => {
            if (toastPopupInst && typeof toastPopupInst.showNotification === "function") {
                toastPopupInst.showNotification(payload)
            }
        }
    }

    PrivacyService {
        id: privacyServiceInst
        recordingService: recordingServiceInst
    }

    BatteryMonitor {
        id: batteryMonitorInst
        settingsService: settingsServiceInst
        shellState: shellStateInst
        toastPopup: toastPopupInst
    }

    DisplayService {
        id: displayServiceInst
        settingsService: settingsServiceInst
    }

    UsbStorageService {
        id: usbStorageServiceInst
    }

    IdleInhibitor {
        id: idleInhibitorInst
        window: statusBarInst
        enabled: Boolean(shellStateInst && shellStateInst.effectiveIdleInhibit && statusBarInst)
    }

    PopupManager {
        id: popupManagerInst
        shellState: shellStateInst
        recordingService: recordingServiceInst
        displayService: displayServiceInst
        usbStorageService: usbStorageServiceInst
        distroIcon: shellConfigInst.getDistroIcon(shellConfigInst.currentDistro)
        quickshellDir: shellConfigInst.quickshellDir
        onClearNotificationsRequested: root.clearAllNotifications()
        onWallpaperRequested: path => root.setWallpaper(path)
        theme: rootThemeInst
        statusBar: statusBarInst
        mediaService: mediaServiceInst
        clipboardService: clipServiceInst
        activeNotifs: root.activeNotifs
        settingsService: settingsServiceInst
        appService: appServiceInst
        sysStats: sysStatsInst
    }

    IpcService {
        id: ipcServiceInst
        popupManager: popupManagerInst
        statusBar: statusBarInst
        theme: rootThemeInst
        shellState: shellStateInst
        recordingService: recordingServiceInst
    }

    Bar {
        id: statusBarInst
        clock24h: settingsServiceInst.clock24h
        theme: rootThemeInst
        sysStats: sysStatsInst
        mediaService: mediaServiceInst
        notifCount: root.activeNotifs.length
        distroIcon: shellConfigInst.getDistroIcon(shellConfigInst.currentDistro)
        trayItems: SystemTray.items.values
        workspaces: Hyprland.workspaces.values
        focusedWorkspaceId: Hyprland.focusedWorkspace?.id ?? 1
        isFullscreen: Boolean(Hyprland.focusedWorkspace?.hasfullscreen || Hyprland.focusedWorkspace?.hasFullscreen)
        wifiActive: popupManagerInst.wifiLoader.isPopupActive
        notifsActive: popupManagerInst.notifsLoader.isPopupActive
        calendarActive: popupManagerInst.calendarLoader.isPopupActive
        mediaActive: popupManagerInst.mediaLoader.isPopupActive
        dashboardActive: popupManagerInst.dashboardLoader.isPopupActive

        isBottom: settingsServiceInst.barPosition === "bottom"
        barHeight: settingsServiceInst.barHeight
        dnd: shellStateInst.effectiveDnd
        statusIndicators: BarWidgets.BarStatusIndicators {
            theme: rootThemeInst
            showMic: privacyServiceInst.micActive && settingsServiceInst.showMicIndicator
            showScreenShare: privacyServiceInst.externalScreenShareActive && settingsServiceInst.showScreenCaptureIndicator
            showRecording: recordingServiceInst.isRecording
            showCaffeine: shellStateInst.caffeineEnabled
            showGaming: shellStateInst.gamingModeEnabled
            driveCount: usbStorageServiceInst.driveCount
            recordingDuration: recordingServiceInst.durationText
            caffeineDuration: shellStateInst.caffeineDurationText
            screenShareTooltip: privacyServiceInst.screenShareTooltip
            micTooltip: privacyServiceInst.micTooltip
            onStopRecordingRequested: recordingServiceInst.stopRecording()
            onGamingToggleRequested: shellStateInst.toggleGamingMode()
            onCaffeineToggleRequested: shellStateInst.toggleCaffeine()
            onMicControlsRequested: popupManagerInst.openMicControls(statusBarInst.getNotifX())
            onStorageRequested: centerX => popupManagerInst.toggleLoaderActive(popupManagerInst.usbStorageLoader, centerX)
        }

        onShowNotification: notification => toastPopupInst.showNotification(notification)
        onLauncherRequested: popupManagerInst.toggleLoaderActive(popupManagerInst.dashboardLoader)
        onNotificationsRequested: popupManagerInst.toggleLoaderActive(popupManagerInst.notifsLoader, statusBarInst.getNotifX())
        onCalendarRequested: popupManagerInst.toggleLoaderActive(popupManagerInst.calendarLoader, statusBarInst.getClockX())
        onWifiRequested: popupManagerInst.toggleLoaderActive(popupManagerInst.wifiLoader, statusBarInst.getWifiX())
        onMediaRequested: popupManagerInst.toggleLoaderActive(popupManagerInst.mediaLoader, statusBarInst.getMediaX())
        onWorkspaceRequested: (workspaceId, workspace) => {
            if (workspace && typeof workspace.activate === "function")
                workspace.activate()
            else
                Quickshell.execDetached(["hyprctl", "eval", "hl.dispatch(hl.dsp.focus({ workspace = " + workspaceId + " }))"])
        }
        onTrayActivationRequested: item => {
            if (item?.activate)
                item.activate()
        }
        onTrayRequested: (item, centerX) => popupManagerInst.showTrayMenu(item, centerX)
        onTrayDismissed: popupManagerInst.hideTrayMenu()
        onSystemMonitorRequested: Quickshell.execDetached([shellConfigInst.homeDir + "/.config/hypr/scripts/terminal.sh", "--class", "sysmon-float", "-e", "htop"])
    }

    ScreenCorners {
        id: screenCornersInst
        isFullscreen: statusBarInst.isFullscreen
        showTop: settingsServiceInst.barPosition === "bottom"
        showBottom: !showTop
        radius: settingsServiceInst.cornerRadius
        color: rootThemeInst.getColor("surface")
    }

    NotificationToast {
        id: toastPopupInst
        theme: rootThemeInst
    }

    NotificationServer {
        id: notifServerInst
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true

        onNotification: notification => {
            if (!notification)
                return
            if (NotificationUtils.isMuted(settingsServiceInst, notification)) {
                notification.dismiss()
                return
            }

            if (notification.lastGeneration) {
                if (!notification.transient)
                    notification.tracked = true
                return
            }

            var isCritical = notification.urgency === NotificationUrgency.Critical
            var manualDnd = root.dndEnabled || Boolean(settingsServiceInst && settingsServiceInst.dndEnabled)
            if (manualDnd && !isCritical) {
                notification.dismiss()
                return
            }

            if (!notification.transient) {
                notification.tracked = true
                while (root.activeNotifs.length > 50) {
                    var oldest = root.activeNotifs[0]
                    if (!oldest)
                        break
                    oldest.dismiss()
                }
            }

            if (!root.isReady)
                return
            if (!StateLogic.shouldShowNotificationToast(shellStateInst.effectiveDnd, isCritical)) {
                return
            }

            if (toastPopupInst && typeof toastPopupInst.showNotification === "function") {
                toastPopupInst.showNotification(notification)
            } else if (statusBarInst && typeof statusBarInst.showNotification === "function") {
                statusBarInst.showNotification(notification)
            }
        }
    }
}
