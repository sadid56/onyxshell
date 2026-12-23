import QtQuick
import QtQuick.Layouts
import "../../design"

Rectangle {
    id: btnRoot

    property var theme: UiDefaults.theme
    property string accessibleName: ""
    opacity: enabled ? 1 : Tokens.disabledOpacity
    property string icon: ""
    property int iconSize: Tokens.icon.md
    property int buttonSize: Tokens.targetSize
    property int customRadius: -1
    property alias size: btnRoot.buttonSize
    radius: (customRadius >= 0) ? customRadius : (buttonSize / 2)
    property color iconColor: theme.getColor("onSurface")
    property color hoverIconColor: theme ? theme.getColor("primary") : iconColor
    property color normalBgColor: "transparent"
    property color hoverBgColor: "transparent"
    property bool active: false

    signal clicked

    implicitWidth: buttonSize
    implicitHeight: buttonSize
    width: buttonSize
    height: buttonSize

    color: (mouseArea.containsMouse || active) ? hoverBgColor : normalBgColor

    ActionArea {
        id: mouseArea
        highlight: btnRoot.theme.getColor("primary")
        label: btnRoot.accessibleName || btnRoot.icon
        anchors.fill: parent
        onActivated: btnRoot.clicked()
    }

    readonly property color currentIconColor: (mouseArea.containsMouse || active) ? hoverIconColor : iconColor

    Icon {
        anchors.centerIn: parent
        size: btnRoot.iconSize
        source: btnRoot.icon
        color: btnRoot.currentIconColor
        scale: Tokens.animated && mouseArea.containsMouse ? 1.08 : 1.0
        Behavior on scale {
            NumberAnimation {
                duration: Tokens.motion.instant
                easing.type: Tokens.motion.spring
            }
        }
    }
}
