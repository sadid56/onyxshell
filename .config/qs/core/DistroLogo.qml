import QtQuick
import QtQuick.Layouts
import "../components/ui" as UI
import "../design"

Item {
    id: distroRoot
    width: Tokens.icon.largePlus
    height: Tokens.icon.largePlus
    Layout.alignment: Qt.AlignVCenter

    property var theme: UiDefaults.theme
    property string source: ""

    UI.Icon {
        anchors.centerIn: parent
        size: Tokens.icon.action
        source: distroRoot.source
        color: distroRoot.theme.getColor("primary")
    }
}
