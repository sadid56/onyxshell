import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../components/containers"
import "../../components/ui" as UI
import "./components"
import "../../design"

LayerWindow {
    id: settingsWindow

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || modalCard.opacity > 0.01

    property var theme: UiDefaults.theme
    property var settingsService
    property var recordingService: null
    property var displayService: null
    property var shellState: null
    property string distroIcon: ""
    signal wallpaperRequested
    signal resetRequested
    signal editRequested
    signal reloadRequested
    property var sysStats
    property var appService
    property int activeTab: 0
    readonly property bool compact: modalCard.width < Tokens.settings.compactAt

    readonly property var tabs: [
        {
            label: "Appearance",
            icon: "system/palette.svg"
        },
        {
            label: "Layout",
            icon: "system/layout.svg"
        },
        {
            label: "Input & Display",
            icon: "system/monitor.svg"
        },
        {
            label: "Notifications",
            icon: "notifications/bell.svg"
        },
        {
            label: "Gaming & Privacy",
            icon: "system/zap.svg"
        },
        {
            label: "Recording",
            icon: "actions/crop.svg"
        },
        {
            label: "About",
            icon: "system/info.svg"
        }
    ]

    onActiveTabChanged: contentFlick.contentY = 0

    onActiveChanged: {
        if (active)
            keyScope.forceActiveFocus()
    }

    Item {
        id: keyScope
        anchors.fill: parent
        focus: settingsWindow.active
        Keys.onEscapePressed: settingsWindow.active = false
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(settingsWindow.theme.getColor("shadow"), 0.33)
        opacity: settingsWindow.active ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.standard
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: settingsWindow.active = false
        }
    }

    Rectangle {
        id: modalCard
        Keys.onEscapePressed: settingsWindow.active = false
        anchors.centerIn: parent
        width: Math.max(1, Math.min(parent.width - 2 * Tokens.space.xxl, Tokens.settings.width))
        height: Math.max(1, Math.min(parent.height - 2 * Tokens.space.section, Tokens.settings.height))
        radius: Tokens.radius.dialog
        color: settingsWindow.theme.getColor("surface")
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.35)
        clip: true

        opacity: settingsWindow.active ? 1.0 : 0.0
        scale: settingsWindow.active ? 1.0 : 0.95
        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.standard
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.emphasized
            }
        }

        layer.enabled: settingsWindow.visible
        layer.effect: MultiEffect {
            shadowEnabled: settingsWindow.active
            shadowColor: Tokens.strongShadow
            shadowBlur: 1.0
            shadowVerticalOffset: Tokens.space.compact
        }

        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: Tokens.list.sectionRow

                UI.Typography {
                    anchors.centerIn: parent
                    theme: settingsWindow.theme
                    text: "Settings"
                    variant: "titleMedium"
                    font.bold: true
                    colorRole: "onSurface"
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: Tokens.space.md
                    anchors.verticalCenter: parent.verticalCenter
                    width: Tokens.targetSize
                    height: Tokens.targetSize
                    radius: height / 2
                    color: closeMouse.containsMouse ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.85) : "transparent"

                    UI.Icon {
                        anchors.centerIn: parent
                        size: Tokens.icon.md
                        icon: "actions/dismiss.svg"
                        color: settingsWindow.theme.getColor("onSurfaceVariant")
                    }

                    UI.ActionArea {
                        id: closeMouse
                        label: "Close settings"
                        anchors.fill: parent
                        onActivated: settingsWindow.active = false
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: Tokens.space.inset
                Layout.rightMargin: Tokens.space.inset
                Layout.bottomMargin: Tokens.space.inset
                spacing: Tokens.space.inset

                ColumnLayout {
                    Layout.preferredWidth: settingsWindow.compact ? Tokens.settings.compactRail : Tokens.settings.rail
                    Layout.fillHeight: true
                    spacing: Tokens.space.tight

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Tokens.list.settingRow
                        Layout.bottomMargin: Tokens.space.compact
                        radius: Tokens.radius.panel
                        color: cfgBtnMouse.containsMouse ? settingsWindow.theme.getColor("primary") : settingsWindow.theme.getColor("primaryContainer")

                        Behavior on color {
                            ColorAnimation {
                                duration: Tokens.motion.fast
                            }
                        }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: Tokens.space.sm

                            UI.Icon {
                                size: Tokens.icon.md
                                icon: "system/terminal.svg"
                                color: cfgBtnMouse.containsMouse ? settingsWindow.theme.getColor("onPrimary") : settingsWindow.theme.getColor("onPrimaryContainer")
                            }

                            UI.Typography {
                                theme: settingsWindow.theme
                                visible: !settingsWindow.compact
                                text: "Config file"
                                variant: "labelLarge"
                                font.bold: true
                                color: cfgBtnMouse.containsMouse ? settingsWindow.theme.getColor("onPrimary") : settingsWindow.theme.getColor("onPrimaryContainer")
                            }
                        }

                        UI.ActionArea {
                            id: cfgBtnMouse
                            label: "Open config file"
                            anchors.fill: parent
                            onActivated: {
                                settingsWindow.active = false
                                settingsWindow.editRequested()
                            }
                        }
                    }

                    Repeater {
                        model: settingsWindow.tabs

                        delegate: Rectangle {
                            id: navItem
                            Layout.fillWidth: true
                            Layout.preferredHeight: Tokens.control.input
                            radius: height / 2
                            readonly property bool selected: settingsWindow.activeTab === index
                            color: {
                                if (selected)
                                    return Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.95)
                                if (navMouse.containsMouse)
                                    return Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45)
                                return "transparent"
                            }

                            Behavior on color {
                                ColorAnimation {
                                    duration: Tokens.motion.fast
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Tokens.space.inset
                                anchors.rightMargin: Tokens.space.inset
                                spacing: Tokens.space.md

                                UI.Icon {
                                    size: Tokens.icon.action
                                    icon: modelData.icon
                                    color: navItem.selected ? settingsWindow.theme.getColor("primary") : settingsWindow.theme.getColor("onSurfaceVariant")
                                }

                                UI.Typography {
                                    Layout.fillWidth: true
                                    theme: settingsWindow.theme
                                    visible: !settingsWindow.compact
                                    text: modelData.label
                                    variant: "labelLarge"
                                    font.bold: navItem.selected
                                    color: navItem.selected ? settingsWindow.theme.getColor("onSurface") : settingsWindow.theme.getColor("onSurfaceVariant")
                                    elide: Text.ElideRight
                                }
                            }

                            UI.ActionArea {
                                id: navMouse
                                label: modelData.label
                                Accessible.role: Accessible.PageTab
                                Accessible.selected: navItem.selected
                                anchors.fill: parent
                                onActivated: settingsWindow.activeTab = index
                            }
                        }
                    }

                    Item {
                        Layout.fillHeight: true
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Tokens.control.standard
                        radius: height / 2
                        color: reloadMouse.containsMouse ? Qt.alpha(settingsWindow.theme.getColor("primary"), 0.2) : Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45)

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: Tokens.space.tight
                            UI.Icon {
                                size: Tokens.icon.sm
                                icon: "system/arrow-clockwise-filled.svg"
                                color: settingsWindow.theme.getColor("primary")
                            }
                            UI.Typography {
                                theme: settingsWindow.theme
                                visible: !settingsWindow.compact
                                text: "Reload Desktop"
                                variant: "labelSmall"
                                font.bold: true
                                colorRole: "onSurface"
                            }
                        }

                        UI.ActionArea {
                            id: reloadMouse
                            label: "Reload desktop"
                            anchors.fill: parent
                            onActivated: settingsWindow.reloadRequested()
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Tokens.control.standard
                        radius: height / 2
                        color: resetMouse.containsMouse ? Qt.alpha(settingsWindow.theme.getColor("error"), 0.18) : "transparent"

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: Tokens.space.tight
                            UI.Icon {
                                size: Tokens.icon.sm
                                icon: "system/trash.svg"
                                color: settingsWindow.theme.getColor("error")
                            }
                            UI.Typography {
                                theme: settingsWindow.theme
                                visible: !settingsWindow.compact
                                text: "Reset Defaults"
                                variant: "labelSmall"
                                color: settingsWindow.theme.getColor("error")
                            }
                        }

                        UI.ActionArea {
                            id: resetMouse
                            label: "Reset defaults"
                            anchors.fill: parent
                            onActivated: {
                                settingsWindow.active = false
                                settingsWindow.resetRequested()
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Tokens.radius.lg
                    color: Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.28)
                    clip: true

                    Flickable {
                        id: contentFlick
                        anchors.fill: parent
                        anchors.margins: settingsWindow.compact ? Tokens.space.md : Tokens.space.xl
                        contentHeight: contentColumn.implicitHeight + Tokens.space.xl
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Connections {
                            target: contentFlick.Window.window

                            function onActiveFocusItemChanged() {
                                const item = contentFlick.Window.window?.activeFocusItem
                                for (let node = item; node; node = node.parent) {
                                    if (node !== contentColumn)
                                        continue
                                    const y = item.mapToItem(contentColumn, 0, 0).y
                                    const bottom = y + item.height + Tokens.space.sm
                                    if (y < contentFlick.contentY)
                                        contentFlick.contentY = Math.max(0, y - Tokens.space.sm)
                                    else if (bottom > contentFlick.contentY + contentFlick.height)
                                        contentFlick.contentY = bottom - contentFlick.height
                                    break
                                }
                            }
                        }

                        ColumnLayout {
                            id: contentColumn
                            width: contentFlick.width
                            spacing: Tokens.space.xl

                            AppearanceSection {
                                visible: settingsWindow.activeTab === 0
                                theme: settingsWindow.theme
                                settingsService: settingsWindow.settingsService
                                onWallpaperRequested: settingsWindow.wallpaperRequested()
                            }

                            LayoutSection {
                                visible: settingsWindow.activeTab === 1
                                theme: settingsWindow.theme
                                settingsService: settingsWindow.settingsService
                            }

                            InputDisplaySection {
                                displayService: settingsWindow.displayService
                                visible: settingsWindow.activeTab === 2
                                theme: settingsWindow.theme
                                settingsService: settingsWindow.settingsService
                            }

                            NotificationsSection {
                                visible: settingsWindow.activeTab === 3
                                theme: settingsWindow.theme
                                settingsService: settingsWindow.settingsService
                                appService: settingsWindow.appService
                            }

                            GamingPrivacySection {
                                shellState: settingsWindow.shellState
                                visible: settingsWindow.activeTab === 4
                                theme: settingsWindow.theme
                                settingsService: settingsWindow.settingsService
                            }

                            RecordingSection {
                                recordingService: settingsWindow.recordingService
                                visible: settingsWindow.activeTab === 5
                                theme: settingsWindow.theme
                                settingsService: settingsWindow.settingsService
                            }

                            AboutSection {
                                distroIcon: settingsWindow.distroIcon
                                visible: settingsWindow.activeTab === 6
                                theme: settingsWindow.theme
                                sysStats: settingsWindow.sysStats
                            }
                        }
                    }
                }
            }
        }
    }
}
