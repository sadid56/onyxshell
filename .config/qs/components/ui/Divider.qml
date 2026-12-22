import QtQuick
import QtQuick.Layouts
import "../../design"

Rectangle {
    id: dividerRoot

    property var theme: rootTheme
    property bool horizontal: false
    property real dividerOpacity: 0.45
    property string customColor: ""

    implicitWidth: horizontal ? 1 : 1
    implicitHeight: horizontal ? 1 : 16

    Layout.preferredWidth: horizontal ? -1 : 1
    Layout.preferredHeight: horizontal ? 1 : 16
    Layout.fillWidth: horizontal
    Layout.alignment: Qt.AlignVCenter
    Layout.leftMargin: Design.space.tight
    Layout.rightMargin: Design.space.tight

    radius: Math.min(width, height) / 2
    color: (customColor && customColor !== "") ? customColor : dividerRoot.theme.getColor("outline")
    opacity: dividerOpacity
}
