import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: notifRoot
    Layout.fillWidth: true
    spacing: Tokens.space.inset

    property var theme: UiDefaults.theme
    property var settingsService
    property var appService

    RowLayout {
        spacing: Tokens.space.sm

        UI.Icon {
            size: Tokens.icon.md
            icon: "notifications/bell.svg"
            color: notifRoot.theme.getColor("primary")
        }

        UI.Typography {
            theme: notifRoot.theme
            text: "Behavior"
            variant: "titleSmall"
            font.bold: true
            colorRole: "onSurface"
        }
    }

    SettingSwitchRow {
        theme: notifRoot.theme
        icon: (notifRoot.settingsService?.dndEnabled ?? false) ? "notifications/bell-off.svg" : "notifications/bell.svg"
        title: "Do Not Disturb"
        subtitle: "Silence incoming toast notifications"
        checked: notifRoot.settingsService?.dndEnabled ?? false
        onToggled: val => {
            if (!notifRoot.settingsService)
                return
            notifRoot.settingsService.dndEnabled = val
            notifRoot.settingsService.saveSettings(false)
        }
    }

    SettingSwitchRow {
        theme: notifRoot.theme
        icon: "system/app-window.svg"
        title: "Fullscreen Automatic DND"
        subtitle: "Suppress ordinary toasts while a fullscreen app or game is active"
        checked: notifRoot.settingsService?.fullscreenAutoDnd ?? true
        onToggled: val => {
            if (!notifRoot.settingsService)
                return
            notifRoot.settingsService.fullscreenAutoDnd = val
            notifRoot.settingsService.saveSettings(false)
        }
    }

    SettingSwitchRow {
        theme: notifRoot.theme
        icon: "battery/battery-2.svg"
        title: "Low Battery Notifications"
        subtitle: "Warn at 20%, 10% and 5% (critical alerts bypass DND)"
        checked: notifRoot.settingsService?.batteryNotifications ?? true
        onToggled: val => {
            if (!notifRoot.settingsService)
                return
            notifRoot.settingsService.batteryNotifications = val
            notifRoot.settingsService.saveSettings(false)
        }
    }

    SettingStepperRow {
        theme: notifRoot.theme
        icon: "system/clock.svg"
        title: "Toast Timeout"
        suffix: "s"
        min: 2
        max: 15
        value: notifRoot.settingsService?.notifTimeout ?? 5
        onChanged: val => {
            if (!notifRoot.settingsService)
                return
            notifRoot.settingsService.notifTimeout = val
            notifRoot.settingsService.saveSettings(false)
        }
    }

    NotifAppsSection {
        theme: notifRoot.theme
        settingsService: notifRoot.settingsService
        appService: notifRoot.appService
    }
}
