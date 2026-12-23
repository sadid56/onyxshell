import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: layoutRoot
    Layout.fillWidth: true
    spacing: Tokens.space.inset

    property var theme: UiDefaults.theme
    property var settingsService

    readonly property var barPosOptions: [
        {
            label: "Top",
            value: "top"
        },
        {
            label: "Bottom",
            value: "bottom"
        }
    ]

    readonly property var clockFormatOptions: [
        {
            label: "12-hour",
            value: false
        },
        {
            label: "24-hour",
            value: true
        }
    ]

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

    RowLayout {
        spacing: Tokens.space.sm

        UI.Icon {
            size: Tokens.icon.md
            icon: "system/layout.svg"
            color: layoutRoot.theme.getColor("primary")
        }

        UI.Typography {
            theme: layoutRoot.theme
            text: "Bar & Gaps"
            variant: "titleSmall"
            font.bold: true
            colorRole: "onSurface"
        }
    }

    SettingStepperRow {
        theme: layoutRoot.theme
        icon: "system/app-window.svg"
        title: "Bar Height"
        suffix: "px"
        min: 32
        max: 52
        step: 2
        value: layoutRoot.settingsService?.barHeight ?? Tokens.bar.height
        onChanged: val => {
            if (!layoutRoot.settingsService)
                return
            layoutRoot.settingsService.barHeight = val
            layoutRoot.settingsService.saveSettings(false)
        }
    }

    SettingSegmentRow {
        theme: layoutRoot.theme
        icon: "system/layout.svg"
        title: "Bar Position"
        options: layoutRoot.barPosOptions
        currentValue: layoutRoot.settingsService?.barPosition ?? "top"
        onSelected: val => {
            if (!layoutRoot.settingsService)
                return
            layoutRoot.settingsService.barPosition = val
            layoutRoot.settingsService.saveSettings(false)
        }
    }

    SettingSegmentRow {
        theme: layoutRoot.theme
        icon: "system/clock.svg"
        title: "Clock Format"
        options: layoutRoot.clockFormatOptions
        currentValue: layoutRoot.settingsService?.clock24h ?? false
        onSelected: val => {
            if (!layoutRoot.settingsService)
                return
            layoutRoot.settingsService.clock24h = val
            layoutRoot.settingsService.saveSettings(false)
        }
    }

    UI.Slider {
        theme: layoutRoot.theme
        icon: UiIcons.getIcon("system/layout.svg")
        title: "Inner Gaps"
        suffix: "px"
        min: 0
        max: 20
        value: layoutRoot.settingsService?.gapsIn ?? 5
        onMoved: val => {
            if (!layoutRoot.settingsService)
                return
            layoutRoot.settingsService.gapsIn = val
            layoutRoot.settingsService.saveSettings(true)
        }
    }

    UI.Slider {
        theme: layoutRoot.theme
        icon: UiIcons.getIcon("system/layout.svg")
        title: "Outer Gaps"
        suffix: "px"
        min: 0
        max: 24
        value: layoutRoot.settingsService?.gapsOut ?? 8
        onMoved: val => {
            if (!layoutRoot.settingsService)
                return
            layoutRoot.settingsService.gapsOut = val
            layoutRoot.settingsService.saveSettings(true)
        }
    }

    RowLayout {
        Layout.topMargin: Tokens.space.xs
        spacing: Tokens.space.sm

        UI.Icon {
            size: Tokens.icon.md
            icon: "system/sparkles.svg"
            color: layoutRoot.theme.getColor("primary")
        }

        UI.Typography {
            theme: layoutRoot.theme
            text: "Effects & Gaming"
            variant: "titleSmall"
            font.bold: true
            colorRole: "onSurface"
        }
    }

    SettingSwitchRow {
        theme: layoutRoot.theme
        icon: "system/opacity.svg"
        title: "Window Blur"
        subtitle: "Disable to save battery or boost GPU performance"
        checked: layoutRoot.settingsService?.blurEnabled ?? true
        onToggled: val => {
            if (!layoutRoot.settingsService)
                return
            layoutRoot.settingsService.blurEnabled = val
            layoutRoot.settingsService.saveSettings(true)
        }
    }

    SettingSwitchRow {
        theme: layoutRoot.theme
        icon: "system/sparkles.svg"
        title: "Animations"
        subtitle: "Animate windows, shell controls and transitions"
        checked: layoutRoot.settingsService?.animationsEnabled ?? true
        onToggled: val => {
            if (!layoutRoot.settingsService)
                return
            layoutRoot.settingsService.animationsEnabled = val
            layoutRoot.settingsService.saveSettings(true)
        }
    }

    SettingSwitchRow {
        theme: layoutRoot.theme
        icon: "system/zap.svg"
        title: "Allow Tearing (Gaming)"
        subtitle: "Low-latency frames for fullscreen Steam / gamescope"
        checked: layoutRoot.settingsService?.allowTearing ?? true
        onToggled: val => {
            if (!layoutRoot.settingsService)
                return
            layoutRoot.settingsService.allowTearing = val
            layoutRoot.settingsService.saveSettings(true)
        }
    }

    SettingSegmentRow {
        theme: layoutRoot.theme
        icon: "system/gpu.svg"
        title: "Adaptive Sync (VRR)"
        options: layoutRoot.vrrOptions
        currentValue: layoutRoot.settingsService?.vrrMode ?? 2
        onSelected: val => {
            if (!layoutRoot.settingsService)
                return
            layoutRoot.settingsService.vrrMode = val
            layoutRoot.settingsService.saveSettings(true)
        }
    }
}
