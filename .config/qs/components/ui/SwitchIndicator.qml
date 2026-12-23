import QtQuick
import "../../design"

Rectangle {
    id: track
    property var theme: UiDefaults.theme
    property bool checked: false

    implicitWidth: Tokens.control.switchWidth
    implicitHeight: Tokens.control.switchHeight
    radius: height / 2
    color: checked ? theme.getColor("primary") : "transparent"
    border.width: checked ? 0 : Tokens.control.switchBorder
    border.color: Qt.alpha(theme.getColor("outline"), 0.75)
    Behavior on color {
        ColorAnimation {
            duration: Tokens.motion.fast
        }
    }

    Rectangle {
        width: track.checked ? Tokens.control.switchOn : Tokens.control.switchOff
        height: width
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        readonly property real inset: (parent.height - height) / 2
        x: track.checked ? parent.width - width - inset : inset
        color: track.theme.getColor(track.checked ? "onPrimary" : "outline")
        
        Behavior on x {
            NumberAnimation {
                duration: Tokens.motion.fast
                easing.type: Tokens.motion.enter
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: Tokens.motion.fast
                easing.type: Tokens.motion.enter
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: Tokens.motion.fast
            }
        }
    }
}
