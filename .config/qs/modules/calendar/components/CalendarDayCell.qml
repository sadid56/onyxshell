import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: cellRoot
    Layout.fillWidth: true
    Layout.preferredHeight: Tokens.calendar.row
    implicitHeight: Tokens.calendar.row

    function matchesDate(date) {
        return modelData.dayNumber === date.getDate()
            && modelData.month === date.getMonth()
            && modelData.year === date.getFullYear();
    }

    readonly property bool isTodayDate: matchesDate(calWindow.today)
    readonly property bool isSelectedDate: matchesDate(calWindow.selectedDate)

    Rectangle {
        id: cellRect
        anchors.centerIn: parent
        width: Tokens.calendar.day
        height: Tokens.calendar.day
        radius: height / 2

        scale: cellMouse.pressed ? 0.93 : 1.0

        color: {
            if (cellRoot.isSelectedDate)
                return calWindow.theme.getColor("primary");
            if (!cellHover.hovered)
                return "transparent";
            if (cellRoot.isTodayDate)
                return Qt.alpha(calWindow.theme.getColor("primary"), 0.18);
            return calWindow.theme.getColor("surfaceVariant");
        }

        border.width: (cellRoot.isTodayDate && !cellRoot.isSelectedDate) ? 1.5 : 0
        border.color: calWindow.theme.getColor("primary")

        UI.Typography {
            theme: calWindow.theme
            anchors.centerIn: parent
            text: String(modelData.dayNumber)
            variant: "labelLarge"
            font.bold: cellRoot.isSelectedDate || cellRoot.isTodayDate
            font.pixelSize: Tokens.typeScale.bodyMedium
            color: {
                if (cellRoot.isSelectedDate)
                    return calWindow.theme.getColor("onPrimary");
                if (cellRoot.isTodayDate)
                    return calWindow.theme.getColor("primary");
                if (modelData.isCurrentMonth)
                    return calWindow.theme.getColor("onSurface");
                return Qt.alpha(calWindow.theme.getColor("onSurfaceVariant"), 0.42);
            }
        }
    }

    HoverHandler {
        id: cellHover
        cursorShape: Qt.PointingHandCursor
    }

    MouseArea {
        id: cellMouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: calWindow.selectDate(modelData)
    }
}
