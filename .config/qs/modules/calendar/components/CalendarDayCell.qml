import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: cellRoot
    Layout.fillWidth: true
    Layout.preferredHeight: 44
    implicitHeight: 44

    property bool isTodayDate: modelData.dayNumber === calWindow.today.getDate() &&
                              modelData.month === calWindow.today.getMonth() &&
                              modelData.year === calWindow.today.getFullYear()

    property bool isSelectedDate: modelData.dayNumber === calWindow.selectedDate.getDate() &&
                                  modelData.month === calWindow.selectedDate.getMonth() &&
                                  modelData.year === calWindow.selectedDate.getFullYear()

    Rectangle {
        id: cellRect
        anchors.centerIn: parent
        width: 42
        height: 42
        radius: height / 2

        scale: cellMouse.pressed ? 0.92 : (cellHover.hovered ? 1.08 : 1.0)
        Behavior on scale { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.spring } }

        color: cellRoot.isTodayDate
            ? calWindow.theme.getColor("primary")
            : (cellRoot.isSelectedDate
                ? Qt.alpha(calWindow.theme.getColor("primaryContainer"), 0.85)
                : (cellHover.hovered
                    ? Qt.alpha(calWindow.theme.getColor("primary"), 0.16)
                    : "transparent"))

        border.width: (cellRoot.isSelectedDate && !cellRoot.isTodayDate) ? 2 : 0
        border.color: calWindow.theme.getColor("primary")

        Behavior on color { ColorAnimation { duration: Design.motion.fast } }
        Behavior on border.width { NumberAnimation { duration: Design.motion.instant } }

        UI.Typography {
            theme: calWindow.theme
            anchors.centerIn: parent
            text: String(modelData.dayNumber)
            variant: "labelLarge"
            font.bold: cellRoot.isTodayDate || cellRoot.isSelectedDate || modelData.isCurrentMonth
            font.pixelSize: Design.typeScale.titleSmall
            color: cellRoot.isTodayDate
                ? calWindow.theme.getColor("onPrimary")
                : (cellRoot.isSelectedDate
                    ? calWindow.theme.getColor("primary")
                    : (modelData.isCurrentMonth
                        ? (cellHover.hovered
                            ? calWindow.theme.getColor("primary")
                            : calWindow.theme.getColor("onSurface"))
                        : Qt.alpha(calWindow.theme.getColor("outline"), 0.5)))

            Behavior on color { ColorAnimation { duration: Design.motion.instant } }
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
