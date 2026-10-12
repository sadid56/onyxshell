import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: popupWindow

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay

    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusiveZone: 0

    property bool active: false
    visible: active || contentRect.opacity > 0.01

    property var theme
    property real targetX: -1
    property alias closeTimer: closeTimer
    property alias contentRect: contentRect
    property alias contentX: contentRect.x

    property int popupWidth: 380
    property int popupHeight: 420
    property int topOverlap: 0
    property bool flatBottom: false
    property bool slideFromRight: false
    property bool showCorners: false
    property bool showTopCorners: false
    property bool closeOnHoverOutside: true
    property int contentMargin: 16

    readonly property int safeWidth: popupWindow.width > 0 ? popupWindow.width : 1920
    readonly property int currentBarHeight: (typeof root !== "undefined" && root && root.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 36
    readonly property int hyprGap: 8
    readonly property int popupTopY: currentBarHeight + hyprGap

    property real contentRectX: targetX > 0 ? Math.max(hyprGap, Math.min(targetX - popupWidth / 2, safeWidth - popupWidth - hyprGap)) : ((safeWidth - popupWidth) / 2)
    property real contentRectY: popupWindow.active ? popupTopY : (popupTopY - 10)

    default property alias contentData: columnLayout.data

    Timer {
        id: closeTimer
        interval: 180
        running: false
        repeat: false
        onTriggered: {
            popupWindow.active = false;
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
            openGuard.running = true;
            popupWindow.closeTimer.stop();
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: popupWindow.active = false
    }

    Rectangle {
        id: contentRect
        x: popupWindow.contentRectX !== undefined ? popupWindow.contentRectX : 0
        y: popupWindow.contentRectY

        width: popupWindow.popupWidth
        height: popupWindow.popupHeight

        radius: 16
        color: popupWindow.theme ? popupWindow.theme.getColor("surface") : "#1b1111"
        border.width: 1
        border.color: popupWindow.theme ? Qt.alpha(popupWindow.theme.getColor("outlineVariant"), 0.3) : "#404040"
        clip: true

        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }

        opacity: popupWindow.active ? 1.0 : 0.0
        scale: popupWindow.active ? 1.0 : 0.95
        transformOrigin: Item.Top

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: popupWindow.active
            shadowColor: "#60000000"
            shadowBlur: 1.0
            shadowVerticalOffset: 8
        }

        MouseArea {
            id: contentMouseArea
            anchors.fill: parent
            hoverEnabled: true
            onEntered: {
                popupWindow.closeTimer.stop();
            }
            onClicked: {}
        }

        ColumnLayout {
            id: columnLayout
            anchors.fill: parent
            anchors.margins: popupWindow.contentMargin
            spacing: 12
        }
    }
}
