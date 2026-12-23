import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: delegateWrapper
    width: parentListView ? parentListView.width : Tokens.panel.wifiWidth - 2 * Tokens.space.xl
    height: Tokens.list.wifiRow
    z: 1

    property var parentListView
    property var wifiWindow
    property var theme: UiDefaults.theme
    readonly property var netInfo: modelData
    readonly property bool isHighlighted: parentListView ? parentListView.isItemHighlighted(index) : false

    readonly property bool isConnecting: wifiWindow ? (wifiWindow.connectingSsid === delegateWrapper.netInfo.ssid) : false
    readonly property bool isFailed: wifiWindow ? (wifiWindow.failedSsid === delegateWrapper.netInfo.ssid) : false

    readonly property string statusText: {
        if (isConnecting)
            return "Connecting..."
        if (isFailed)
            return "Failed"
        if (delegateWrapper.netInfo.active)
            return "Connected"
        if (delegateWrapper.netInfo.saved)
            return "Saved"
        return ""
    }

    readonly property color statusColor: {
        if (isFailed)
            return delegateWrapper.theme.getColor("error")
        if (isConnecting || delegateWrapper.netInfo.active || delegateWrapper.netInfo.saved)
            return delegateWrapper.theme.getColor("primary")
        return delegateWrapper.theme.getColor("outline")
    }

    signal itemClicked(var info)

    Rectangle {
        id: highlightBg
        anchors.fill: parent
        radius: Tokens.radius.card
        visible: false
    }

    UI.ActionArea {
        id: mouseArea
        label: delegateWrapper.netInfo.ssid
        Accessible.description: delegateWrapper.statusText
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: (delegateWrapper.netInfo.active || delegateWrapper.isConnecting) ? Qt.ArrowCursor : Qt.PointingHandCursor

        z: 3
        onEntered: {
            if (parentListView) {
                parentListView.currentIndex = index
                parentListView.hoverItem(index, delegateWrapper.y, delegateWrapper.height)
            }
        }
        onExited: {
            if (parentListView) {
                parentListView.unhoverItem(index)
            }
        }
        onActivated: {
            if (!delegateWrapper.isConnecting) {
                delegateWrapper.itemClicked(delegateWrapper.netInfo)
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.space.compact
        anchors.rightMargin: Tokens.space.md
        spacing: Tokens.space.compact
        z: 2

        Rectangle {
            width: Tokens.control.button
            height: Tokens.control.button
            radius: height / 2
            color: {
                if (delegateWrapper.netInfo.active || delegateWrapper.isConnecting)
                    return Qt.alpha(delegateWrapper.theme.getColor("primary"), 0.20)
                if (delegateWrapper.isFailed)
                    return Qt.alpha(delegateWrapper.theme.getColor("error"), 0.20)
                return Qt.alpha(delegateWrapper.theme.getColor("surfaceVariant"), 0.60)
            }
            Layout.alignment: Qt.AlignVCenter

            IconImage {
                anchors.centerIn: parent
                width: Tokens.icon.sm
                height: Tokens.icon.sm
                source: UiIcons.getWifiIcon(delegateWrapper.netInfo.signal, true, true)
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: delegateWrapper.statusColor
                }
            }
        }

        UI.Typography {
            theme: delegateWrapper.theme
            text: delegateWrapper.netInfo.ssid
            variant: "bodyMedium"
            font.bold: delegateWrapper.netInfo.active || delegateWrapper.netInfo.saved || delegateWrapper.isConnecting
            color: (delegateWrapper.netInfo.active || delegateWrapper.isConnecting) ? delegateWrapper.theme.getColor("primary") : delegateWrapper.theme.getColor("onSurface")
            Layout.fillWidth: true
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.instant
                }
            }
        }

        RowLayout {
            spacing: Tokens.space.tight
            Layout.alignment: Qt.AlignVCenter

            IconImage {
                width: Tokens.icon.tiny
                height: Tokens.icon.tiny
                source: UiIcons.getIcon("system/arrow-clockwise-filled.svg")
                visible: delegateWrapper.isConnecting
                Layout.alignment: Qt.AlignVCenter
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: delegateWrapper.statusColor
                }
                RotationAnimation on rotation {
                    running: Tokens.animated && delegateWrapper.isConnecting
                    from: 0
                    to: 360
                    duration: Tokens.motion.spin
                    loops: Animation.Infinite
                }
            }

            IconImage {
                width: Tokens.icon.tiny
                height: Tokens.icon.tiny
                source: UiIcons.getIcon("actions/dismiss.svg")
                visible: delegateWrapper.isFailed
                Layout.alignment: Qt.AlignVCenter
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: delegateWrapper.statusColor
                }
            }

            UI.Typography {
                theme: delegateWrapper.theme
                text: delegateWrapper.statusText
                variant: "caption"
                font.bold: true
                color: delegateWrapper.statusColor
                visible: delegateWrapper.statusText !== ""
                Layout.alignment: Qt.AlignVCenter
                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.motion.instant
                    }
                }
            }

            IconImage {
                width: Tokens.icon.tiny
                height: Tokens.icon.tiny
                source: UiIcons.getIcon("system/lock-closed.svg")
                visible: !delegateWrapper.netInfo.active && !delegateWrapper.netInfo.saved && !delegateWrapper.isConnecting && !delegateWrapper.isFailed && delegateWrapper.netInfo.security !== ""
                Layout.alignment: Qt.AlignVCenter
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: delegateWrapper.theme.getColor("outline")
                }
            }
        }
    }
}
