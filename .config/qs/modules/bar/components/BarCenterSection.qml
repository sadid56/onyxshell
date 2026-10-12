import QtQuick
import QtQuick.Layouts
import "../widgets"

Item {
    id: centerSectionRoot
    property var barWindow

    height: 30
    width: clockTextItem.implicitWidth + 24

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: (barWindow && barWindow.calendarActive)
            ? (barWindow.theme ? barWindow.theme.getColor("secondaryContainer") : "#3d3d4e")
            : (clockTextItem.containsMouse
                ? (barWindow && barWindow.theme ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7) : "#2b2b36")
                : "transparent")
        border.width: (barWindow && barWindow.calendarActive) ? 1 : 0
        border.color: (barWindow && barWindow.theme) ? Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5) : "#505060"
        Behavior on color { ColorAnimation { duration: 160 } }
        Behavior on border.width { NumberAnimation { duration: 160 } }
        Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutQuint } }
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
