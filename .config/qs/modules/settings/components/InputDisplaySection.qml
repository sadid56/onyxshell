import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: inputDisplayRoot
    Layout.fillWidth: true
    spacing: Tokens.space.inset

    property var theme: UiDefaults.theme
    property var displayService: null
    property var settingsService

    readonly property var cursorSizeOptions: [
        {
            label: "16px",
            value: 16
        },
        {
            label: "24px",
            value: 24
        },
        {
            label: "32px",
            value: 32
        }
    ]

    readonly property var scaleOptions: [
        {
            label: "1.0x",
            value: 1.0
        },
        {
            label: "1.25x",
            value: 1.25
        },
        {
            label: "1.5x",
            value: 1.5
        },
        {
            label: "2.0x",
            value: 2.0
        }
    ]

    SettingSegmentRow {
        theme: inputDisplayRoot.theme
        icon: "system/monitor.svg"
        title: "Display Scale"
        options: inputDisplayRoot.scaleOptions
        currentValue: inputDisplayRoot.settingsService?.monitorScale ?? 1.0
        onSelected: val => {
            if (!inputDisplayRoot.settingsService)
                return
            inputDisplayRoot.settingsService.monitorScale = val
            inputDisplayRoot.settingsService.saveSettings(true)
        }
    }

    SettingSegmentRow {
        theme: inputDisplayRoot.theme
        icon: "system/mouse.svg"
        title: "Cursor Size"
        options: inputDisplayRoot.cursorSizeOptions
        currentValue: inputDisplayRoot.settingsService?.cursorSize ?? 24
        onSelected: val => {
            if (!inputDisplayRoot.settingsService)
                return
            inputDisplayRoot.settingsService.cursorSize = val
            inputDisplayRoot.settingsService.saveSettings(true)
        }
    }

    DisplayModesSection {
        displayService: inputDisplayRoot.displayService
        theme: inputDisplayRoot.theme
    }

    SettingSwitchRow {
        theme: inputDisplayRoot.theme
        icon: "system/mouse.svg"
        title: "Natural Scroll (Touchpad)"
        checked: inputDisplayRoot.settingsService?.naturalScroll ?? true
        onToggled: val => {
            if (!inputDisplayRoot.settingsService)
                return
            inputDisplayRoot.settingsService.naturalScroll = val
            inputDisplayRoot.settingsService.saveSettings(true)
        }
    }

    UI.Slider {
        theme: inputDisplayRoot.theme
        icon: UiIcons.getIcon("system/mouse.svg")
        title: "Touchpad Speed"
        suffix: "%"
        min: -100
        max: 100
        value: Math.round((inputDisplayRoot.settingsService?.touchpadSensitivity ?? 0.8) * 100)
        onMoved: val => {
            if (!inputDisplayRoot.settingsService)
                return
            inputDisplayRoot.settingsService.touchpadSensitivity = val / 100.0
            inputDisplayRoot.settingsService.saveSettings(true)
        }
    }

    SettingStepperRow {
        theme: inputDisplayRoot.theme
        icon: "system/keyboard.svg"
        title: "Key Repeat Rate"
        suffix: "/s"
        min: 20
        max: 80
        step: 5
        value: inputDisplayRoot.settingsService?.repeatRate ?? 50
        onChanged: val => {
            if (!inputDisplayRoot.settingsService)
                return
            inputDisplayRoot.settingsService.repeatRate = val
            inputDisplayRoot.settingsService.saveSettings(true)
        }
    }

    SettingStepperRow {
        theme: inputDisplayRoot.theme
        icon: "system/clock.svg"
        title: "Key Repeat Delay"
        suffix: "ms"
        min: 150
        max: 600
        step: 25
        value: inputDisplayRoot.settingsService?.repeatDelay ?? 250
        onChanged: val => {
            if (!inputDisplayRoot.settingsService)
                return
            inputDisplayRoot.settingsService.repeatDelay = val
            inputDisplayRoot.settingsService.saveSettings(true)
        }
    }

    SettingStepperRow {
        theme: inputDisplayRoot.theme
        icon: "system/brightness.svg"
        title: "Dim Screen After"
        suffix: "m"
        min: 1
        max: Math.min(30, (inputDisplayRoot.settingsService?.idleLockMins ?? 5) - 1)
        value: inputDisplayRoot.settingsService?.idleDimMins ?? 3
        onChanged: val => {
            if (!inputDisplayRoot.settingsService)
                return
            inputDisplayRoot.settingsService.idleDimMins = val
            inputDisplayRoot.settingsService.saveSettings(false, true)
        }
    }

    SettingStepperRow {
        theme: inputDisplayRoot.theme
        icon: "system/lock-closed.svg"
        title: "Lock Screen After"
        suffix: "m"
        min: 2
        max: 60
        value: inputDisplayRoot.settingsService?.idleLockMins ?? 5
        onChanged: val => {
            if (!inputDisplayRoot.settingsService)
                return
            inputDisplayRoot.settingsService.idleLockMins = val
            inputDisplayRoot.settingsService.saveSettings(false, true)
        }
    }

    SettingStepperRow {
        theme: inputDisplayRoot.theme
        icon: "system/power.svg"
        title: "Suspend on Battery After"
        suffix: "m"
        min: Math.max(5, (inputDisplayRoot.settingsService?.idleLockMins ?? 5) + 2)
        max: 120
        step: 5
        value: inputDisplayRoot.settingsService?.idleSuspendMins ?? 30
        onChanged: val => {
            if (!inputDisplayRoot.settingsService)
                return
            inputDisplayRoot.settingsService.idleSuspendMins = val
            inputDisplayRoot.settingsService.saveSettings(false, true)
        }
    }
}
