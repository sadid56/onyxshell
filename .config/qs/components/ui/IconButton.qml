import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../design"

Rectangle {
    id: btnRoot

    property var theme: rootTheme
    property string accessibleName: ""
    opacity: enabled ? 1 : Design.disabledOpacity
    property string icon: ""
    property int iconSize: Design.icon.md
    property int buttonSize: Design.targetSize
    property int customRadius: -1
    property alias size: btnRoot.buttonSize
    radius: (customRadius >= 0) ? customRadius : (buttonSize / 2)
    property color iconColor: theme.getColor("onSurface")
    property color hoverIconColor: theme ? theme.getColor("primary") : iconColor
    property color normalBgColor: "transparent"
    property color hoverBgColor: "transparent"
    property bool active: false

    signal clicked()

    implicitWidth: buttonSize
    implicitHeight: buttonSize
    width: buttonSize
    height: buttonSize

    color: (mouseArea.containsMouse || active) ? hoverBgColor : normalBgColor

    ActionArea {
        id: mouseArea
        label: btnRoot.accessibleName || btnRoot.icon
        anchors.fill: parent
        onActivated: btnRoot.clicked()
    }

    readonly property string resolvedSource: shellConfig.getIcon(icon)

    readonly property color currentIconColor: (mouseArea.containsMouse || active) ? hoverIconColor : iconColor

    Icon {
        anchors.centerIn: parent
        size: btnRoot.iconSize
        source: btnRoot.resolvedSource
        color: btnRoot.currentIconColor
        scale: Design.animated && mouseArea.containsMouse ? 1.08 : 1.0
        Behavior on scale { NumberAnimation { duration: Design.motion.instant; easing.type: Design.motion.spring } }
    }
}
