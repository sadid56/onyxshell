import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: cellRoot
    Layout.fillWidth: true
    Layout.preferredHeight: 46
    implicitHeight: 46

    readonly property bool isTodayDate: modelData.dayNumber === calWindow.today.getDate() &&
                                        modelData.month === calWindow.today.getMonth() &&
                                        modelData.year === calWindow.today.getFullYear()

    readonly property bool isSelectedDate: modelData.dayNumber === calWindow.selectedDate.getDate() &&
                                           modelData.month === calWindow.selectedDate.getMonth() &&
                                           modelData.year === calWindow.selectedDate.getFullYear()

    Rectangle {
        id: cellRect
        anchors.centerIn: parent
        width: 44
        height: 44
        radius: height / 2

        scale: cellMouse.pressed ? 0.93 : 1.0

        color: cellRoot.isSelectedDate
            ? calWindow.theme.getColor("primary")
            : (cellHover.hovered
                ? (cellRoot.isTodayDate
                    ? Qt.alpha(calWindow.theme.getColor("primary"), 0.18)
                    : calWindow.theme.getColor("surfaceVariant"))
                : "transparent")

        border.width: (cellRoot.isTodayDate && !cellRoot.isSelectedDate) ? 1.5 : 0
        border.color: calWindow.theme.getColor("primary")

        UI.Typography {
            theme: calWindow.theme
            anchors.centerIn: parent
            text: String(modelData.dayNumber)
            variant: "labelLarge"
            font.bold: cellRoot.isSelectedDate || cellRoot.isTodayDate
            font.pixelSize: Design.typeScale.bodyMedium
            color: cellRoot.isSelectedDate
                ? calWindow.theme.getColor("onPrimary")
                : (cellRoot.isTodayDate
                    ? calWindow.theme.getColor("primary")
                    : (modelData.isCurrentMonth
                        ? calWindow.theme.getColor("onSurface")
                        : Qt.alpha(calWindow.theme.getColor("onSurfaceVariant"), 0.42)))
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
