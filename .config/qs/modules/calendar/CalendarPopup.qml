import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../components/containers"
import "../../components/ui" as UI
import "./components"
import "../../design"

Popup {
    id: calWindow

    popupWidth: Tokens.panel.wide
    popupHeight: Tokens.panel.calendarHeight
    contentMargin: Tokens.space.lg

    property date today: new Date()
    property date selectedDate: new Date()
    property int displayedMonth: today.getMonth()
    property int displayedYear: today.getFullYear()
    readonly property bool isTodaySelected: (selectedDate.getDate() === today.getDate() && selectedDate.getMonth() === today.getMonth() && selectedDate.getFullYear() === today.getFullYear())

    property var monthNames: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    property var dayFullNames: ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    property var dayNames: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

    property var daysList: []
    property int slideDir: 1

    function getDaysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate()
    }

    function getStartDayOfWeek(year, month) {
        var day = new Date(year, month, 1).getDay()
        return day === 0 ? 6 : day - 1
    }

    function generateDaysFor(year, month) {
        var list = []
        var daysInPrevMonth = getDaysInMonth(year, month - 1)
        var daysInCurrentMonth = getDaysInMonth(year, month)
        var startDay = getStartDayOfWeek(year, month)

        var prevMonth = month === 0 ? 11 : month - 1
        var prevYear = month === 0 ? year - 1 : year
        var nextMonth = month === 11 ? 0 : month + 1
        var nextYear = month === 11 ? year + 1 : year

        for (var i = startDay - 1; i >= 0; i--) {
            var dayNumPrev = daysInPrevMonth - i
            list.push({
                dayNumber: dayNumPrev,
                month: prevMonth,
                year: prevYear,
                isCurrentMonth: false
            })
        }

        for (var j = 1; j <= daysInCurrentMonth; j++) {
            list.push({
                dayNumber: j,
                month: month,
                year: year,
                isCurrentMonth: true
            })
        }

        var remaining = 42 - list.length
        for (var k = 1; k <= remaining; k++) {
            list.push({
                dayNumber: k,
                month: nextMonth,
                year: nextYear,
                isCurrentMonth: false
            })
        }
        return list
    }

    function navigateMonth(direction) {
        slideDir = direction
        var nextMonth = displayedMonth + direction
        var nextYear = displayedYear

        if (nextMonth > 11) {
            nextMonth = 0
            nextYear++
        } else if (nextMonth < 0) {
            nextMonth = 11
            nextYear--
        }

        displayedMonth = nextMonth
        displayedYear = nextYear
        daysList = generateDaysFor(displayedYear, displayedMonth)
        monthSlideAnim.restart()
    }

    function selectDate(item) {
        selectedDate = new Date(item.year, item.month, item.dayNumber)
        if (item.month !== displayedMonth || item.year !== displayedYear) {
            var dir = (item.year > displayedYear || (item.year === displayedYear && item.month > displayedMonth)) ? 1 : -1
            displayedMonth = item.month
            displayedYear = item.year
            daysList = generateDaysFor(displayedYear, displayedMonth)
            slideDir = dir
            monthSlideAnim.restart()
        }
    }

    function jumpToToday() {
        today = new Date()
        selectedDate = new Date()
        var dir = (today.getFullYear() > displayedYear || (today.getFullYear() === displayedYear && today.getMonth() > displayedMonth)) ? 1 : -1
        var changed = (displayedMonth !== today.getMonth() || displayedYear !== today.getFullYear())
        displayedMonth = today.getMonth()
        displayedYear = today.getFullYear()
        daysList = generateDaysFor(displayedYear, displayedMonth)
        if (changed) {
            slideDir = dir
            monthSlideAnim.restart()
        }
    }

    onActiveChanged: {
        if (active) {
            today = new Date()
            selectedDate = new Date()
            displayedMonth = today.getMonth()
            displayedYear = today.getFullYear()
            daysList = generateDaysFor(displayedYear, displayedMonth)
            gridTranslate.x = 0
            gridContainer.opacity = 1.0
            gridContainer.scale = 1.0
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: calWindow.active
        onActivated: calWindow.active = false
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: Tokens.calendar.row
        Layout.leftMargin: Tokens.space.xs
        Layout.rightMargin: Tokens.space.xs

        ColumnLayout {
            anchors.left: parent.left
            anchors.right: headerActions.left
            anchors.rightMargin: Tokens.space.sm
            anchors.verticalCenter: parent.verticalCenter
            spacing: Tokens.space.hairline

            UI.Typography {
                id: selectedFullDateText
                Layout.fillWidth: true
                theme: calWindow.theme
                text: calWindow.monthNames[calWindow.displayedMonth] + " " + calWindow.displayedYear
                variant: "titleMedium"
                font.bold: true
                font.pixelSize: Tokens.typeScale.titleMedium
                colorRole: "onSurface"
                elide: Text.ElideRight
            }

            UI.Typography {
                Layout.fillWidth: true
                theme: calWindow.theme
                text: calWindow.dayFullNames[calWindow.selectedDate.getDay()] + ", " + calWindow.selectedDate.getDate() + " " + calWindow.monthNames[calWindow.selectedDate.getMonth()]
                variant: "bodySmall"
                font.bold: calWindow.isTodaySelected
                colorRole: calWindow.isTodaySelected ? "primary" : "onSurfaceVariant"
                elide: Text.ElideRight
            }
        }

        Row {
            id: headerActions
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Tokens.space.sm

            // Quick "Today" tonal pill (shown when viewing another month or date)
            Rectangle {
                visible: !calWindow.isTodaySelected || calWindow.displayedMonth !== calWindow.today.getMonth() || calWindow.displayedYear !== calWindow.today.getFullYear()
                anchors.verticalCenter: parent.verticalCenter
                width: todayLabel.implicitWidth + Tokens.space.xxl
                height: Tokens.control.field
                radius: height / 2
                color: todayMouse.containsMouse ? calWindow.theme.getColor("primary") : calWindow.theme.getColor("primaryContainer")

                UI.Typography {
                    id: todayLabel
                    anchors.centerIn: parent
                    theme: calWindow.theme
                    text: "Today"
                    variant: "labelMedium"
                    font.bold: true
                    color: todayMouse.containsMouse ? calWindow.theme.getColor("onPrimary") : calWindow.theme.getColor("onPrimaryContainer")
                }

                UI.ActionArea {
                    id: todayMouse
                    label: "Jump to today"
                    anchors.fill: parent
                    onActivated: calWindow.jumpToToday()
                }
            }

            // Tonal grouped prev/next pill (locked to far right)
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: navRow.implicitWidth + 8
                height: Tokens.control.input
                radius: height / 2
                color: Qt.alpha(calWindow.theme.getColor("surfaceVariant"), 0.55)

                RowLayout {
                    id: navRow
                    anchors.centerIn: parent
                    spacing: Tokens.space.xs

                    UI.IconButton {
                        theme: calWindow.theme
                        icon: "actions/chevron-left.svg"
                        accessibleName: "Previous month"
                        size: Tokens.control.standard
                        iconSize: Tokens.icon.md
                        radius: height / 2
                        onClicked: calWindow.navigateMonth(-1)
                    }

                    UI.IconButton {
                        theme: calWindow.theme
                        icon: "actions/chevron-right.svg"
                        accessibleName: "Next month"
                        size: Tokens.control.standard
                        iconSize: Tokens.icon.md
                        radius: height / 2
                        onClicked: calWindow.navigateMonth(1)
                    }
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: Tokens.radius.card
        color: Qt.alpha(calWindow.theme.getColor("surfaceVariant"), 0.24)
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(calWindow.theme.getColor("outlineVariant"), 0.22)
        clip: true

        Item {
            id: gridViewport
            anchors.fill: parent
            anchors.margins: Tokens.space.sm
            clip: true

            ParallelAnimation {
                id: monthSlideAnim
                NumberAnimation {
                    target: gridTranslate
                    property: "x"
                    from: calWindow.slideDir * 56
                    to: 0
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.enter
                }
                NumberAnimation {
                    target: gridContainer
                    property: "opacity"
                    from: 0.2
                    to: 1.0
                    duration: Tokens.motion.fast
                    easing.type: Tokens.motion.standard
                }
            }

            CalendarMonthGrid {
                id: gridContainer
                anchors.fill: parent
                theme: calWindow.theme
                calWindow: calWindow
                daysList: calWindow.daysList
                dayNames: calWindow.dayNames
                transform: Translate {
                    id: gridTranslate
                    x: 0
                }
            }
        }
    }
}
