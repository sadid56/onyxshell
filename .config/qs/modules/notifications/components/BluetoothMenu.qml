import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: btMenuRoot
    Layout.fillWidth: true
    implicitHeight: expanded ? cardWrapper.implicitHeight : 0
    Layout.preferredHeight: implicitHeight
    opacity: expanded ? 1.0 : 0.0
    visible: expanded || opacity > 0.01
    clip: true

    property var theme: UiDefaults.theme
    property bool expanded: false
    property bool isScanning: false

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: adapter ? adapter.enabled : false

    readonly property var pairedDevices: {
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

    readonly property var availableDevices: {
        if (!adapter || !adapter.devices || !btEnabled) return [];
        var list = [];
        var vals = adapter.devices.values;
        for (var i = 0; i < vals.length; i++) {
            var d = vals[i];
            if (!d || d.paired || d.bonded || d.connected) continue;
            var nm = String(d.name || "").trim();
            if (!nm || nm === String(d.address || "").trim()) continue;
            list.push(d);
        }
        return list;
    }

    function setScanning(enable) {
        if (!adapter || !btEnabled) {
            isScanning = false;
            return;
        }
        isScanning = enable;
        try { adapter.discovering = enable; } catch (e) {}
        if (enable) {
            try { adapter.discoverable = true; } catch (e) {}
            try { adapter.pairable = true; } catch (e) {}
            Quickshell.execDetached(["sh", "-c", "bluetoothctl pairable on && bluetoothctl discoverable on"]);
        }
    }

    function pairAndConnect(dev) {
        if (!dev) return;
        try {
            if (typeof dev.pair === "function") dev.pair();
            if (typeof dev.connect === "function") dev.connect();
        } catch (e) {}
        if (dev.address) {
            var addr = String(dev.address).trim();
            if (/^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$/.test(addr)) {
                Quickshell.execDetached(["sh", "-c", "bluetoothctl trust '" + addr + "' && bluetoothctl pair '" + addr + "' && bluetoothctl connect '" + addr + "'"]);
            }
        }
    }

    onExpandedChanged: {
        if (!expanded && isScanning) setScanning(false);
    }

    onBtEnabledChanged: {
        if (!btEnabled && isScanning) isScanning = false;
    }

    Behavior on implicitHeight { NumberAnimation { duration: Tokens.motion.normal; easing.type: Tokens.motion.enter } }
    Behavior on opacity { NumberAnimation { duration: Tokens.motion.fast } }

    Rectangle {
        id: cardWrapper
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: btCol.implicitHeight + Tokens.space.compact * 2
        radius: Tokens.radius.panel
        color: Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.38)
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(btMenuRoot.theme.getColor("outlineVariant"), 0.22)

        ColumnLayout {
            id: btCol
            anchors.fill: parent
            anchors.margins: Tokens.space.compact
            spacing: Tokens.space.xs

            // Scan toggle pill row when Bluetooth is enabled
            RowLayout {
                visible: btMenuRoot.adapter && btMenuRoot.btEnabled
                Layout.fillWidth: true
                Layout.bottomMargin: Tokens.space.micro
                spacing: Tokens.space.sm

                UI.Typography {
                    Layout.fillWidth: true
                    theme: btMenuRoot.theme
                    text: btMenuRoot.isScanning ? "Scanning for devices…" : "Bluetooth Devices"
                    variant: "labelSmall"
                    font.bold: true
                    colorRole: "onSurfaceVariant"
                    Layout.leftMargin: Tokens.space.xs
                }

                Rectangle {
                    implicitWidth: scanRow.implicitWidth + Tokens.space.roomy
                    height: Tokens.control.button
                    radius: height / 2
                    color: btMenuRoot.isScanning
                        ? btMenuRoot.theme.getColor("primary")
                        : (scanArea.containsMouse
                            ? Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.9)
                            : Qt.alpha(btMenuRoot.theme.getColor("surface"), 0.7))

                    RowLayout {
                        id: scanRow
                        anchors.centerIn: parent
                        spacing: Tokens.space.xs

                        UI.Icon {
                            size: Tokens.icon.sm
                            icon: "system/arrow-clockwise-filled.svg"
                            color: btMenuRoot.isScanning
                                ? btMenuRoot.theme.getColor("onPrimary")
                                : btMenuRoot.theme.getColor("onSurface")
                        }

                        UI.Typography {
                            theme: btMenuRoot.theme
                            text: btMenuRoot.isScanning ? "Stop" : "Scan"
                            variant: "labelSmall"
                            font.bold: true
                            color: btMenuRoot.isScanning
                                ? btMenuRoot.theme.getColor("onPrimary")
                                : btMenuRoot.theme.getColor("onSurface")
                        }
                    }

                    UI.ActionArea {
                        id: scanArea
                        anchors.fill: parent
                        label: btMenuRoot.isScanning ? "Stop Bluetooth scan" : "Scan for Bluetooth devices"
                        onActivated: btMenuRoot.setScanning(!btMenuRoot.isScanning)
                    }
                }
            }

            UI.Typography {
                visible: !btMenuRoot.adapter || !btMenuRoot.btEnabled || (btMenuRoot.pairedDevices.length === 0 && btMenuRoot.availableDevices.length === 0)
                Layout.fillWidth: true
                Layout.margins: Tokens.space.sm
                theme: btMenuRoot.theme
                text: !btMenuRoot.adapter
                    ? "No Bluetooth adapter"
                    : (!btMenuRoot.btEnabled
                        ? "Bluetooth is turned off"
                        : (btMenuRoot.isScanning ? "Looking for nearby devices…" : "No paired devices — tap Scan to pair"))
                variant: "bodySmall"
                colorRole: "onSurfaceVariant"
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            // Paired / connected devices
            Repeater {
                model: btMenuRoot.btEnabled ? btMenuRoot.pairedDevices : []

                delegate: Rectangle {
                    id: devItem
                    Layout.fillWidth: true
                    Layout.preferredHeight: Tokens.list.deviceRow
                    radius: height / 2
                    readonly property bool isConn: modelData.connected
                    color: isConn
                        ? btMenuRoot.theme.getColor("primary")
                        : (devMouse.containsMouse
                            ? Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.85)
                            : "transparent")

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Tokens.space.tight
                        anchors.rightMargin: Tokens.space.md
                        spacing: Tokens.space.compact

                        Rectangle {
                            width: Tokens.control.button
                            height: Tokens.control.button
                            radius: height / 2
                            color: devItem.isConn
                                ? Qt.alpha(btMenuRoot.theme.getColor("onPrimary"), 0.16)
                                : Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.65)
                            Layout.alignment: Qt.AlignVCenter

                            UI.Icon {
                                anchors.centerIn: parent
                                size: Tokens.icon.sm
                                icon: devItem.isConn ? "bluetooth/bluetooth.svg" : "bluetooth/bluetooth-disabled.svg"
                                color: devItem.isConn
                                    ? btMenuRoot.theme.getColor("onPrimary")
                                    : btMenuRoot.theme.getColor("onSurfaceVariant")
                            }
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

                        UI.Icon {
                            visible: devItem.isConn
                            size: Tokens.icon.sm
                            icon: "actions/check.svg"
                            color: btMenuRoot.theme.getColor("onPrimary")
                        }
                    }

                    UI.ActionArea {
                        id: devMouse
                        anchors.fill: parent
                        label: (devItem.isConn ? "Disconnect " : "Connect ") + (modelData.name || "Bluetooth Device")
                        onActivated: {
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

            // Divider when both paired and newly discovered devices exist
            UI.Divider {
                visible: btMenuRoot.pairedDevices.length > 0 && btMenuRoot.availableDevices.length > 0
                theme: btMenuRoot.theme
                horizontal: true
                Layout.fillWidth: true
                Layout.topMargin: Tokens.space.xs
                Layout.bottomMargin: Tokens.space.micro
            }

            UI.Typography {
                visible: btMenuRoot.availableDevices.length > 0
                theme: btMenuRoot.theme
                text: "Available"
                variant: "labelSmall"
                font.bold: true
                colorRole: "onSurfaceVariant"
                Layout.leftMargin: Tokens.space.xs
            }

            // Discovered unpaired devices (tap to pair & connect)
            Repeater {
                model: btMenuRoot.availableDevices

                delegate: Rectangle {
                    id: availItem
                    Layout.fillWidth: true
                    Layout.preferredHeight: Tokens.list.deviceRow
                    radius: height / 2
                    color: availMouse.containsMouse
                        ? Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.85)
                        : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Tokens.space.tight
                        anchors.rightMargin: Tokens.space.md
                        spacing: Tokens.space.compact

                        Rectangle {
                            width: Tokens.control.button
                            height: Tokens.control.button
                            radius: height / 2
                            color: Qt.alpha(btMenuRoot.theme.getColor("surfaceVariant"), 0.65)
                            Layout.alignment: Qt.AlignVCenter

                            UI.Icon {
                                anchors.centerIn: parent
                                size: Tokens.icon.sm
                                icon: "bluetooth/bluetooth.svg"
                                color: btMenuRoot.theme.getColor("primary")
                            }
                        }

                        UI.Typography {
                            Layout.fillWidth: true
                            theme: btMenuRoot.theme
                            text: modelData.name || modelData.address || "Device"
                            variant: "labelMedium"
                            colorRole: "onSurface"
                            elide: Text.ElideRight
                        }

                        UI.Typography {
                            theme: btMenuRoot.theme
                            text: "Pair"
                            variant: "labelSmall"
                            font.bold: true
                            color: btMenuRoot.theme.getColor("primary")
                        }
                    }

                    UI.ActionArea {
                        id: availMouse
                        anchors.fill: parent
                        label: "Pair " + (modelData.name || modelData.address || "Device")
                        onActivated: btMenuRoot.pairAndConnect(modelData)
                    }
                }
            }
        }
    }
}
