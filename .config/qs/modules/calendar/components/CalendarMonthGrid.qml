import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: gridRoot

    property var theme: rootTheme
    property var calWindow
    property var daysList: []
    property var dayNames: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: Design.space.sm

    GridLayout {
        Layout.fillWidth: true
        columns: 7
        columnSpacing: Design.space.tight

        Repeater {
            model: gridRoot.dayNames
            UI.Typography {
                Layout.fillWidth: true
                theme: gridRoot.theme
                text: modelData
                variant: "labelSmall"
                font.bold: true
                colorRole: "outline"
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    GridLayout {
        id: daysGrid
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: 7
        rowSpacing: Design.space.xs
        columnSpacing: Design.space.xs

        Repeater {
            model: gridRoot.daysList

            CalendarDayCell {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}
