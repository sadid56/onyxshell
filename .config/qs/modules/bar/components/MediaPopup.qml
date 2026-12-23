import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import "../../../components/containers"
import "../../../components/ui" as UI
import "../widgets"
import "../../../design"

LayerWindow {
    id: mediaWindow

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || morphContainer.opacity > 0.01

    property var theme: UiDefaults.theme
    property real targetX: -1
    property var mediaService: null

    readonly property int safeWidth: mediaWindow.width > 0 ? mediaWindow.width : 1920
    readonly property int popupWidth: Tokens.panel.width
    readonly property int popupHeight: Tokens.panel.mediaHeight

    property alias closeTimer: closeTimer

    Timer {
        id: closeTimer
        interval: 180
        running: false
        repeat: false
        onTriggered: {
            mediaWindow.active = false
        }
    }

    onActiveChanged: {
        if (active) {
            closeTimer.stop()
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: mediaWindow.active
        onActivated: mediaWindow.active = false
    }

    MouseArea {
        anchors.fill: parent
        enabled: mediaWindow.active
        onClicked: mediaWindow.active = false
    }

    readonly property int safeHeight: mediaWindow.height > 0 ? mediaWindow.height : (mediaWindow.screen ? mediaWindow.screen.height : 1080)
    readonly property int currentBarHeight: Tokens.preferences?.barHeight ?? Tokens.bar.height
    readonly property int hyprGap: Tokens.space.sm
    readonly property bool isBottomBar: Tokens.preferences?.barPosition === "bottom"
    readonly property int popupTopY: isBottomBar ? Math.max(hyprGap, safeHeight - currentBarHeight - hyprGap - popupHeight) : currentBarHeight + hyprGap

    Rectangle {
        id: morphContainer

        x: targetX > 0 ? Math.max(hyprGap, Math.min(targetX - width / 2, safeWidth - width - hyprGap)) : hyprGap
        anchors.top: mediaWindow.isBottomBar ? undefined : parent.top
        anchors.topMargin: mediaWindow.isBottomBar ? 0 : (mediaWindow.currentBarHeight + mediaWindow.hyprGap)
        anchors.bottom: mediaWindow.isBottomBar ? parent.bottom : undefined
        anchors.bottomMargin: mediaWindow.isBottomBar ? (mediaWindow.currentBarHeight + mediaWindow.hyprGap) : 0

        width: mediaWindow.popupWidth
        height: mediaWindow.popupHeight
        radius: Tokens.radius.panel
        color: mediaWindow.theme.getColor("surface")
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(mediaWindow.theme.getColor("outlineVariant"), 0.3)
        clip: true

        opacity: mediaWindow.active ? 1.0 : 0.0
        scale: mediaWindow.active ? 1.0 : 0.95
        transformOrigin: mediaWindow.isBottomBar ? Item.Bottom : Item.Top

        transform: Translate {
            y: mediaWindow.active ? 0 : (mediaWindow.isBottomBar ? 12 : -12)
            Behavior on y {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.emphasized
                }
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
        Behavior on y {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.emphasized
            }
        }

        layer.enabled: Tokens.shadowsEnabled && mediaWindow.visible
        layer.effect: MultiEffect {
            shadowEnabled: mediaWindow.active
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

        Item {
            anchors.fill: parent
            anchors.margins: Tokens.space.tight

            MediaControls {
                id: mediaControlsWidget
                anchors.fill: parent
                theme: mediaWindow.theme
                mediaService: mediaWindow.mediaService
            }
        }
    }
}
