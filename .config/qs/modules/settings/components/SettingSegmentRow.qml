import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI

Rectangle {
    id: segRow
    Layout.fillWidth: true
    implicitHeight: col.implicitHeight + 24
    radius: 14
    color: theme ? Qt.alpha(theme.getColor("surfaceVariant"), 0.45) : "#2a2525"
    border.width: 1
    border.color: theme ? Qt.alpha(theme.getColor("outlineVariant"), 0.25) : "#403838"

    property var theme
    property string icon: ""
    property string title: ""
    property var options: [] // [{ label: "1.0x", value: 1.0 }, ...]
    property var currentValue: null

    signal selected(var value)

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            UI.Icon {
                visible: segRow.icon !== ""
                size: 16
                icon: segRow.icon
                color: segRow.theme ? segRow.theme.getColor("primary") : "#ffb3b4"
            }

            UI.Typography {
                Layout.fillWidth: true
                theme: segRow.theme
                text: segRow.title
                variant: "bodyMedium"
                font.bold: true
                colorRole: "onSurface"
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: segRow.options

                delegate: Rectangle {
                    id: chip
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: 10
                    readonly property bool isSelected: String(modelData.value) === String(segRow.currentValue)
                    color: isSelected
                        ? (segRow.theme ? segRow.theme.getColor("primary") : "#ffb3b4")
                        : (chipMouse.containsMouse
                            ? (segRow.theme ? Qt.alpha(segRow.theme.getColor("surfaceVariant"), 0.95) : "#423a3a")
                            : (segRow.theme ? Qt.alpha(segRow.theme.getColor("surface"), 0.65) : "#1d1a1a"))
                    border.width: isSelected ? 0 : 1
                    border.color: segRow.theme ? Qt.alpha(segRow.theme.getColor("outlineVariant"), 0.35) : "#403838"

                    Behavior on color { ColorAnimation { duration: 140 } }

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
}
