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
        color: (barWindow && barWindow.calendarActive)
            ? barWindow.theme.getColor("secondaryContainer")
            : (clockTextItem.containsMouse
                ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7)
                : "transparent")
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
