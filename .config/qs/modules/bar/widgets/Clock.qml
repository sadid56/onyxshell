import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI

Item {
    id: clockRoot
    anchors.fill: parent

    readonly property real contentWidth: clockText.implicitWidth
    implicitWidth: clockText.implicitWidth
    implicitHeight: clockText.implicitHeight

    property var theme
    property var toggleCalendar
    property var toggleNotifications: null
    property int notifCount: 0
    property bool hasNotif: false
    property alias containsMouse: clockArea.containsMouse
    readonly property bool use24h: (typeof root !== "undefined" && root && root.settingsService && root.settingsService.clock24h === true)

    function updateTime() {
        var date = new Date();
        var timeStr = date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', hour12: !clockRoot.use24h });
        var day = date.getDate();
        var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
        clockText.text = timeStr + " • " + day + " " + months[date.getMonth()];
    }

    onUse24hChanged: updateTime()

    MouseArea {
        id: clockArea
        width: clockText.implicitWidth
        height: 28
        implicitWidth: clockText.implicitWidth
        implicitHeight: 28
        anchors.centerIn: parent
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        enabled: !clockRoot.hasNotif

        onClicked: {
            if (clockRoot.hasNotif) return;
            if (typeof root !== "undefined") {
                var cX = (typeof statusBar !== "undefined" && statusBar && typeof statusBar.getClockX === "function") ? statusBar.getClockX() : undefined;
                root.toggleLoaderActive(calendarLoader, cX);
            }
        }

        UI.Typography {
            id: clockText
            theme: clockRoot.theme
            variant: "bodyMedium"
            font.bold: true
            colorRole: "onSurface"
            anchors.centerIn: parent
        }
    }

    Timer {
        id: timeTimer
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: clockRoot.updateTime()
    }
}
