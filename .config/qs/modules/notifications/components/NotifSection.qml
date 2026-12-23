import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: notifSectionRoot
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: Design.space.compact

    property var theme: rootTheme
    readonly property var activeNotifs: (typeof notifWindow !== "undefined" && notifWindow.activeNotifs)
        ? notifWindow.activeNotifs
        : ((root?.activeNotifs) ? root.activeNotifs : [])
    readonly property bool dndActive: (root?.settingsService)
        ? root.settingsService.dndEnabled
        : false

    // Empty state placeholder
    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 0
        visible: notifSectionRoot.activeNotifs.length === 0
        clip: true

        ColumnLayout {
            anchors.centerIn: parent
            width: parent.width
            spacing: Design.space.sm
            visible: parent.height >= 72

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: 44
                height: 44
                radius: height / 2
                color: Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.45)

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.lg
                    icon: notifSectionRoot.dndActive ? "notifications/bell-off.svg" : "notifications/bell.svg"
                    color: notifSectionRoot.theme.getColor("onSurfaceVariant")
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
        }
    }

    NotifList {
        id: appNotifsList
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 0
        theme: notifSectionRoot.theme
        activeNotifsModel: notifSectionRoot.activeNotifs
        visible: notifSectionRoot.activeNotifs.length > 0
    }

    // end-4 inspired bottom 3-pill status & action bar
    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: false
        Layout.preferredHeight: 36
        Layout.minimumHeight: 36
        Layout.maximumHeight: 36
        spacing: Design.space.tight

        // Left pill: DND toggle
        Rectangle {
            Layout.preferredWidth: 44
            Layout.fillHeight: true
            radius: Design.radius.card
            color: notifSectionRoot.dndActive
                ? notifSectionRoot.theme.getColor("primary")
                : (dndMouse.containsMouse
                    ? Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.85)
                    : Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.50))

            Behavior on color { ColorAnimation { duration: Design.motion.fast } }

            UI.Icon {
                anchors.centerIn: parent
                size: Design.icon.md
                icon: notifSectionRoot.dndActive ? "notifications/bell-off.svg" : "notifications/bell.svg"
                color: notifSectionRoot.dndActive
                    ? notifSectionRoot.theme.getColor("onPrimary")
                    : notifSectionRoot.theme.getColor("onSurfaceVariant")
            }

            MouseArea {
                id: dndMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root?.settingsService) {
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
            radius: Design.radius.md
            color: Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.50)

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
            radius: Design.radius.card
            opacity: notifSectionRoot.activeNotifs.length > 0 ? 1.0 : 0.45
            color: clearMouse.containsMouse && notifSectionRoot.activeNotifs.length > 0
                ? Qt.alpha(notifSectionRoot.theme.getColor("error"), 0.22)
                : Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.50)

            Behavior on color { ColorAnimation { duration: Design.motion.fast } }

            UI.Icon {
                anchors.centerIn: parent
                size: Design.icon.md
                icon: "system/trash.svg"
                color: clearMouse.containsMouse && notifSectionRoot.activeNotifs.length > 0
                    ? notifSectionRoot.theme.getColor("error")
                    : notifSectionRoot.theme.getColor("onSurfaceVariant")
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
