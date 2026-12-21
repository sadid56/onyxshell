import QtQuick
import QtQuick.Layouts
import "../components/ui" as UI

Item {
    id: distroRoot
    width: 22
    height: 22
    Layout.alignment: Qt.AlignVCenter

    property var theme: rootTheme
    property string distroId: shellConfig.currentDistro

    UI.Icon {
        anchors.centerIn: parent
        size: 18
        source: shellConfig.getDistroIcon(distroRoot.distroId)
        color: distroRoot.theme.getColor("primary")
    }
}
