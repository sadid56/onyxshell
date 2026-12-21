import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI

ColumnLayout {
    id: segRow
    Layout.fillWidth: true
    spacing: 7

    property var theme
    property string icon: ""
    property string title: ""
    property var options: [] // [{ label: "1.0x", value: 1.0 }, ...]
    property var currentValue: null

    signal selected(var value)

    RowLayout {
        Layout.fillWidth: true
        spacing: 7

        UI.Icon {
            visible: segRow.icon !== ""
            size: 15
            icon: segRow.icon
            color: segRow.theme ? segRow.theme.getColor("onSurfaceVariant") : "#c8c5cc"
        }

        UI.Typography {
            Layout.fillWidth: true
            theme: segRow.theme
            text: segRow.title
            variant: "labelMedium"
            colorRole: "onSurfaceVariant"
        }
    }

    // Connected Material 3 pill group
    RowLayout {
        Layout.fillWidth: true
        spacing: 4

        Repeater {
            model: segRow.options

            delegate: Rectangle {
                id: chip
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                readonly property bool isSelected: String(modelData.value) === String(segRow.currentValue)
                readonly property bool isFirst: index === 0
                readonly property bool isLast: index === segRow.options.length - 1
                radius: isSelected ? 17 : 8
                color: isSelected
                    ? (segRow.theme ? segRow.theme.getColor("primary") : "#ffb3b4")
                    : (chipMouse.containsMouse
                        ? (segRow.theme ? Qt.alpha(segRow.theme.getColor("surfaceVariant"), 0.95) : "#3d383c")
                        : (segRow.theme ? Qt.alpha(segRow.theme.getColor("surfaceVariant"), 0.55) : "#2a272b"))

                Behavior on color { ColorAnimation { duration: 140 } }
                Behavior on radius { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                UI.Typography {
                    anchors.centerIn: parent
                    theme: segRow.theme
                    text: modelData.label
                    variant: "labelMedium"
                    font.bold: chip.isSelected
                    color: chip.isSelected
                        ? (segRow.theme ? segRow.theme.getColor("onPrimary") : "#1b1111")
                        : (segRow.theme ? segRow.theme.getColor("onSurface") : "#e5e1e3")
                }

                MouseArea {
                    id: chipMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: segRow.selected(modelData.value)
                }
            }
        }
    }
}
