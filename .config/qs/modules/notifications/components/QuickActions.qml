import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Bluetooth
import "../../../components/ui" as UI
import "../../../design"

GridLayout {
    id: quickActionsRoot
    Layout.fillWidth: true
    columns: 2
    rowSpacing: Tokens.space.sm
    columnSpacing: Tokens.space.sm

    property var theme: UiDefaults.theme
    property bool isMuted: false
    property bool isMicMuted: false
    property bool soundExpanded: false
    property bool bluetoothExpanded: false
    property bool micExpanded: false
    property bool nightLightEnabled: false
    property bool nightLightExpanded: false
    property bool caffeineActive: false
    property string caffeineDuration: "00:00"
    property bool gamingActive: false
    property bool recordingActive: false
    property bool recordExpanded: false
    property string recordingDuration: ""
    readonly property color brandBackground: Qt.alpha(theme.getColor("surfaceVariant"), 0.50)

    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: btAdapter ? btAdapter.enabled : false
    readonly property string btSubtitle: {
        if (!btAdapter)
            return "Unavailable"
        if (!btEnabled)
            return "Off"
        if (btAdapter.devices) {
            var vals = btAdapter.devices.values
            for (var i = 0; i < vals.length; i++) {
                if (vals[i] && vals[i].connected)
                    return vals[i].name || "Connected"
            }
        }
        return "On"
    }

    signal toggleMute
    signal toggleSoundExpanded
    signal toggleBluetoothExpanded
    signal toggleMicExpanded
    signal toggleMicMute
    signal toggleNightLightExpanded
    signal toggleNightLight
    signal toggleCaffeine
    signal toggleGaming
    signal toggleRecordExpanded

    Rectangle {
        id: soundCard
        Layout.fillWidth: true
        Layout.preferredHeight: Tokens.notification.row
        radius: Tokens.radius.card
        color: quickActionsRoot.brandBackground
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

        RowLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space.sm
            spacing: Tokens.space.compact

            Rectangle {
                Layout.preferredWidth: Tokens.notification.action
                Layout.preferredHeight: Tokens.notification.action
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: !quickActionsRoot.isMuted ? quickActionsRoot.theme.getColor("primary") : Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4)

                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.motion.fast
                    }
                }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.action
                    icon: UiIcons.getSpeakerIcon(quickActionsRoot.isMuted)
                    color: !quickActionsRoot.isMuted ? quickActionsRoot.theme.getColor("onPrimary") : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Tokens.space.hairline

                UI.Typography {
                    Layout.fillWidth: true
                    theme: quickActionsRoot.theme
                    text: "Sound"
                    variant: "labelMedium"
                    font.bold: true
                    colorRole: "onSurface"
                    elide: Text.ElideRight
                }

                UI.Typography {
                    Layout.fillWidth: true
                    theme: quickActionsRoot.theme
                    text: quickActionsRoot.isMuted ? "Muted" : "Active"
                    variant: "bodySmall"
                    font.pixelSize: Tokens.typeScale.bodySmall
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: Tokens.notification.compactAction
                Layout.preferredHeight: Tokens.notification.compactAction
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: "transparent"

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.sm
                    icon: "actions/chevron-down.svg"
                    color: quickActionsRoot.theme.getColor("onSurfaceVariant")
                    rotation: quickActionsRoot.soundExpanded ? 180 : 0
                    Behavior on rotation {
                        NumberAnimation {
                            duration: Tokens.motion.normal
                            easing.type: Tokens.motion.enter
                        }
                    }
                }

                UI.ActionArea {
                    id: soundExpandMouse
                    label: "Audio outputs"
                    anchors.fill: parent
                    onActivated: quickActionsRoot.toggleSoundExpanded()
                }
            }
        }

        UI.ActionArea {
            id: muteMouse
            label: "Mute audio"
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.rightMargin: Tokens.notification.action
            onActivated: quickActionsRoot.toggleMute()
        }
    }

    Rectangle {
        id: bluetoothCard
        Layout.fillWidth: true
        Layout.preferredHeight: Tokens.notification.row
        radius: Tokens.radius.card
        color: quickActionsRoot.brandBackground
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

        RowLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space.sm
            spacing: Tokens.space.compact

            Rectangle {
                Layout.preferredWidth: Tokens.notification.action
                Layout.preferredHeight: Tokens.notification.action
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: quickActionsRoot.btEnabled ? quickActionsRoot.theme.getColor("primary") : Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4)

                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.motion.fast
                    }
                }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.action
                    icon: quickActionsRoot.btEnabled ? "bluetooth/bluetooth.svg" : "bluetooth/bluetooth-disabled.svg"
                    color: quickActionsRoot.btEnabled ? quickActionsRoot.theme.getColor("onPrimary") : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Tokens.space.hairline

                UI.Typography {
                    Layout.fillWidth: true
                    theme: quickActionsRoot.theme
                    text: "Bluetooth"
                    variant: "labelMedium"
                    font.bold: true
                    colorRole: "onSurface"
                    elide: Text.ElideRight
                }

                UI.Typography {
                    Layout.fillWidth: true
                    theme: quickActionsRoot.theme
                    text: quickActionsRoot.btSubtitle
                    variant: "bodySmall"
                    font.pixelSize: Tokens.typeScale.bodySmall
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: Tokens.notification.compactAction
                Layout.preferredHeight: Tokens.notification.compactAction
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: "transparent"

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.sm
                    icon: "actions/chevron-down.svg"
                    color: quickActionsRoot.theme.getColor("onSurfaceVariant")
                    rotation: quickActionsRoot.bluetoothExpanded ? 180 : 0
                    Behavior on rotation {
                        NumberAnimation {
                            duration: Tokens.motion.normal
                            easing.type: Tokens.motion.enter
                        }
                    }
                }

                UI.ActionArea {
                    id: btExpandMouse
                    label: "Bluetooth devices"
                    anchors.fill: parent
                    onActivated: quickActionsRoot.toggleBluetoothExpanded()
                }
            }
        }

        UI.ActionArea {
            id: btMouse
            label: "Toggle Bluetooth"
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.rightMargin: Tokens.notification.action
            onActivated: {
                if (quickActionsRoot.btAdapter && quickActionsRoot.btAdapter.enabled) {
                    quickActionsRoot.btAdapter.enabled = false
                } else {
                    Quickshell.execDetached(["sh", "-c", "rfkill unblock bluetooth && bluetoothctl power on"])
                }
            }
        }
    }

    Rectangle {
        id: nightLightCard
        Layout.fillWidth: true
        Layout.preferredHeight: Tokens.notification.row
        radius: Tokens.radius.card
        color: quickActionsRoot.brandBackground
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

        RowLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space.sm
            spacing: Tokens.space.sm

            Rectangle {
                Layout.preferredWidth: Tokens.notification.action
                Layout.preferredHeight: Tokens.notification.action
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: quickActionsRoot.nightLightEnabled ? quickActionsRoot.theme.getColor("tertiary") : Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4)

                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.motion.fast
                    }
                }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.action
                    icon: UiIcons.getIcon("system/moon.svg")
                    color: quickActionsRoot.nightLightEnabled ? Tokens.fallback.black : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Tokens.space.hairline

                UI.Typography {
                    Layout.fillWidth: true
                    theme: quickActionsRoot.theme
                    text: "Night Light"
                    variant: "labelMedium"
                    font.bold: true
                    colorRole: "onSurface"
                    elide: Text.ElideRight
                }

                UI.Typography {
                    Layout.fillWidth: true
                    theme: quickActionsRoot.theme
                    text: quickActionsRoot.nightLightEnabled ? "Active" : "Off"
                    variant: "bodySmall"
                    font.pixelSize: Tokens.typeScale.bodySmall
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: nightLightArrowBtn
                Layout.preferredWidth: Tokens.notification.compactAction
                Layout.preferredHeight: Tokens.notification.compactAction
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: "transparent"

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.sm
                    icon: "actions/chevron-right.svg"
                    rotation: quickActionsRoot.nightLightExpanded ? 90 : 0
                    Behavior on rotation {
                        NumberAnimation {
                            duration: Tokens.motion.normal
                            easing.type: Tokens.motion.enter
                        }
                    }
                    color: quickActionsRoot.nightLightExpanded ? quickActionsRoot.theme.getColor("tertiary") : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }

                UI.ActionArea {
                    id: nightLightArrowMouse
                    label: "Night light settings"
                    anchors.fill: parent
                    onActivated: {
                        quickActionsRoot.toggleNightLightExpanded()
                    }
                }
            }
        }

        UI.ActionArea {
            id: nightLightMouse
            label: "Toggle night light"
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.rightMargin: Tokens.notification.actionInset
            onActivated: quickActionsRoot.toggleNightLight()
        }
    }

    Rectangle {
        id: micCard
        Layout.fillWidth: true
        Layout.preferredHeight: Tokens.notification.row
        radius: Tokens.radius.card
        color: quickActionsRoot.brandBackground
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

        RowLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space.sm
            spacing: Tokens.space.sm

            Rectangle {
                Layout.preferredWidth: Tokens.notification.action
                Layout.preferredHeight: Tokens.notification.action
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: !quickActionsRoot.isMicMuted ? quickActionsRoot.theme.getColor("primary") : Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4)

                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.motion.fast
                    }
                }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.action
                    icon: UiIcons.getMicIcon(quickActionsRoot.isMicMuted)
                    color: !quickActionsRoot.isMicMuted ? quickActionsRoot.theme.getColor("onPrimary") : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Tokens.space.hairline

                UI.Typography {
                    Layout.fillWidth: true
                    theme: quickActionsRoot.theme
                    text: "Microphone"
                    variant: "labelMedium"
                    font.bold: true
                    colorRole: "onSurface"
                    elide: Text.ElideRight
                }

                UI.Typography {
                    Layout.fillWidth: true
                    theme: quickActionsRoot.theme
                    text: quickActionsRoot.isMicMuted ? "Muted" : "Active"
                    variant: "bodySmall"
                    font.pixelSize: Tokens.typeScale.bodySmall
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: micArrowBtn
                Layout.preferredWidth: Tokens.notification.compactAction
                Layout.preferredHeight: Tokens.notification.compactAction
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: "transparent"

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.sm
                    icon: "actions/chevron-right.svg"
                    rotation: quickActionsRoot.micExpanded ? 90 : 0
                    Behavior on rotation {
                        NumberAnimation {
                            duration: Tokens.motion.normal
                            easing.type: Tokens.motion.enter
                        }
                    }
                    color: quickActionsRoot.micExpanded ? quickActionsRoot.theme.getColor("primary") : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }

                UI.ActionArea {
                    id: micArrowMouse
                    label: "Microphone level"
                    anchors.fill: parent
                    onActivated: {
                        quickActionsRoot.toggleMicExpanded()
                    }
                }
            }
        }

        UI.ActionArea {
            id: micMouse
            label: "Mute microphone"
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.rightMargin: Tokens.notification.actionInset
            onActivated: quickActionsRoot.toggleMicMute()
        }
    }

    RowLayout {
        Layout.columnSpan: 2
        Layout.fillWidth: true
        spacing: Tokens.space.xs

        Repeater {
            model: [
                {
                    id: "caffeine",
                    label: quickActionsRoot.caffeineActive ? quickActionsRoot.caffeineDuration : "Caffeine",
                    icon: "system/coffee.svg",
                    active: quickActionsRoot.caffeineActive,
                    role: "primary"
                },
                {
                    id: "gaming",
                    label: "Gaming",
                    icon: "system/zap.svg",
                    active: quickActionsRoot.gamingActive,
                    role: "primary"
                },
                {
                    id: "record",
                    label: quickActionsRoot.recordingActive ? quickActionsRoot.recordingDuration : "Record",
                    icon: "actions/crop.svg",
                    active: quickActionsRoot.recordingActive || quickActionsRoot.recordExpanded,
                    role: quickActionsRoot.recordingActive ? "error" : "primary"
                }
            ]

            delegate: Rectangle {
                id: modeChip
                Layout.fillWidth: true
                Layout.preferredHeight: Tokens.targetSize
                radius: height / 2
                readonly property color activeBg: modelData.role === "error" ? quickActionsRoot.theme.getColor("error") : quickActionsRoot.theme.getColor("primary")
                readonly property color activeFg: modelData.role === "error" ? quickActionsRoot.theme.getColor("onError") : quickActionsRoot.theme.getColor("onPrimary")

                color: modelData.active ? modeChip.activeBg : quickActionsRoot.brandBackground
                border.width: modelData.active ? 0 : Tokens.space.hairline
                border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

                RowLayout {
                    anchors.centerIn: parent
                    spacing: Tokens.space.xs

                    UI.Icon {
                        size: Tokens.icon.sm
                        icon: modelData.icon
                        color: modelData.active ? modeChip.activeFg : quickActionsRoot.theme.getColor("onSurfaceVariant")
                    }

                    UI.Typography {
                        theme: quickActionsRoot.theme
                        text: modelData.label
                        variant: "labelSmall"
                        font.bold: modelData.active
                        color: modelData.active ? modeChip.activeFg : quickActionsRoot.theme.getColor("onSurface")
                    }
                }

                UI.ActionArea {
                    id: chipArea
                    anchors.fill: parent
                    label: modelData.label
                    onActivated: {
                        if (modelData.id === "caffeine")
                            quickActionsRoot.toggleCaffeine()
                        else if (modelData.id === "gaming")
                            quickActionsRoot.toggleGaming()
                        else if (modelData.id === "record")
                            quickActionsRoot.toggleRecordExpanded()
                    }
                }
            }
        }
    }
}
