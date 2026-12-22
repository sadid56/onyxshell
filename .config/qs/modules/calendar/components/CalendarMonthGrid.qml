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
        Layout.bottomMargin: Design.space.micro
        columns: 7
        columnSpacing: Design.space.micro

        Repeater {
            model: gridRoot.dayNames
            UI.Typography {
                Layout.fillWidth: true
                theme: gridRoot.theme
                text: modelData
                variant: "labelSmall"
                font.bold: true
                colorRole: "onSurfaceVariant"
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    GridLayout {
        id: daysGrid
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: 7
        rowSpacing: Design.space.micro
        columnSpacing: Design.space.micro

        Repeater {
            model: gridRoot.daysList

            CalendarDayCell {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}
