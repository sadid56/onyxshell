import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Bluetooth
import "../../../components/ui" as UI

GridLayout {
    id: quickActionsRoot
    Layout.fillWidth: true
    columns: 2
    rowSpacing: 8
    columnSpacing: 8

    property var theme
    property bool isMuted: false
    property bool isMicMuted: false
    property bool soundExpanded: false
    property bool bluetoothExpanded: false
    property bool micExpanded: false
    property bool nightLightEnabled: false
    property bool nightLightExpanded: false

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

    Rectangle {
        id: soundCard
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: 14
        color: muteMouse.containsMouse
            ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.85) : "#3a3030")
            : (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.50) : "#2d2424")
        border.width: 1
        border.color: quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3) : "#453838"

        Behavior on color { ColorAnimation { duration: 120 } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: 18
                color: !quickActionsRoot.isMuted
                    ? (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("primary") : "#ffb3b4")
                    : (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4) : "#403535")

                Behavior on color { ColorAnimation { duration: 160 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 18
                    icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getSpeakerIcon(quickActionsRoot.isMuted)
                    color: !quickActionsRoot.isMuted
                        ? (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onPrimary") : "#000000")
                        : (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onSurfaceVariant") : "#c5c5d8")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 1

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
                    font.pixelSize: 11
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.alignment: Qt.AlignVCenter
                radius: 13
                color: soundExpandMouse.containsMouse
                    ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("primary"), 0.2) : "#453838")
                    : "transparent"

                UI.Icon {
                    anchors.centerIn: parent
                    size: 13
                    icon: "actions/chevron-down.svg"
                    color: quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onSurfaceVariant") : "#c5c5d8"
                    rotation: quickActionsRoot.soundExpanded ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                }

                MouseArea {
                    id: soundExpandMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: quickActionsRoot.toggleSoundExpanded()
                }
            }
        }

        MouseArea {
            id: muteMouse
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.rightMargin: 36
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: quickActionsRoot.toggleMute()
        }
    }

    Rectangle {
        id: bluetoothCard
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: 14
        color: btMouse.containsMouse
            ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.85) : "#3a3030")
            : (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.50) : "#2d2424")
        border.width: 1
        border.color: quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3) : "#453838"

        Behavior on color { ColorAnimation { duration: 120 } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: 18
                color: quickActionsRoot.btEnabled
                    ? (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("primary") : "#ffb3b4")
                    : (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4) : "#403535")

                Behavior on color { ColorAnimation { duration: 160 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 18
                    icon: quickActionsRoot.btEnabled ? "bluetooth/bluetooth.svg" : "bluetooth/bluetooth-disabled.svg"
                    color: quickActionsRoot.btEnabled
                        ? (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onPrimary") : "#000000")
                        : (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onSurfaceVariant") : "#c5c5d8")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 1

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
                    font.pixelSize: 11
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.alignment: Qt.AlignVCenter
                radius: 13
                color: btExpandMouse.containsMouse
                    ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("primary"), 0.2) : "#453838")
                    : "transparent"

                UI.Icon {
                    anchors.centerIn: parent
                    size: 13
                    icon: "actions/chevron-down.svg"
                    color: quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onSurfaceVariant") : "#c5c5d8"
                    rotation: quickActionsRoot.bluetoothExpanded ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                }

                MouseArea {
                    id: btExpandMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: quickActionsRoot.toggleBluetoothExpanded()
                }
            }
        }

        MouseArea {
            id: btMouse
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.rightMargin: 36
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (quickActionsRoot.btAdapter) {
                    quickActionsRoot.btAdapter.enabled = !quickActionsRoot.btAdapter.enabled;
                }
            }
        }
    }

    Rectangle {
        id: nightLightCard
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: 14
        color: nightLightMouse.containsMouse
            ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.85) : "#3a3030")
            : (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.50) : "#2d2424")
        border.width: 1
        border.color: quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3) : "#453838"

        Behavior on color { ColorAnimation { duration: 120 } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: 18
                color: quickActionsRoot.nightLightEnabled
                    ? (quickActionsRoot.theme ? (quickActionsRoot.theme.getColor("tertiary") || "#ffb875") : "#ffb875")
                    : (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4) : "#403535")

                Behavior on color { ColorAnimation { duration: 160 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 18
                    icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/moon.svg")
                    color: quickActionsRoot.nightLightEnabled
                        ? "#000000"
                        : (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onSurfaceVariant") : "#c5c5d8")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 1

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
                    font.pixelSize: 11
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: nightLightArrowBtn
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.alignment: Qt.AlignVCenter
                radius: 13
                color: nightLightArrowMouse.containsMouse
                    ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("onSurface"), 0.14) : "rgba(255,255,255,0.14)")
                    : (quickActionsRoot.nightLightExpanded
                        ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("tertiary") || quickActionsRoot.theme.getColor("primary"), 0.15) : "rgba(255,255,255,0.1)")
                        : "transparent")

                Behavior on color { ColorAnimation { duration: 120 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 14
                    icon: "actions/chevron-right.svg"
                    rotation: quickActionsRoot.nightLightExpanded ? 90 : 0
                    Behavior on rotation { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    color: quickActionsRoot.nightLightExpanded
                        ? (quickActionsRoot.theme ? (quickActionsRoot.theme.getColor("tertiary") || "#ffb875") : "#ffb875")
                        : (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onSurfaceVariant") : "#c5c5d8")
                }

                MouseArea {
                    id: nightLightArrowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        quickActionsRoot.toggleNightLightExpanded();
                    }
                }
            }
        }

        MouseArea {
            id: nightLightMouse
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.rightMargin: 38
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: quickActionsRoot.toggleNightLight()
        }
    }

    Rectangle {
        id: micCard
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: 14
        color: micMouse.containsMouse
            ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.85) : "#3a3030")
            : (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("surfaceVariant"), 0.50) : "#2d2424")
        border.width: 1
        border.color: quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.3) : "#453838"

        Behavior on color { ColorAnimation { duration: 120 } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: 18
                color: !quickActionsRoot.isMicMuted
                    ? (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("primary") : "#ffb3b4")
                    : (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("outlineVariant"), 0.4) : "#403535")

                Behavior on color { ColorAnimation { duration: 160 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 18
                    icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getMicIcon(quickActionsRoot.isMicMuted)
                    color: !quickActionsRoot.isMicMuted
                        ? (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onPrimary") : "#000000")
                        : (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onSurfaceVariant") : "#c5c5d8")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 1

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
                    font.pixelSize: 11
                    colorRole: "onSurfaceVariant"
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: micArrowBtn
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.alignment: Qt.AlignVCenter
                radius: 13
                color: micArrowMouse.containsMouse
                    ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("onSurface"), 0.14) : "rgba(255,255,255,0.14)")
                    : (quickActionsRoot.micExpanded
                        ? (quickActionsRoot.theme ? Qt.alpha(quickActionsRoot.theme.getColor("primary"), 0.15) : "rgba(255,255,255,0.1)")
                        : "transparent")

                Behavior on color { ColorAnimation { duration: 120 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 14
                    icon: "actions/chevron-right.svg"
                    rotation: quickActionsRoot.micExpanded ? 90 : 0
                    Behavior on rotation { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    color: quickActionsRoot.micExpanded
                        ? (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("primary") : "#ffb3b4")
                        : (quickActionsRoot.theme ? quickActionsRoot.theme.getColor("onSurfaceVariant") : "#c5c5d8")
                }

                MouseArea {
                    id: micArrowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        quickActionsRoot.toggleMicExpanded();
                    }
                }
            }
        }

        MouseArea {
            id: micMouse
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.rightMargin: 38
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: quickActionsRoot.toggleMicMute()
        }
    }
}
