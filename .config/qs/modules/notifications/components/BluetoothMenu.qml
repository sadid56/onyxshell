import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import "../../../components/ui" as UI

Item {
    id: btMenuRoot
    Layout.fillWidth: true
    implicitHeight: expanded ? (cardWrapper.implicitHeight) : 0
    Layout.preferredHeight: implicitHeight
    opacity: expanded ? 1.0 : 0.0
    visible: expanded || opacity > 0.01
    clip: true

    property var theme
    property bool expanded: false

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: adapter ? adapter.enabled : false
    readonly property var devices: {
        if (!adapter || !adapter.devices) return [];
        var list = [];
        var vals = adapter.devices.values;
        for (var i = 0; i < vals.length; i++) {
            var d = vals[i];
            if (d && (d.paired || d.bonded || d.connected)) {
                list.push(d);
            }
        }
        list.sort((a, b) => (b.connected ? 1 : 0) - (a.connected ? 1 : 0));
        return list;
    }

    Behavior on implicitHeight { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 150 } }

    Rectangle {
        id: cardWrapper
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: btCol.implicitHeight + 16
        radius: 14
        color: btMenuRoot.theme ? Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.45) : "#2a272b"

        ColumnLayout {
            id: btCol
            anchors.fill: parent
            anchors.margins: 8
            spacing: 4

            UI.Typography {
                visible: !btMenuRoot.adapter || !btMenuRoot.btEnabled || btMenuRoot.devices.length === 0
                Layout.fillWidth: true
                Layout.margins: 6
                theme: btMenuRoot.theme
                text: !btMenuRoot.adapter
                    ? "No Bluetooth adapter"
                    : (!btMenuRoot.btEnabled ? "Bluetooth is turned off" : "No paired devices")
                variant: "bodySmall"
                colorRole: "onSurfaceVariant"
            }

            Repeater {
                model: btMenuRoot.btEnabled ? btMenuRoot.devices : []

                delegate: Rectangle {
                    id: devItem
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    radius: 10
                    readonly property bool isConn: modelData.connected
                    color: isConn
                        ? (btMenuRoot.theme ? btMenuRoot.theme.getColor("primary") : "#ffb3b4")
                        : (devMouse.containsMouse
                            ? (btMenuRoot.theme ? Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.85) : "#3d383c")
                            : "transparent")

                    Behavior on color { ColorAnimation { duration: 120 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        UI.Icon {
                            size: 15
                            icon: devItem.isConn ? "bluetooth/bluetooth.svg" : "bluetooth/bluetooth-disabled.svg"
                            color: devItem.isConn
                                ? (btMenuRoot.theme ? btMenuRoot.theme.getColor("onPrimary") : "#1b1111")
                                : (btMenuRoot.theme ? btMenuRoot.theme.getColor("onSurfaceVariant") : "#c8c5cc")
                        }

                        UI.Typography {
                            Layout.fillWidth: true
                            theme: btMenuRoot.theme
                            text: modelData.name || "Bluetooth Device"
                            variant: "labelMedium"
                            font.bold: devItem.isConn
                            color: devItem.isConn
                                ? (btMenuRoot.theme ? btMenuRoot.theme.getColor("onPrimary") : "#1b1111")
                                : (btMenuRoot.theme ? btMenuRoot.theme.getColor("onSurface") : "#e5e1e3")
                            elide: Text.ElideRight
                        }

                        UI.Typography {
                            visible: devItem.isConn && modelData.batteryAvailable
                            theme: btMenuRoot.theme
                            text: Math.round(modelData.battery * 100) + "%"
                            variant: "labelSmall"
                            font.bold: true
                            color: btMenuRoot.theme ? btMenuRoot.theme.getColor("onPrimary") : "#1b1111"
                        }
                    }

                    MouseArea {
                        id: devMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (modelData.connected) {
                                modelData.connected = false;
                            } else if (typeof modelData.connect === "function") {
                                modelData.connect();
                            } else {
                                modelData.connected = true;
                            }
                        }
                    }
                }
            }
        }
    }
}
