import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import "../../../components/ui" as UI
import "../widgets"

PanelWindow {
    id: mediaWindow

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

    readonly property int currentBarHeight: (typeof root !== "undefined" && root && root.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 36
    readonly property int hyprGap: 8
    readonly property int popupTopY: currentBarHeight + hyprGap

    Rectangle {
        id: morphContainer

        x: targetX > 0 ? Math.max(hyprGap, Math.min(targetX - width / 2, safeWidth - width - hyprGap)) : hyprGap
        y: mediaWindow.active ? popupTopY : (popupTopY - 10)

        width: mediaWindow.popupWidth
        height: mediaWindow.popupHeight
        radius: 16
        color: mediaWindow.theme ? mediaWindow.theme.getColor("surface") : "#1e1e2e"
        border.width: 1
        border.color: mediaWindow.theme ? Qt.alpha(mediaWindow.theme.getColor("outlineVariant"), 0.3) : "#404040"
        clip: true

        opacity: mediaWindow.active ? 1.0 : 0.0
        scale: mediaWindow.active ? 1.0 : 0.95
        transformOrigin: Item.Top

        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }

        layer.enabled: true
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
            anchors.margins: 6

            MediaControls {
                id: mediaControlsWidget
                anchors.fill: parent
                theme: mediaWindow.theme
                mediaService: mediaWindow.mediaService
            }
        }
    }
}
