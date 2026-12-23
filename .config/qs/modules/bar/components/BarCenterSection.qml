import QtQuick
import QtQuick.Layouts
import "../widgets"
import "../../../design"

Item {
    id: centerSectionRoot
    property var barWindow

    height: Tokens.bar.chip
    width: clockTextItem.implicitWidth + Tokens.space.xxl

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radius.md
        color: barWindow.chipColor(barWindow.calendarActive, clockTextItem.containsMouse)
        border.width: (barWindow && barWindow.calendarActive) ? 1 : 0
        border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
        Behavior on color {
            ColorAnimation {
                duration: Tokens.motion.fast
            }
        }
        Behavior on border.width {
            NumberAnimation {
                duration: Tokens.motion.fast
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.emphasized
            }
        }
    }

    Clock {
        id: clockTextItem
        theme: barWindow?.theme ?? UiDefaults.theme
        use24h: barWindow?.clock24h ?? true
        onCalendarRequested: centerSectionRoot.barWindow.calendarRequested()
    }
}
