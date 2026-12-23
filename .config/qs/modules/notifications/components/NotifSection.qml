import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: notifSectionRoot
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: Tokens.space.compact

    property var theme: UiDefaults.theme
    property var activeNotifs: []
    property bool dndActive: false
    signal dndRequested(bool enabled)
    signal clearRequested()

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
            spacing: Tokens.space.sm
            visible: parent.height >= 72

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: Tokens.list.settingRow
                height: Tokens.list.settingRow
                radius: height / 2
                color: Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.45)

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.lg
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
        Layout.preferredHeight: Tokens.control.field
        Layout.minimumHeight: Tokens.control.field
        Layout.maximumHeight: Tokens.control.field
        spacing: Tokens.space.tight

        // Left pill: DND toggle
        Rectangle {
            Layout.preferredWidth: Tokens.list.settingRow
            Layout.fillHeight: true
            radius: Tokens.radius.card
            color: notifSectionRoot.dndActive
                ? notifSectionRoot.theme.getColor("primary")
                : (dndMouse.containsMouse
                    ? Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.85)
                    : Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.50))

            Behavior on color { ColorAnimation { duration: Tokens.motion.fast } }

            UI.Icon {
                anchors.centerIn: parent
                size: Tokens.icon.md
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
                onClicked: notifSectionRoot.dndRequested(!notifSectionRoot.dndActive)
            }
        }

        // Center pill: notification count
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Tokens.radius.md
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
            Layout.preferredWidth: Tokens.list.settingRow
            Layout.fillHeight: true
            radius: Tokens.radius.card
            opacity: notifSectionRoot.activeNotifs.length > 0 ? 1.0 : 0.45
            color: clearMouse.containsMouse && notifSectionRoot.activeNotifs.length > 0
                ? Qt.alpha(notifSectionRoot.theme.getColor("error"), 0.22)
                : Qt.alpha(notifSectionRoot.theme.getColor("surfaceVariant"), 0.50)

            Behavior on color { ColorAnimation { duration: Tokens.motion.fast } }

            UI.Icon {
                anchors.centerIn: parent
                size: Tokens.icon.md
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
                onClicked: notifSectionRoot.clearRequested()
            }
        }
    }
}
