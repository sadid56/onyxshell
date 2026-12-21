import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../../components/ui" as UI
import "../../../design"

Rectangle {
    id: thumbItem
    readonly property bool isSelected: index === altTabWindow.selectedIndex
    width: 260
    height: 200
    radius: Design.radius.card
    color: isSelected
           ? altTabWindow.theme.getColor("surfaceVariant")
           : altTabWindow.theme.getColor("surface")
    border.width: isSelected ? 2 : 1
    border.color: isSelected
                  ? altTabWindow.theme.getColor("primary")
                  : altTabWindow.theme.getColor("outlineVariant")

    Behavior on border.color { ColorAnimation { duration: Design.motion.fast } }
    Behavior on color { ColorAnimation { duration: Design.motion.fast } }

    Item {
        anchors.fill: parent
        anchors.margins: Design.space.xs
        clip: true

        UI.WindowPreview {
            anchors.fill: parent
            toplevel: altTabWindow.active ? modelData?.top : null
            live: altTabWindow.active
            cornerRadius: Design.radius.control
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
