import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Networking
import "../../../components/ui" as UI

PanelWindow {
    id: wifiWindow

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusiveZone: 0

    property bool active: false
    visible: active || morphContainer.opacity > 0.01

    property var theme
    property real targetX: -1

    readonly property int safeWidth: wifiWindow.width > 0 ? wifiWindow.width : 1920
    readonly property int expandedWidth: 320
    readonly property int collapsedWidth: 140
    readonly property int expandedHeight: {
        if (showPasswordPrompt) return (pwdPrompt.errorMessage !== "") ? 260 : 230;
        var count = Math.min(wifiList.length, 6);
        if (count === 0 && isScanning) count = 3;
        return 40 + 1 + 12 + (count > 0 ? (count * 48 + 12) : 100) + 16;
    }

    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool isScanning: scanTimer.running
    readonly property var wifiList: {
        if (!active || !device || !Networking.wifiEnabled) return [];
        const networks = new Map();
        for (const network of device.networks.values) {
            if (!network.name) continue;
            const current = networks.get(network.name);
            const strength = Math.round(network.signalStrength * 100);
            if (current && (current.active || (!network.connected && current.signal >= strength))) continue;
            networks.set(network.name, {
                ssid: network.name,
                signal: strength,
                active: network.connected,
                saved: network.known,
                security: network.security === WifiSecurityType.Open ? "" : WifiSecurityType.toString(network.security),
                network: network
            });
        }
        return Array.from(networks.values()).sort((a, b) => b.active - a.active || b.signal - a.signal);
    }

    property var selectedNetwork: null
    readonly property string selectedSsid: selectedNetwork?.name ?? ""
    property bool showPasswordPrompt: false
    property var pending: null
    readonly property string connectingSsid: pending?.name ?? ""

    Binding {
        target: wifiWindow.device
        property: "scannerEnabled"
        value: true
        when: wifiWindow.active && wifiWindow.device !== null && Networking.wifiEnabled
    }

    property alias closeTimer: closeTimer

    Timer {
        id: closeTimer
        interval: 220
        repeat: false
        onTriggered: wifiWindow.active = false
    }

    Timer {
        id: scanTimer
        interval: 1800
    }

    property string failedSsid: ""
    property string failedErrorMessage: ""

    Timer {
        id: failedResetTimer
        interval: 4500
        repeat: false
        onTriggered: {
            wifiWindow.failedSsid = "";
            wifiWindow.failedErrorMessage = "";
        }
    }

    Timer {
        id: closeSuccessTimer
        interval: 1200
        repeat: false
        onTriggered: {
            if (wifiWindow.active) {
                wifiWindow.active = false;
            }
        }
    }

    function refreshWifi() {
        if (!active || !device || !Networking.wifiEnabled) return;
        device.scannerEnabled = false;
        device.scannerEnabled = true;
        scanTimer.restart();
    }

    function askPassword() {
        showPasswordPrompt = true;
        Qt.callLater(() => pwdPrompt.focusInput());
    }

    function supportsPassword(network) {
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae]
            .includes(network.security);
    }

    function connectTo(network, password = "") {
        if (!network || pending || network.connected) return;
        selectedNetwork = network;
        failedSsid = "";
        failedErrorMessage = "";
        failedResetTimer.stop();
        closeSuccessTimer.stop();

        const psk = supportsPassword(network);
        if (psk && !network.known && !password) {
            askPassword();
            return;
        }

        pending = network;
        connectTimeout.restart();
        if (psk && password) network.connectWithPsk(password);
        else network.connect();
    }

    function finishConnection(success, message) {
        connectTimeout.stop();
        const ssid = connectingSsid;
        pending = null;
        if (success) {
            showPasswordPrompt = false;
            closeSuccessTimer.restart();
        } else {
            failedSsid = ssid;
            failedErrorMessage = message;
            failedResetTimer.restart();
            if (showPasswordPrompt) pwdPrompt.showError(message);
        }
    }

    Timer {
        id: connectTimeout
        interval: 30000
        onTriggered: wifiWindow.finishConnection(false, "Connection timed out.")
    }

    Connections {
        target: wifiWindow.pending

        function onConnectedChanged() {
            if (wifiWindow.pending?.connected) wifiWindow.finishConnection(true, "");
        }

        function onConnectionFailed(reason) {
            const needsPassword = reason === ConnectionFailReason.NoSecrets;
            const retry = needsPassword && wifiWindow.pending && wifiWindow.supportsPassword(wifiWindow.pending)
                && !wifiWindow.showPasswordPrompt && wifiWindow.active;
            wifiWindow.finishConnection(false, needsPassword ? "Check network credentials." : "Connection failed.");
            if (retry) wifiWindow.askPassword();
        }
    }

    onActiveChanged: {
        if (active) {
            showPasswordPrompt = false;
            if (!pending) selectedNetwork = null;
            failedSsid = "";
            failedErrorMessage = "";
            closeTimer.stop();
            if (device && Networking.wifiEnabled) scanTimer.restart();
        } else {
            showPasswordPrompt = false;
            scanTimer.stop();
        }
    }

    Shortcut { sequence: "Escape"; enabled: wifiWindow.active; onActivated: wifiWindow.active = false }

    MouseArea {
        anchors.fill: parent
        enabled: wifiWindow.active
        onClicked: wifiWindow.active = false
    }

    readonly property int currentBarHeight: (typeof root !== "undefined" && root && root.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 36
    readonly property int hyprGap: 8
    readonly property int popupTopY: currentBarHeight + hyprGap

    Rectangle {
        id: morphContainer
        x: targetX > 0 ? Math.max(hyprGap, Math.min(targetX - expandedWidth / 2, safeWidth - expandedWidth - hyprGap)) : (safeWidth - expandedWidth - hyprGap)
        y: wifiWindow.active ? popupTopY : (popupTopY - 10)
        width: wifiWindow.expandedWidth
        height: wifiWindow.expandedHeight
        radius: 16
        color: wifiWindow.theme ? wifiWindow.theme.getColor("surface") : "#1e1e2e"
        border.width: 1
        border.color: wifiWindow.theme ? Qt.alpha(wifiWindow.theme.getColor("outlineVariant"), 0.3) : "#404040"
        clip: true
        opacity: wifiWindow.active ? 1.0 : 0.0
        scale: wifiWindow.active ? 1.0 : 0.95
        transformOrigin: Item.Top

        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutQuint } }

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: wifiWindow.active
            shadowColor: "#60000000"
            shadowBlur: 1.0
            shadowVerticalOffset: 8
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: closeTimer.stop()
            onPositionChanged: closeTimer.stop()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                height: 24

                RowLayout {
                    spacing: 8
                    Layout.alignment: Qt.AlignVCenter

                    IconImage {
                        width: 16
                        height: 16
                        source: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/globe.svg")
                        layer.enabled: true
                        layer.effect: MultiEffect { colorization: 1.0; colorizationColor: wifiWindow.theme ? wifiWindow.theme.getColor("primary") : "#adc6ff" }
                    }

                    UI.Typography {
                        theme: wifiWindow.theme
                        text: "Wi-Fi Networks"
                        variant: "titleMedium"
                        font.pixelSize: 14
                        font.bold: true
                        colorRole: "onSurface"
                    }
                }

                Item { Layout.fillWidth: true }

                IconImage {
                    width: 16
                    height: 16
                    source: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/arrow-clockwise-filled.svg")
                    layer.enabled: true
                    layer.effect: MultiEffect { colorization: 1.0; colorizationColor: wifiWindow.theme ? wifiWindow.theme.getColor("primary") : "#adc6ff" }
                    RotationAnimation on rotation { running: wifiWindow.isScanning; from: 0; to: 360; duration: 1000; loops: Animation.Infinite }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: wifiWindow.refreshWifi() }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: wifiWindow.theme ? wifiWindow.theme.getColor("outlineVariant") : "#20FFFFFF"
                opacity: 0.35
            }

            WifiNetworksList {
                wifiWindow: wifiWindow
                theme: wifiWindow.theme
                visible: !wifiWindow.showPasswordPrompt
                opacity: wifiWindow.active ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutQuad } }
            }

            WifiPasswordPrompt {
                id: pwdPrompt
                theme: wifiWindow.theme
                selectedSsid: wifiWindow.selectedSsid
                visible: wifiWindow.showPasswordPrompt
                onCancelRequested: wifiWindow.showPasswordPrompt = false
                onConnectRequested: pwd => {
                    wifiWindow.connectTo(wifiWindow.selectedNetwork, pwd);
                }
            }
        }
    }
}
