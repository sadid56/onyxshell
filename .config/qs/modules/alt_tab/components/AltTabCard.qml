import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../../components/ui" as UI

Rectangle {
    id: thumbItem
    readonly property bool isSelected: index === altTabWindow.selectedIndex
    width: 260
    height: 200
    radius: 14
    color: isSelected
           ? altTabWindow.theme.getColor("surfaceVariant")
           : altTabWindow.theme.getColor("surface")
    border.width: isSelected ? 2 : 1
    border.color: isSelected
                  ? altTabWindow.theme.getColor("primary")
                  : altTabWindow.theme.getColor("outlineVariant")

    Behavior on border.color { ColorAnimation { duration: 150 } }
    Behavior on color { ColorAnimation { duration: 150 } }

    Item {
        anchors.fill: parent
        anchors.margins: 4
        clip: true

        UI.WindowPreview {
            anchors.fill: parent
            address: modelData ? (modelData.address || "") : ""
            live: altTabWindow.active
            cornerRadius: 10
            fallbackIcon: {
                if (!modelData) return "";
                var cfg = shellConfig;
                return cfg ? ("file://" + cfg.defaultAppIcon) : "";
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onClicked: {
            altTabWindow.selectedIndex = index;
            altTabWindow.selectAndClose();
        }
    }
}
