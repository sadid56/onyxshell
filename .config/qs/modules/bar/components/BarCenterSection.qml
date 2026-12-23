import QtQuick
import QtQuick.Layouts
import "../widgets"
import "../../../design"

Item {
    id: centerSectionRoot
    property var barWindow

    height: 30
    width: clockTextItem.implicitWidth + 24

    Rectangle {
        anchors.fill: parent
        radius: Design.radius.md
        color: barWindow.chipColor(barWindow.calendarActive, clockTextItem.containsMouse)
        border.width: (barWindow && barWindow.calendarActive) ? 1 : 0
        border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
        Behavior on color { ColorAnimation { duration: Design.motion.fast } }
        Behavior on border.width { NumberAnimation { duration: Design.motion.fast } }
        Behavior on width { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }
    }

    Clock {
        id: clockTextItem
        anchors.centerIn: parent
        theme: barWindow ? barWindow.theme : null
        toggleCalendar: barWindow ? barWindow.toggleCalendar : null
        toggleNotifications: barWindow ? barWindow.toggleNotifications : null
        notifCount: barWindow ? barWindow.notifCount : 0
        hasNotif: false
        visible: true
    }
}
