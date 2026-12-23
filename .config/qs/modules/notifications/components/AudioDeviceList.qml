import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../../../core/PrivacyLogic.js" as PrivacyLogic
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: deviceListRoot
    Layout.fillWidth: true
    implicitHeight: expanded ? cardWrapper.implicitHeight : 0
    Layout.preferredHeight: implicitHeight
    opacity: expanded ? 1.0 : 0.0
    visible: expanded || opacity > 0.01
    clip: true

    property var theme: UiDefaults.theme
    property bool expanded: false
    property string mode: "output"

    readonly property bool isInput: mode === "input"

    readonly property var devices: {
        var list = [];
        var nodes = Pipewire.ready && Pipewire.nodes ? Pipewire.nodes.values : [];
        for (var i = 0; i < nodes.length; i++) {
            var n = nodes[i];
            if (isInput ? PrivacyLogic.isInputSourceDevice(n) : PrivacyLogic.isOutputSinkDevice(n)) {
                list.push(n);
            }
        }
        return list;
    }

    function isBluetoothDevice(node) {
        if (!node) return false;
        var name = String(node.name || "").toLowerCase();
        var props = node.properties || ({});
        var bus = String(props["device.bus"] || "").toLowerCase();
        var api = String(props["device.api"] || "").toLowerCase();
        return bus === "bluetooth" || api === "bluez5" || name.indexOf("bluez") !== -1;
    }

    function deviceIcon(node) {
        if (isBluetoothDevice(node)) return "bluetooth/bluetooth.svg";
        return isInput ? "audio/mic.svg" : "audio/speaker.svg";
    }

    function isDefaultDevice(node) {
        return isInput
            ? (Pipewire.defaultAudioSource === node)
            : (Pipewire.defaultAudioSink === node);
    }

    function selectDevice(node) {
        if (!node) return;
        if (isInput) {
            Pipewire.preferredDefaultAudioSource = node;
        } else {
            Pipewire.preferredDefaultAudioSink = node;
        }
    }

    Behavior on implicitHeight { NumberAnimation { duration: Tokens.motion.normal; easing.type: Tokens.motion.enter } }
    Behavior on opacity { NumberAnimation { duration: Tokens.motion.fast } }

    Rectangle {
        id: cardWrapper
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: deviceCol.implicitHeight + Tokens.space.compact * 2
        radius: Tokens.radius.panel
        color: Qt.alpha(deviceListRoot.theme.getColor("surfaceVariant"), 0.38)
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(deviceListRoot.theme.getColor("outlineVariant"), 0.22)

        ColumnLayout {
            id: deviceCol
            anchors.fill: parent
            anchors.margins: Tokens.space.compact
            spacing: Tokens.space.xs

            UI.Typography {
                visible: deviceListRoot.devices.length === 0
                Layout.fillWidth: true
                Layout.margins: Tokens.space.sm
                theme: deviceListRoot.theme
                text: deviceListRoot.isInput ? "No audio inputs found" : "No audio outputs found"
                variant: "bodySmall"
                colorRole: "onSurfaceVariant"
                horizontalAlignment: Text.AlignHCenter
            }

            Repeater {
                model: deviceListRoot.devices

                delegate: Rectangle {
                    id: deviceItem
                    Layout.fillWidth: true
                    Layout.preferredHeight: Tokens.list.deviceRow
                    radius: height / 2
                    readonly property bool isDefault: deviceListRoot.isDefaultDevice(modelData)
                    color: isDefault
                        ? deviceListRoot.theme.getColor("primary")
                        : (deviceArea.containsMouse
                            ? Qt.alpha(deviceListRoot.theme.getColor("surfaceVariant"), 0.85)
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
                            color: deviceItem.isDefault
                                ? Qt.alpha(deviceListRoot.theme.getColor("onPrimary"), 0.16)
                                : Qt.alpha(deviceListRoot.theme.getColor("surfaceVariant"), 0.65)
                            Layout.alignment: Qt.AlignVCenter

                            UI.Icon {
                                anchors.centerIn: parent
                                size: Tokens.icon.sm
                                icon: deviceListRoot.deviceIcon(modelData)
                                color: deviceItem.isDefault
                                    ? deviceListRoot.theme.getColor("onPrimary")
                                    : deviceListRoot.theme.getColor("onSurfaceVariant")
                            }
                        }

                        UI.Typography {
                            Layout.fillWidth: true
                            theme: deviceListRoot.theme
                            text: modelData.description || modelData.nickname || modelData.name || (deviceListRoot.isInput ? "Input" : "Output")
                            variant: "labelMedium"
                            font.bold: deviceItem.isDefault
                            color: deviceItem.isDefault
                                ? deviceListRoot.theme.getColor("onPrimary")
                                : deviceListRoot.theme.getColor("onSurface")
                            elide: Text.ElideRight
                        }

                        UI.Icon {
                            visible: deviceItem.isDefault
                            size: Tokens.icon.sm
                            icon: "actions/check.svg"
                            color: deviceListRoot.theme.getColor("onPrimary")
                        }
                    }

                    UI.ActionArea {
                        id: deviceArea
                        anchors.fill: parent
                        label: (deviceListRoot.isInput ? "Select microphone " : "Select speaker ") + (modelData.description || modelData.nickname || modelData.name || "")
                        onActivated: deviceListRoot.selectDevice(modelData)
                    }
                }
            }
        }
    }
}
