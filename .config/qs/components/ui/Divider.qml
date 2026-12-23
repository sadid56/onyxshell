import QtQuick
import QtQuick.Layouts
import "../../design"

Rectangle {
    id: dividerRoot

    property var theme: UiDefaults.theme
    property bool horizontal: false
    property real dividerOpacity: 0.45
    property string customColor: ""

    implicitWidth: Tokens.space.hairline
    implicitHeight: horizontal ? Tokens.space.hairline : Tokens.space.lg

    Layout.preferredWidth: horizontal ? -1 : Tokens.space.hairline
    Layout.preferredHeight: horizontal ? Tokens.space.hairline : Tokens.space.lg
    Layout.fillWidth: horizontal
    Layout.alignment: Qt.AlignVCenter
    Layout.leftMargin: Tokens.space.tight
    Layout.rightMargin: Tokens.space.tight

    radius: Math.min(width, height) / 2
    color: (customColor && customColor !== "") ? customColor : dividerRoot.theme.getColor("outline")
    opacity: dividerOpacity
}
