import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: gridRoot

    property var theme: UiDefaults.theme
    property var calWindow
    property var daysList: []
    property var dayNames: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: Tokens.space.sm

    GridLayout {
        Layout.fillWidth: true
        Layout.bottomMargin: Tokens.space.micro
        columns: 7
        columnSpacing: Tokens.space.micro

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
        rowSpacing: Tokens.space.micro
        columnSpacing: Tokens.space.micro

        Repeater {
            model: gridRoot.daysList

            CalendarDayCell {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}
