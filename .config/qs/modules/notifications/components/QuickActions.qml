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
    rowSpacing: Design.space.sm
    columnSpacing: Design.space.sm

    property var theme: rootTheme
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

    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: btAdapter ? btAdapter.enabled : false
    readonly property string btSubtitle: {
        if (!btAdapter) return "Unavailable";
        if (!btEnabled) return "Off";
        if (btAdapter.devices) {
            var vals = btAdapter.devices.values;
            for (var i = 0; i < vals.length; i++) {
                if (vals[i] && vals[i].connected) return vals[i].name || "Connected";
            }
        }
        return "On";
    }

    signal toggleMute()
    signal toggleSoundExpanded()
    signal toggleBluetoothExpanded()
    signal toggleMicExpanded()
    signal toggleMicMute()
    signal toggleNightLightExpanded()
    signal toggleNightLight()
    signal toggleCaffeine()
    signal toggleGaming()
    signal toggleRecordExpanded()

    Rectangle {
        id: soundCard
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: Design.radius.card
        color: !quickActionsRoot.isMuted
            ? (muteMouse.containsMouse
                ? Qt.alpha(quickActionsRoot.theme.getColor("primaryContainer"), 0.56)
                : Qt.alpha(quickActionsRoot.theme.getColor("primaryContainer"), 0.38))
            : (muteMouse.containsMouse
                ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.85)
                : Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.50))
        border.width: 1
        border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

        Behavior on color { ColorAnimation { duration: Design.motion.instant } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Design.space.sm
            spacing: Design.space.compact

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: !quickActionsRoot.isMuted
                    ? quickActionsRoot.theme.getColor("primary")
                    : Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4)

                Behavior on color { ColorAnimation { duration: Design.motion.fast } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.action
                    icon: shellConfig.getSpeakerIcon(quickActionsRoot.isMuted)
                    color: !quickActionsRoot.isMuted
                        ? quickActionsRoot.theme.getColor("onPrimary")
                        : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Design.space.hairline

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
                    font.pixelSize: Design.typeScale.bodySmall
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: soundExpandMouse.containsMouse
                    ? Qt.alpha(quickActionsRoot.theme.getColor("primary"), 0.2)
                    : "transparent"

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.sm
                    icon: "actions/chevron-down.svg"
                    color: quickActionsRoot.theme.getColor("onSurfaceVariant")
                    rotation: quickActionsRoot.soundExpanded ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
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
            anchors.rightMargin: 36
            onActivated: quickActionsRoot.toggleMute()
        }
    }

    Rectangle {
        id: bluetoothCard
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: Design.radius.card
        color: quickActionsRoot.btEnabled
            ? (btMouse.containsMouse
                ? Qt.alpha(quickActionsRoot.theme.getColor("primaryContainer"), 0.56)
                : Qt.alpha(quickActionsRoot.theme.getColor("primaryContainer"), 0.38))
            : (btMouse.containsMouse
                ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.85)
                : Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.50))
        border.width: 1
        border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

        Behavior on color { ColorAnimation { duration: Design.motion.instant } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Design.space.sm
            spacing: Design.space.compact

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: quickActionsRoot.btEnabled
                    ? quickActionsRoot.theme.getColor("primary")
                    : Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4)

                Behavior on color { ColorAnimation { duration: Design.motion.fast } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.action
                    icon: quickActionsRoot.btEnabled ? "bluetooth/bluetooth.svg" : "bluetooth/bluetooth-disabled.svg"
                    color: quickActionsRoot.btEnabled
                        ? quickActionsRoot.theme.getColor("onPrimary")
                        : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Design.space.hairline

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
                    font.pixelSize: Design.typeScale.bodySmall
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: btExpandMouse.containsMouse
                    ? Qt.alpha(quickActionsRoot.theme.getColor("primary"), 0.2)
                    : "transparent"

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.sm
                    icon: "actions/chevron-down.svg"
                    color: quickActionsRoot.theme.getColor("onSurfaceVariant")
                    rotation: quickActionsRoot.bluetoothExpanded ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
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
            anchors.rightMargin: 36
            onActivated: {
                if (quickActionsRoot.btAdapter && quickActionsRoot.btAdapter.enabled) {
                    quickActionsRoot.btAdapter.enabled = false;
                } else {
                    Quickshell.execDetached(["sh", "-c", "rfkill unblock bluetooth && bluetoothctl power on"]);
                }
            }
        }
    }

    Rectangle {
        id: nightLightCard
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: Design.radius.card
        color: quickActionsRoot.nightLightEnabled
            ? (nightLightMouse.containsMouse
                ? Qt.alpha(quickActionsRoot.theme.getColor("primaryContainer"), 0.56)
                : Qt.alpha(quickActionsRoot.theme.getColor("primaryContainer"), 0.38))
            : (nightLightMouse.containsMouse
                ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.85)
                : Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.50))
        border.width: 1
        border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

        Behavior on color { ColorAnimation { duration: Design.motion.instant } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Design.space.sm
            spacing: Design.space.sm

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: quickActionsRoot.nightLightEnabled
                    ? quickActionsRoot.theme.getColor("tertiary")
                    : Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4)

                Behavior on color { ColorAnimation { duration: Design.motion.fast } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.action
                    icon: shellConfig.getIcon("system/moon.svg")
                    color: quickActionsRoot.nightLightEnabled
                        ? "#000000"
                        : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Design.space.hairline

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
                    font.pixelSize: Design.typeScale.bodySmall
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: nightLightArrowBtn
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: nightLightArrowMouse.containsMouse
                    ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("onSurface"), 0.14) : "rgba(255,255,255,0.14)")
                    : (quickActionsRoot.nightLightExpanded
                        ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("tertiary") || quickActionsRoot.theme.getColor("primary"), 0.15) : "rgba(255,255,255,0.1)")
                        : "transparent")

                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.sm
                    icon: "actions/chevron-right.svg"
                    rotation: quickActionsRoot.nightLightExpanded ? 90 : 0
                    Behavior on rotation { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
                    color: quickActionsRoot.nightLightExpanded
                        ? quickActionsRoot.theme.getColor("tertiary")
                        : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }

                UI.ActionArea {
                    id: nightLightArrowMouse
                    label: "Night light settings"
                    anchors.fill: parent
                    onActivated: {
                        quickActionsRoot.toggleNightLightExpanded();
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
            anchors.rightMargin: 38
            onActivated: quickActionsRoot.toggleNightLight()
        }
    }

    Rectangle {
        id: micCard
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: Design.radius.card
        color: !quickActionsRoot.isMicMuted
            ? (micMouse.containsMouse
                ? Qt.alpha(quickActionsRoot.theme.getColor("primaryContainer"), 0.56)
                : Qt.alpha(quickActionsRoot.theme.getColor("primaryContainer"), 0.38))
            : (micMouse.containsMouse
                ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.85)
                : Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.50))
        border.width: 1
        border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

        Behavior on color { ColorAnimation { duration: Design.motion.instant } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Design.space.sm
            spacing: Design.space.sm

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: !quickActionsRoot.isMicMuted
                    ? quickActionsRoot.theme.getColor("primary")
                    : Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4)

                Behavior on color { ColorAnimation { duration: Design.motion.fast } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.action
                    icon: shellConfig.getMicIcon(quickActionsRoot.isMicMuted)
                    color: !quickActionsRoot.isMicMuted
                        ? quickActionsRoot.theme.getColor("onPrimary")
                        : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Design.space.hairline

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
                    font.pixelSize: Design.typeScale.bodySmall
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: micArrowBtn
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                color: micArrowMouse.containsMouse
                    ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("onSurface"), 0.14) : "rgba(255,255,255,0.14)")
                    : (quickActionsRoot.micExpanded
                        ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("primary"), 0.15) : "rgba(255,255,255,0.1)")
                        : "transparent")

                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.sm
                    icon: "actions/chevron-right.svg"
                    rotation: quickActionsRoot.micExpanded ? 90 : 0
                    Behavior on rotation { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
                    color: quickActionsRoot.micExpanded
                        ? quickActionsRoot.theme.getColor("primary")
                        : quickActionsRoot.theme.getColor("onSurfaceVariant")
                }

                UI.ActionArea {
                    id: micArrowMouse
                    label: "Microphone level"
                    anchors.fill: parent
                    onActivated: {
                        quickActionsRoot.toggleMicExpanded();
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
            anchors.rightMargin: 38
            onActivated: quickActionsRoot.toggleMicMute()
        }
    }

    RowLayout {
        Layout.columnSpan: 2
        Layout.fillWidth: true
        spacing: Design.space.xs

        Repeater {
            model: [
                { id: "caffeine", label: quickActionsRoot.caffeineActive ? quickActionsRoot.caffeineDuration : "Caffeine", icon: "system/coffee.svg", active: quickActionsRoot.caffeineActive, role: "primary" },
                { id: "gaming", label: "Gaming", icon: "system/zap.svg", active: quickActionsRoot.gamingActive, role: "primary" },
                { id: "record", label: quickActionsRoot.recordingActive ? quickActionsRoot.recordingDuration : "Record", icon: "actions/crop.svg", active: quickActionsRoot.recordingActive || quickActionsRoot.recordExpanded, role: quickActionsRoot.recordingActive ? "error" : "primary" }
            ]

            delegate: Rectangle {
                id: modeChip
                Layout.fillWidth: true
                Layout.preferredHeight: 32
                radius: height / 2
                readonly property color activeBg: modelData.role === "error"
                    ? quickActionsRoot.theme.getColor("error")
                    : (modelData.role === "tertiary"
                        ? quickActionsRoot.theme.getColor("tertiary")
                        : quickActionsRoot.theme.getColor("primary"))
                readonly property color activeFg: modelData.role === "error"
                    ? quickActionsRoot.theme.getColor("onError")
                    : (modelData.role === "tertiary"
                        ? quickActionsRoot.theme.getColor("onTertiary")
                        : quickActionsRoot.theme.getColor("onPrimary"))

                color: modelData.active
                    ? activeBg
                    : (chipArea.containsMouse
                        ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.85)
                        : Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.5))
                border.width: modelData.active ? 0 : 1
                border.color: Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3)

                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: Design.space.xs

                    UI.Icon {
                        size: Design.icon.sm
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
                        if (modelData.id === "caffeine") quickActionsRoot.toggleCaffeine();
                        else if (modelData.id === "gaming") quickActionsRoot.toggleGaming();
                        else if (modelData.id === "record") quickActionsRoot.toggleRecordExpanded();
                    }
                }
            }
        }
    }
}
