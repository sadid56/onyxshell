import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: btMenuRoot
    Layout.fillWidth: true
    implicitHeight: expanded ? (cardWrapper.implicitHeight) : 0
    Layout.preferredHeight: implicitHeight
    opacity: expanded ? 1.0 : 0.0
    visible: expanded || opacity > 0.01
    clip: true

    property var theme: rootTheme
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

    Behavior on implicitHeight { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
    Behavior on opacity { NumberAnimation { duration: Design.motion.fast } }

    Rectangle {
        id: cardWrapper
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: btCol.implicitHeight + 16
        radius: Design.radius.card
        color: Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.45)

        ColumnLayout {
            id: btCol
            anchors.fill: parent
            anchors.margins: Design.space.sm
            spacing: Design.space.xs

            UI.Typography {
                visible: !btMenuRoot.adapter || !btMenuRoot.btEnabled || btMenuRoot.devices.length === 0
                Layout.fillWidth: true
                Layout.margins: Design.space.tight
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
                    radius: Design.radius.control
                    readonly property bool isConn: modelData.connected
                    color: isConn
                        ? btMenuRoot.theme.getColor("primary")
                        : (devMouse.containsMouse
                            ? Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.85)
                            : "transparent")

                    Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Design.space.compact
                        anchors.rightMargin: Design.space.compact
                        spacing: Design.space.sm

                        UI.Icon {
                            size: Design.icon.md
                            icon: devItem.isConn ? "bluetooth/bluetooth.svg" : "bluetooth/bluetooth-disabled.svg"
                            color: devItem.isConn
                                ? btMenuRoot.theme.getColor("onPrimary")
                                : btMenuRoot.theme.getColor("onSurfaceVariant")
                        }

                        UI.Typography {
                            Layout.fillWidth: true
                            theme: btMenuRoot.theme
                            text: modelData.name || "Bluetooth Device"
                            variant: "labelMedium"
                            font.bold: devItem.isConn
                            color: devItem.isConn
                                ? btMenuRoot.theme.getColor("onPrimary")
                                : btMenuRoot.theme.getColor("onSurface")
                            elide: Text.ElideRight
                        }

                        UI.Typography {
                            visible: devItem.isConn && modelData.batteryAvailable
                            theme: btMenuRoot.theme
                            text: Math.round(modelData.battery * 100) + "%"
                            variant: "labelSmall"
                            font.bold: true
                            color: btMenuRoot.theme.getColor("onPrimary")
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
