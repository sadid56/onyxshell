import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland

Item {
    id: windowPreviewRoot

    property var toplevel: null
    property bool live: true
    property string fallbackIcon: ""
    property real cornerRadius: 0
    property color backgroundColor: "transparent"

    ClippingRectangle {
        id: bgContainer
        anchors.fill: parent
        radius: windowPreviewRoot.cornerRadius
        color: windowPreviewRoot.backgroundColor

        ScreencopyView {
            id: screencopy
            anchors.fill: parent
            captureSource: windowPreviewRoot.visible ? windowPreviewRoot.toplevel : null
            live: windowPreviewRoot.live && windowPreviewRoot.visible && (captureSource !== null)
            visible: captureSource !== null
        }

        Item {
            anchors.centerIn: parent
            width: Math.min(48, Math.min(parent.width * 0.4, parent.height * 0.4))
            height: width
            visible: !screencopy.hasContent && windowPreviewRoot.fallbackIcon !== ""
            opacity: 0.25

            IconImage {
                anchors.fill: parent
                source: shellConfig.getIcon(windowPreviewRoot.fallbackIcon || shellConfig.defaultAppIcon)
            }
        }
    }
}
