import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: gamingPrivacyRoot
    Layout.fillWidth: true
    spacing: Tokens.space.inset

    property var theme: UiDefaults.theme
    property var settingsService
    property var shellState: null
    readonly property var vrrOptions: [
        {
            label: "Off",
            value: 0
        },
        {
            label: "Always",
            value: 1
        },
        {
            label: "Fullscreen",
            value: 2
        }
    ]

    SettingSwitchRow {
        theme: gamingPrivacyRoot.theme
        icon: "system/zap.svg"
        title: "Enable Gaming Mode"
        subtitle: "Applies temporary runtime overrides and restores previous settings on exit"
        checked: Boolean(gamingPrivacyRoot.shellState && gamingPrivacyRoot.shellState.gamingModeEnabled)
        onToggled: val => {
            if (gamingPrivacyRoot.shellState)
                gamingPrivacyRoot.shellState.setGamingMode(val)
        }
    }

    SettingSwitchRow {
        theme: gamingPrivacyRoot.theme
        icon: "system/sparkles.svg"
        title: "Disable Animations in Gaming Mode"
        checked: gamingPrivacyRoot.settingsService ? gamingPrivacyRoot.settingsService.gamingDisableAnimations : true
        onToggled: val => {
            if (!gamingPrivacyRoot.settingsService)
                return
            gamingPrivacyRoot.settingsService.gamingDisableAnimations = val
            gamingPrivacyRoot.settingsService.saveSettings(false)
        }
    }

    SettingSwitchRow {
        theme: gamingPrivacyRoot.theme
        icon: "system/opacity.svg"
        title: "Disable Blur & Shadows in Gaming Mode"
        checked: gamingPrivacyRoot.settingsService ? (gamingPrivacyRoot.settingsService.gamingDisableBlur && gamingPrivacyRoot.settingsService.gamingDisableShadows) : true
        onToggled: val => {
            if (!gamingPrivacyRoot.settingsService)
                return
            gamingPrivacyRoot.settingsService.gamingDisableBlur = val
            gamingPrivacyRoot.settingsService.gamingDisableShadows = val
            gamingPrivacyRoot.settingsService.saveSettings(false)
        }
    }

    SettingSwitchRow {
        theme: gamingPrivacyRoot.theme
        icon: "notifications/bell-off.svg"
        title: "Automatic Do Not Disturb in Gaming Mode"
        subtitle: "Critical battery warnings still appear"
        checked: gamingPrivacyRoot.settingsService ? gamingPrivacyRoot.settingsService.gamingAutoDnd : true
        onToggled: val => {
            if (!gamingPrivacyRoot.settingsService)
                return
            gamingPrivacyRoot.settingsService.gamingAutoDnd = val
            gamingPrivacyRoot.settingsService.saveSettings(false)
        }
    }

    SettingSwitchRow {
        theme: gamingPrivacyRoot.theme
        icon: "system/sun.svg"
        title: "Inhibit Idle Lock & Suspend in Gaming Mode"
        checked: gamingPrivacyRoot.settingsService ? gamingPrivacyRoot.settingsService.gamingIdleInhibit : true
        onToggled: val => {
            if (!gamingPrivacyRoot.settingsService)
                return
            gamingPrivacyRoot.settingsService.gamingIdleInhibit = val
            gamingPrivacyRoot.settingsService.saveSettings(false)
        }
    }

    SettingSwitchRow {
        theme: gamingPrivacyRoot.theme
        icon: "system/gpu.svg"
        title: "Request Performance Power Profile"
        subtitle: "System-wide setting; restored on exit if still owned by OnyxShell"
        checked: gamingPrivacyRoot.settingsService ? gamingPrivacyRoot.settingsService.gamingPerformanceProfile : false
        onToggled: val => {
            if (!gamingPrivacyRoot.settingsService)
                return
            gamingPrivacyRoot.settingsService.gamingPerformanceProfile = val
            gamingPrivacyRoot.settingsService.saveSettings(false)
        }
    }

    SettingSwitchRow {
        theme: gamingPrivacyRoot.theme
        icon: "system/zap.svg"
        title: "Allow Tearing (Gaming)"
        subtitle: "Low-latency frames for fullscreen Steam / gamescope"
        checked: gamingPrivacyRoot.settingsService ? gamingPrivacyRoot.settingsService.allowTearing : true
        onToggled: val => {
            if (!gamingPrivacyRoot.settingsService)
                return
            gamingPrivacyRoot.settingsService.allowTearing = val
            gamingPrivacyRoot.settingsService.saveSettings(true)
        }
    }

    SettingSegmentRow {
        theme: gamingPrivacyRoot.theme
        icon: "system/gpu.svg"
        title: "Adaptive Sync (VRR)"
        options: gamingPrivacyRoot.vrrOptions
        currentValue: gamingPrivacyRoot.settingsService ? gamingPrivacyRoot.settingsService.vrrMode : 1
        onSelected: val => {
            if (!gamingPrivacyRoot.settingsService)
                return
            gamingPrivacyRoot.settingsService.vrrMode = val
            gamingPrivacyRoot.settingsService.saveSettings(true)
        }
    }

    UI.Divider {
        theme: gamingPrivacyRoot.theme
        horizontal: true
        Layout.fillWidth: true
        Layout.topMargin: Tokens.space.sm
        Layout.bottomMargin: Tokens.space.xs
    }

    SettingSwitchRow {
        theme: gamingPrivacyRoot.theme
        icon: "audio/mic.svg"
        title: "Microphone Activity Indicator"
        subtitle: "Show status bar indicator when apps actively capture the microphone"
        checked: gamingPrivacyRoot.settingsService ? gamingPrivacyRoot.settingsService.showMicIndicator : true
        onToggled: val => {
            if (!gamingPrivacyRoot.settingsService)
                return
            gamingPrivacyRoot.settingsService.showMicIndicator = val
            gamingPrivacyRoot.settingsService.saveSettings(false)
        }
    }

    SettingSwitchRow {
        theme: gamingPrivacyRoot.theme
        icon: "system/monitor.svg"
        title: "Screen Capture Indicator"
        subtitle: "Show status bar indicator for PipeWire screen sharing and recording"
        checked: gamingPrivacyRoot.settingsService ? gamingPrivacyRoot.settingsService.showScreenCaptureIndicator : true
        onToggled: val => {
            if (!gamingPrivacyRoot.settingsService)
                return
            gamingPrivacyRoot.settingsService.showScreenCaptureIndicator = val
            gamingPrivacyRoot.settingsService.saveSettings(false)
        }
    }
}
