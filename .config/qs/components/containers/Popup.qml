import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../design"

LayerWindow {
    id: popupWindow

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || contentRect.opacity > 0.01

    property var theme: UiDefaults.theme
    property real targetX: -1
    property alias closeTimer: closeTimer
    property alias contentRect: contentRect
    property alias contentX: contentRect.x

    property int popupWidth: Tokens.panel.width
    property int popupHeight: Tokens.panel.height
    property int topOverlap: 0
    property bool flatBottom: false
    property bool slideFromRight: false
    property bool showCorners: false
    property bool showTopCorners: false
    property bool closeOnHoverOutside: true
    property int contentMargin: Tokens.space.lg

    readonly property int safeWidth: popupWindow.width > 0 ? popupWindow.width : (popupWindow.screen ? popupWindow.screen.width : 1920)
    readonly property int safeHeight: popupWindow.height > 0 ? popupWindow.height : (popupWindow.screen ? popupWindow.screen.height : 1080)
    property int currentBarHeight: Tokens.preferences?.barHeight ?? Tokens.bar.height
    readonly property int hyprGap: Tokens.space.sm
    readonly property int fittedWidth: Math.max(1, Math.min(popupWidth, safeWidth - 2 * hyprGap))
    readonly property int fittedHeight: Math.max(1, Math.min(popupHeight, safeHeight - currentBarHeight - 2 * hyprGap))
    property bool isBottomBar: Tokens.preferences?.barPosition === "bottom"
    readonly property int popupTopY: isBottomBar ? Math.max(hyprGap, safeHeight - currentBarHeight - hyprGap - fittedHeight) : currentBarHeight + hyprGap

    property real contentRectX: targetX > 0 ? Math.max(hyprGap, Math.min(targetX - fittedWidth / 2, safeWidth - fittedWidth - hyprGap)) : ((safeWidth - fittedWidth) / 2)
    property real contentRectY: popupWindow.active ? popupTopY : (isBottomBar ? (popupTopY + 10) : (popupTopY - 10))

    default property alias contentData: columnLayout.data

    Timer {
        id: closeTimer
        interval: 180
        running: false
        repeat: false
        onTriggered: {
            popupWindow.active = false
        }
    }

    Timer {
        id: openGuard
        interval: 150
        running: false
        repeat: false
    }

    onActiveChanged: {
        if (active) {
            openGuard.running = true
            popupWindow.closeTimer.stop()
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: popupWindow.active = false
    }

    Rectangle {
        id: contentRect
        x: popupWindow.contentRectX !== undefined ? popupWindow.contentRectX : 0
        anchors.top: popupWindow.isBottomBar ? undefined : parent.top
        anchors.topMargin: popupWindow.isBottomBar ? 0 : (popupWindow.currentBarHeight + popupWindow.hyprGap)
        anchors.bottom: popupWindow.isBottomBar ? parent.bottom : undefined
        anchors.bottomMargin: popupWindow.isBottomBar ? (popupWindow.currentBarHeight + popupWindow.hyprGap) : 0

        width: popupWindow.fittedWidth
        height: popupWindow.fittedHeight

        radius: Tokens.radius.panel
        color: popupWindow.theme.getColor("surface")
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(popupWindow.theme.getColor("outlineVariant"), 0.3)
        clip: true

        transform: Translate {
            y: popupWindow.active ? 0 : (popupWindow.isBottomBar ? 12 : -12)
            Behavior on y {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.emphasized
                }
            }
        }

        Behavior on height {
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
        Behavior on scale {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.emphasized
            }
        }

        opacity: popupWindow.active ? 1.0 : 0.0
        scale: popupWindow.active ? 1.0 : 0.95
        transformOrigin: popupWindow.isBottomBar ? Item.Bottom : Item.Top

        layer.enabled: Tokens.shadowsEnabled && (popupWindow.active || contentRect.opacity > 0.01)
        layer.effect: MultiEffect {
            shadowEnabled: popupWindow.active
            shadowColor: Qt.alpha(popupWindow.theme.getColor("shadow"), 0.38)
            shadowBlur: 1.0
            shadowVerticalOffset: Tokens.space.sm
        }

        MouseArea {
            id: contentMouseArea
            anchors.fill: parent
            hoverEnabled: true
            onEntered: {
                popupWindow.closeTimer.stop()
            }
            onClicked: {}
        }

        ColumnLayout {
            id: columnLayout
            anchors.fill: parent
            anchors.margins: popupWindow.contentMargin
            spacing: Tokens.space.md
        }
    }
}
