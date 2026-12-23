import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Networking
import "../../../components/containers"
import "../../../components/ui" as UI
import "../../../design"

LayerWindow {
    id: wifiWindow

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || morphContainer.opacity > 0.01

    property var theme: UiDefaults.theme
    property real targetX: -1

    readonly property int safeWidth: wifiWindow.width > 0 ? wifiWindow.width : 1920
    readonly property int expandedWidth: Tokens.panel.wifiWidth
    readonly property int collapsedWidth: Tokens.panel.wifiCollapsed
    readonly property int expandedHeight: {
        if (showPasswordPrompt)
            return (pwdPrompt.errorMessage !== "") ? Tokens.panel.wifiError : Tokens.panel.wifiPrompt
        var count = Math.min(wifiList.length, 6)
        if (count === 0 && isScanning)
            count = 3
        const chrome = 2 * (Tokens.space.inset + Tokens.space.compact) + Tokens.control.small + Tokens.space.hairline
        const rows = count * Tokens.list.wifiRow + Math.max(0, count - 1) * Tokens.space.xs
        return chrome + (count > 0 ? rows : Tokens.panel.wifiEmpty)
    }

    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool isScanning: scanTimer.running
    readonly property var wifiList: {
        if (!active || !device || !Networking.wifiEnabled)
            return []
        const networks = new Map()
        for (const network of device.networks.values) {
            if (!network.name)
                continue
            const current = networks.get(network.name)
            const strength = Math.round(network.signalStrength * 100)
            if (current && (current.active || (!network.connected && current.signal >= strength)))
                continue
            networks.set(network.name, {
                ssid: network.name,
                signal: strength,
                active: network.connected,
                saved: network.known,
                security: network.security === WifiSecurityType.Open ? "" : WifiSecurityType.toString(network.security),
                network: network
            })
        }
        return Array.from(networks.values()).sort((a, b) => b.active - a.active || b.signal - a.signal)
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
            wifiWindow.failedSsid = ""
            wifiWindow.failedErrorMessage = ""
        }
    }

    Timer {
        id: closeSuccessTimer
        interval: 1200
        repeat: false
        onTriggered: {
            if (wifiWindow.active) {
                wifiWindow.active = false
            }
        }
    }

    function refreshWifi() {
        if (!active || !device || !Networking.wifiEnabled)
            return
        device.scannerEnabled = false
        device.scannerEnabled = true
        scanTimer.restart()
    }

    function askPassword() {
        showPasswordPrompt = true
        Qt.callLater(() => pwdPrompt.focusInput())
    }

    function supportsPassword(network) {
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security)
    }

    function connectTo(network, password = "") {
        if (!network || pending || network.connected)
            return
        selectedNetwork = network
        failedSsid = ""
        failedErrorMessage = ""
        failedResetTimer.stop()
        closeSuccessTimer.stop()

        const psk = supportsPassword(network)
        if (psk && !network.known && !password) {
            askPassword()
            return
        }

        pending = network
        connectTimeout.restart()
        if (psk && password)
            network.connectWithPsk(password)
        else
            network.connect()
    }

    function finishConnection(success, message) {
        connectTimeout.stop()
        const ssid = connectingSsid
        pending = null
        if (success) {
            showPasswordPrompt = false
            closeSuccessTimer.restart()
        } else {
            failedSsid = ssid
            failedErrorMessage = message
            failedResetTimer.restart()
            if (showPasswordPrompt)
                pwdPrompt.showError(message)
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
            if (wifiWindow.pending?.connected)
                wifiWindow.finishConnection(true, "")
        }

        function onConnectionFailed(reason) {
            const needsPassword = reason === ConnectionFailReason.NoSecrets
            const retry = needsPassword && wifiWindow.pending && wifiWindow.supportsPassword(wifiWindow.pending) && !wifiWindow.showPasswordPrompt && wifiWindow.active
            wifiWindow.finishConnection(false, needsPassword ? "Check network credentials." : "Connection failed.")
            if (retry)
                wifiWindow.askPassword()
        }
    }

    onActiveChanged: {
        if (active) {
            showPasswordPrompt = false
            if (!pending)
                selectedNetwork = null
            failedSsid = ""
            failedErrorMessage = ""
            closeTimer.stop()
            if (device && Networking.wifiEnabled)
                scanTimer.restart()
        } else {
            showPasswordPrompt = false
            scanTimer.stop()
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: wifiWindow.active
        onActivated: wifiWindow.active = false
    }

    MouseArea {
        anchors.fill: parent
        enabled: wifiWindow.active
        onClicked: wifiWindow.active = false
    }

    readonly property int safeHeight: wifiWindow.height > 0 ? wifiWindow.height : (wifiWindow.screen ? wifiWindow.screen.height : 1080)
    readonly property int currentBarHeight: Tokens.preferences?.barHeight ?? Tokens.bar.height
    readonly property int hyprGap: Tokens.space.sm
    readonly property bool isBottomBar: Tokens.preferences?.barPosition === "bottom"
    readonly property int popupTopY: isBottomBar ? Math.max(hyprGap, safeHeight - currentBarHeight - hyprGap - expandedHeight) : currentBarHeight + hyprGap

    Rectangle {
        id: morphContainer
        x: targetX > 0 ? Math.max(hyprGap, Math.min(targetX - expandedWidth / 2, safeWidth - expandedWidth - hyprGap)) : (safeWidth - expandedWidth - hyprGap)
        anchors.top: wifiWindow.isBottomBar ? undefined : parent.top
        anchors.topMargin: wifiWindow.isBottomBar ? 0 : (wifiWindow.currentBarHeight + wifiWindow.hyprGap)
        anchors.bottom: wifiWindow.isBottomBar ? parent.bottom : undefined
        anchors.bottomMargin: wifiWindow.isBottomBar ? (wifiWindow.currentBarHeight + wifiWindow.hyprGap) : 0
        width: wifiWindow.expandedWidth
        height: wifiWindow.expandedHeight
        radius: Tokens.radius.panel
        color: wifiWindow.theme.getColor("surface")
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(wifiWindow.theme.getColor("outlineVariant"), 0.3)
        clip: true
        opacity: wifiWindow.active ? 1.0 : 0.0
        scale: wifiWindow.active ? 1.0 : 0.95
        transformOrigin: wifiWindow.isBottomBar ? Item.Bottom : Item.Top

        transform: Translate {
            y: wifiWindow.active ? 0 : (wifiWindow.isBottomBar ? 12 : -12)
            Behavior on y {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.emphasized
                }
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.emphasized
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.fast
                easing.type: Tokens.motion.standard
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.emphasized
            }
        }

        layer.enabled: Tokens.shadowsEnabled && wifiWindow.visible
        layer.effect: MultiEffect {
            shadowEnabled: wifiWindow.active
            shadowColor: Tokens.popupShadow
            shadowBlur: 1.0
            shadowVerticalOffset: Tokens.space.sm
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: closeTimer.stop()
            onPositionChanged: closeTimer.stop()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space.inset
            spacing: Tokens.space.compact

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: Tokens.control.small

                RowLayout {
                    spacing: Tokens.space.sm
                    Layout.alignment: Qt.AlignVCenter

                    IconImage {
                        width: Tokens.icon.md
                        height: Tokens.icon.md
                        source: UiIcons.getIcon("system/globe.svg")
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            colorization: 1.0
                            colorizationColor: wifiWindow.theme.getColor("primary")
                        }
                    }

                    UI.Typography {
                        theme: wifiWindow.theme
                        text: "Wi-Fi Networks"
                        variant: "titleMedium"
                        font.pixelSize: Tokens.typeScale.bodyLarge
                        font.bold: true
                        colorRole: "onSurface"
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                IconImage {
                    width: Tokens.icon.md
                    height: Tokens.icon.md
                    source: UiIcons.getIcon("system/arrow-clockwise-filled.svg")
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: wifiWindow.theme.getColor("primary")
                    }
                    RotationAnimation on rotation {
                        running: Tokens.animated && wifiWindow.isScanning
                        from: 0
                        to: 360
                        duration: Tokens.motion.spin
                        loops: Animation.Infinite
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: wifiWindow.refreshWifi()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: Tokens.space.hairline
                color: wifiWindow.theme.getColor("outlineVariant")
                opacity: 0.35
            }

            WifiNetworksList {
                wifiWindow: wifiWindow
                theme: wifiWindow.theme
                visible: !wifiWindow.showPasswordPrompt
                opacity: wifiWindow.active ? 1.0 : 0.0
                Behavior on opacity {
                    NumberAnimation {
                        duration: Tokens.motion.normal
                        easing.type: Tokens.motion.standard
                    }
                }
            }

            WifiPasswordPrompt {
                id: pwdPrompt
                theme: wifiWindow.theme
                selectedSsid: wifiWindow.selectedSsid
                visible: wifiWindow.showPasswordPrompt
                onCancelRequested: wifiWindow.showPasswordPrompt = false
                onConnectRequested: pwd => {
                    wifiWindow.connectTo(wifiWindow.selectedNetwork, pwd)
                }
            }
        }
    }
}
