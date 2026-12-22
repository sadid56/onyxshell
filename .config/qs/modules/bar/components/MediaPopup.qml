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

    property var theme: rootTheme
    property real targetX: -1
    property var mediaService: typeof root !== "undefined" ? root.mediaService : null

    readonly property int safeWidth: mediaWindow.width > 0 ? mediaWindow.width : 1920
    readonly property int popupWidth: 380
    readonly property int popupHeight: 136

    property alias closeTimer: closeTimer

    Timer {
        id: closeTimer
        interval: 180
        running: false
        repeat: false
        onTriggered: {
            mediaWindow.active = false;
        }
    }

    onActiveChanged: {
        if (active) {
            closeTimer.stop();
            if (mediaWindow.mediaService && typeof mediaWindow.mediaService.refresh === "function") {
                mediaWindow.mediaService.refresh();
            }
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
    readonly property int currentBarHeight: (root?.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 36
    readonly property int hyprGap: 8
    readonly property bool isBottomBar: root?.settingsService?.barPosition === "bottom"
    readonly property int popupTopY: isBottomBar
        ? Math.max(hyprGap, safeHeight - currentBarHeight - hyprGap - popupHeight)
        : currentBarHeight + hyprGap

    Rectangle {
        id: morphContainer

        x: targetX > 0 ? Math.max(hyprGap, Math.min(targetX - width / 2, safeWidth - width - hyprGap)) : hyprGap
        anchors.top: mediaWindow.isBottomBar ? undefined : parent.top
        anchors.topMargin: mediaWindow.isBottomBar ? 0 : (mediaWindow.currentBarHeight + mediaWindow.hyprGap)
        anchors.bottom: mediaWindow.isBottomBar ? parent.bottom : undefined
        anchors.bottomMargin: mediaWindow.isBottomBar ? (mediaWindow.currentBarHeight + mediaWindow.hyprGap) : 0

        width: mediaWindow.popupWidth
        height: mediaWindow.popupHeight
        radius: Design.radius.panel
        color: mediaWindow.theme.getColor("surface")
        border.width: 1
        border.color: Qt.alpha(mediaWindow.theme.getColor("outlineVariant"), 0.3)
        clip: true

        opacity: mediaWindow.active ? 1.0 : 0.0
        scale: mediaWindow.active ? 1.0 : 0.95
        transformOrigin: mediaWindow.isBottomBar ? Item.Bottom : Item.Top

        transform: Translate {
            y: mediaWindow.active ? 0 : (mediaWindow.isBottomBar ? 12 : -12)
            Behavior on y { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }
        }

        Behavior on opacity { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.standard } }
        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }
        Behavior on y { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }

        layer.enabled: Design.shadowsEnabled && mediaWindow.visible
        layer.effect: MultiEffect {
            shadowEnabled: mediaWindow.active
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

        Item {
            anchors.fill: parent
            anchors.margins: Design.space.tight

            MediaControls {
                id: mediaControlsWidget
                anchors.fill: parent
                theme: mediaWindow.theme
                mediaService: mediaWindow.mediaService
            }
        }
    }
}
