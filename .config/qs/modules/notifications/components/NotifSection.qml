import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../components/ui" as UI

ColumnLayout {
    id: notifSectionRoot
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: 10

    property var theme
    readonly property var activeNotifs: (typeof notifWindow !== "undefined" && notifWindow.activeNotifs)
        ? notifWindow.activeNotifs
        : ((typeof root !== "undefined" && root.activeNotifs) ? root.activeNotifs : [])
    readonly property bool dndActive: (typeof root !== "undefined" && root && root.settingsService)
        ? root.settingsService.dndEnabled
        : false

    // Empty state placeholder
    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: notifSectionRoot.activeNotifs.length === 0
        spacing: 8
        Layout.topMargin: 28
        Layout.bottomMargin: 12

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            width: 44
            height: 44
            radius: 22
            color: notifSectionRoot.theme ? Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.45) : "#2d2424"

            UI.Icon {
                anchors.centerIn: parent
                size: 20
                icon: notifSectionRoot.dndActive ? "notifications/bell-off.svg" : "notifications/bell.svg"
                color: notifSectionRoot.theme ? notifSectionRoot.theme.getColor("onSurfaceVariant") : "#c5c5d8"
            }
        }

        UI.Typography {
            theme: notifSectionRoot.theme
            text: notifSectionRoot.dndActive ? "Do Not Disturb" : "Nothing"
            variant: "labelMedium"
            font.bold: true
            colorRole: "onSurfaceVariant"
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
        }

        Item { Layout.fillHeight: true }
    }

    NotifList {
        id: appNotifsList
        theme: notifSectionRoot.theme
        activeNotifsModel: notifSectionRoot.activeNotifs
        visible: notifSectionRoot.activeNotifs.length > 0
    }

    // end-4 inspired bottom 3-pill status & action bar
    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: 36
        spacing: 5

        // Left pill: DND toggle
        Rectangle {
            Layout.preferredWidth: 44
            Layout.fillHeight: true
            radius: 14
            color: notifSectionRoot.dndActive
                ? (notifSectionRoot.theme ? notifSectionRoot.theme.getColor("primary") : "#ffb3b4")
                : (dndMouse.containsMouse
                    ? (notifSectionRoot.theme ? Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.85) : "#3d383c")
                    : (notifSectionRoot.theme ? Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.50) : "#2a272b"))

            Behavior on color { ColorAnimation { duration: 130 } }

            UI.Icon {
                anchors.centerIn: parent
                size: 16
                icon: notifSectionRoot.dndActive ? "notifications/bell-off.svg" : "notifications/bell.svg"
                color: notifSectionRoot.dndActive
                    ? (notifSectionRoot.theme ? notifSectionRoot.theme.getColor("onPrimary") : "#1b1111")
                    : (notifSectionRoot.theme ? notifSectionRoot.theme.getColor("onSurfaceVariant") : "#c8c5cc")
            }

            MouseArea {
                id: dndMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (typeof root !== "undefined" && root && root.settingsService) {
                        root.settingsService.dndEnabled = !root.settingsService.dndEnabled;
                        root.settingsService.saveSettings(false);
                    }
                }
            }
        }

        // Center pill: notification count
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 12
            color: notifSectionRoot.theme ? Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.50) : "#2a272b"

            UI.Typography {
                anchors.centerIn: parent
                theme: notifSectionRoot.theme
                text: {
                    var n = notifSectionRoot.activeNotifs.length;
                    if (n === 0) return "No notifications";
                    return n === 1 ? "1 notification" : (n + " notifications");
                }
                variant: "labelMedium"
                font.bold: true
                colorRole: "onSurface"
            }
        }

        // Right pill: Clear all
        Rectangle {
            Layout.preferredWidth: 44
            Layout.fillHeight: true
            radius: 14
            opacity: notifSectionRoot.activeNotifs.length > 0 ? 1.0 : 0.45
            color: clearMouse.containsMouse && notifSectionRoot.activeNotifs.length > 0
                ? (notifSectionRoot.theme ? Qt.alpha(notifSectionRoot.theme.getColor("error"), 0.22) : "#4a2525")
                : (notifSectionRoot.theme ? Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.50) : "#2a272b")

            Behavior on color { ColorAnimation { duration: 130 } }

            UI.Icon {
                anchors.centerIn: parent
                size: 16
                icon: "system/trash.svg"
                color: clearMouse.containsMouse && notifSectionRoot.activeNotifs.length > 0
                    ? (notifSectionRoot.theme ? notifSectionRoot.theme.getColor("error") : "#ffb4ab")
                    : (notifSectionRoot.theme ? notifSectionRoot.theme.getColor("onSurfaceVariant") : "#c8c5cc")
            }

            MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                enabled: notifSectionRoot.activeNotifs.length > 0
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (typeof root !== "undefined" && typeof root.clearAllNotifications === "function") {
                        root.clearAllNotifications();
                    }
                }
            }
        }
    }
}
