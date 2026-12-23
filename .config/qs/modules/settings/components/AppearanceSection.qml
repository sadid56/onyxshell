import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: appearanceRoot
    Layout.fillWidth: true
    spacing: Tokens.space.lg

    property var theme: UiDefaults.theme
    property var settingsService
    signal wallpaperRequested

    readonly property var uiFontOptions: [
        {
            label: "Noto Sans",
            value: "Noto Sans"
        },
        {
            label: "Inter",
            value: "Inter"
        },
        {
            label: "Cantarell",
            value: "Cantarell"
        }
    ]

    readonly property var monoFontOptions: [
        {
            label: "JetBrainsMono",
            value: "JetBrainsMono Nerd Font"
        },
        {
            label: "Noto Mono",
            value: "Noto Sans Mono"
        },
        {
            label: "FiraCode",
            value: "FiraCode Nerd Font"
        }
    ]

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Tokens.space.compact

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.sm

            UI.Icon {
                size: Tokens.icon.md
                icon: "system/palette.svg"
                color: appearanceRoot.theme.getColor("primary")
            }

            UI.Typography {
                Layout.fillWidth: true
                theme: appearanceRoot.theme
                text: "Material You Accent"
                variant: "titleSmall"
                font.bold: true
                colorRole: "onSurface"
            }

            Rectangle {
                implicitWidth: wpBtnRow.implicitWidth + Tokens.space.roomy
                height: Tokens.control.button
                radius: height / 2
                color: wpMouse.containsMouse ? appearanceRoot.theme.getColor("primary") : Qt.alpha(appearanceRoot.theme.getColor("primary"), 0.16)

                RowLayout {
                    id: wpBtnRow
                    anchors.centerIn: parent
                    spacing: Tokens.space.tight

                    UI.Icon {
                        size: Tokens.icon.sm
                        icon: "actions/image.svg"
                        color: wpMouse.containsMouse ? appearanceRoot.theme.getColor("onPrimary") : appearanceRoot.theme.getColor("primary")
                    }

                    UI.Typography {
                        theme: appearanceRoot.theme
                        text: "Wallpapers"
                        variant: "labelSmall"
                        font.bold: true
                        color: wpMouse.containsMouse ? appearanceRoot.theme.getColor("onPrimary") : appearanceRoot.theme.getColor("primary")
                    }
                }

                UI.ActionArea {
                    id: wpMouse
                    label: "Choose wallpaper"
                    anchors.fill: parent
                    onActivated: appearanceRoot.wallpaperRequested()
                }
            }
        }

        Flow {
            Layout.fillWidth: true
            spacing: Tokens.space.sm

            Rectangle {
                width: Tokens.control.swatchWidth
                height: Tokens.control.button
                radius: height / 2
                readonly property bool isAuto: !appearanceRoot.settingsService || appearanceRoot.settingsService.accentColor === "auto"
                color: isAuto ? appearanceRoot.theme.getColor("primary") : Qt.alpha(appearanceRoot.theme.getColor("surfaceVariant"), 0.65)

                UI.Typography {
                    anchors.centerIn: parent
                    theme: appearanceRoot.theme
                    text: "Auto"
                    variant: "labelSmall"
                    font.bold: true
                    color: parent.isAuto ? appearanceRoot.theme.getColor("onPrimary") : appearanceRoot.theme.getColor("onSurface")
                }

                UI.ActionArea {
                    anchors.fill: parent
                    label: "Automatic accent"
                    onActivated: appearanceRoot.settingsService?.applyAccentColor("auto")
                }
            }

            Repeater {
                model: appearanceRoot.settingsService ? Object.keys(appearanceRoot.settingsService.catppuccinPalette) : []

                delegate: Rectangle {
                    readonly property string hex: appearanceRoot.settingsService.catppuccinPalette[modelData]
                    readonly property bool isCurrent: appearanceRoot.settingsService.accentColor === modelData || appearanceRoot.settingsService.accentColor === hex
                    width: Tokens.control.button
                    height: Tokens.control.button
                    radius: height / 2
                    color: hex
                    border.width: isCurrent ? 3 : 0
                    border.color: appearanceRoot.theme.getColor("onSurface")

                    UI.ActionArea {
                        anchors.fill: parent
                        label: "Accent " + modelData
                        onActivated: appearanceRoot.settingsService.applyAccentColor(modelData)
                    }
                }
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Tokens.space.md

        RowLayout {
            spacing: Tokens.space.sm

            UI.Icon {
                size: Tokens.icon.md
                icon: "system/font.svg"
                color: appearanceRoot.theme.getColor("primary")
            }

            UI.Typography {
                theme: appearanceRoot.theme
                text: "Typography & Shape"
                variant: "titleSmall"
                font.bold: true
                colorRole: "onSurface"
            }
        }

        SettingSegmentRow {
            theme: appearanceRoot.theme
            icon: "system/font.svg"
            title: "Interface Font"
            options: appearanceRoot.uiFontOptions
            currentValue: appearanceRoot.settingsService?.fontFamily ?? "Noto Sans"
            onSelected: val => {
                if (!appearanceRoot.settingsService)
                    return
                appearanceRoot.settingsService.fontFamily = val
                appearanceRoot.settingsService.saveSettings(false)
            }
        }

        SettingSegmentRow {
            theme: appearanceRoot.theme
            icon: "system/terminal.svg"
            title: "Monospace Font"
            options: appearanceRoot.monoFontOptions
            currentValue: appearanceRoot.settingsService?.fontMono ?? "JetBrainsMono Nerd Font"
            onSelected: val => {
                if (!appearanceRoot.settingsService)
                    return
                appearanceRoot.settingsService.fontMono = val
                appearanceRoot.settingsService.saveSettings(false)
            }
        }

        SettingStepperRow {
            theme: appearanceRoot.theme
            icon: "system/text-size.svg"
            title: "Font Size"
            suffix: "px"
            min: 10
            max: 16
            value: appearanceRoot.settingsService?.fontSize ?? Tokens.defaultFontSize
            onChanged: val => {
                if (!appearanceRoot.settingsService)
                    return
                appearanceRoot.settingsService.fontSize = val
                appearanceRoot.settingsService.saveSettings(false)
            }
        }

        UI.Slider {
            theme: appearanceRoot.theme
            icon: UiIcons.getIcon("system/corner-radius.svg")
            title: "Corner Radius"
            suffix: "px"
            min: 0
            max: 28
            value: appearanceRoot.settingsService?.cornerRadius ?? Tokens.defaultRadius
            onMoved: val => {
                if (!appearanceRoot.settingsService)
                    return
                appearanceRoot.settingsService.cornerRadius = val
                appearanceRoot.settingsService.saveSettings(true)
            }
        }
    }
}
