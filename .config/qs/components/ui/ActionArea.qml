import QtQuick
import "../../design"

MouseArea {
    id: action

    required property string label
    property color highlight: UiDefaults.theme.getColor("primary")
    property real corner: parent?.radius ?? Tokens.radius.sm
    signal activated

    activeFocusOnTab: enabled && visible
    hoverEnabled: true
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: if (enabled) activated()

    onClicked: activated()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            event.accepted = true
            if (!event.isAutoRepeat)
                activated()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: action.corner
        color: action.pressed ? Qt.alpha(action.highlight, 0.20) : action.containsMouse ? Qt.alpha(action.highlight, 0.08) : "transparent"
        border.width: action.activeFocus ? Tokens.focusWidth : 0
        border.color: action.highlight

        Behavior on color {
            ColorAnimation {
                duration: Tokens.motion.instant
            }
        }
    }
}
