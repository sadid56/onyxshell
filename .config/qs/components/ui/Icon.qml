import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../design"

Item {
    id: iconRoot

    property string icon: ""
    property string source: ""
    property int size: Tokens.icon.md
    property color color: "transparent"
    property var theme: UiDefaults.theme
    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    readonly property string resolvedSource: UiIcons.getIcon(icon !== "" ? icon : source)

    readonly property bool hasColorization: color !== "transparent" && color.a > 0

    IconImage {
        id: img
        anchors.fill: parent
        source: iconRoot.resolvedSource
        asynchronous: true
        layer.enabled: iconRoot.hasColorization
        layer.effect: MultiEffect {
            colorization: 1.0
            colorizationColor: iconRoot.color
        }
    }
}
