import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import "../widgets"
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: rightSectionRoot

    property var barWindow
    property alias netChip: netChip
    property alias statsChip: statsChip
    property alias notifButtonItem: notifButtonItem

    spacing: Design.space.sm
    Layout.alignment: Qt.AlignVCenter

    BarStatusIndicators {
        barWindow: rightSectionRoot.barWindow
    }

    Row {
        id: trayRow
        spacing: Design.space.tight
        Layout.alignment: Qt.AlignVCenter
        visible: SystemTray.items.values.length > 0

        Repeater {
            model: SystemTray.items.values

            delegate: Item {
                id: singleTrayItem
                width: 22
                height: 22

                IconImage {
                    anchors.centerIn: parent
                    width: 17
                    height: 17
                    source: {
                        var ic = modelData.icon || "";
                        if (!ic) return "";
                        if (ic.startsWith("/") || ic.startsWith("file://") || ic.startsWith("image://") || ic.startsWith("qrc:/")) return ic;
                        return "image://icon/" + ic;
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: {
                        var pos = singleTrayItem.mapToItem(null, 0, 0);
                        var pRight = pos.x + singleTrayItem.width;
                        if (typeof root !== "undefined") root.showTrayMenu(modelData, pRight);
                    }
                    onExited: {
                        if (typeof root !== "undefined") root.hideTrayMenu();
                    }
                    onClicked: {
                        if (typeof root !== "undefined") root.hideTrayMenu();
                        if (modelData && modelData.activate) modelData.activate();
                    }
                }
            }
        }
    }

    Rectangle {
        id: netChip
        implicitHeight: 30
        implicitWidth: netIndicator.implicitWidth + 14
        radius: Design.radius.md
        color: (barWindow && barWindow.wifiActive)
            ? barWindow.theme.getColor("secondaryContainer")
            : (netMouseArea.containsMouse
                ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7)
                : "transparent")
        border.width: (barWindow && barWindow.wifiActive) ? 1 : 0
        border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
        Layout.alignment: Qt.AlignVCenter

        Behavior on color { ColorAnimation { duration: Design.motion.fast } }
        Behavior on border.width { NumberAnimation { duration: Design.motion.fast } }

        NetworkIndicator {
            id: netIndicator
            anchors.centerIn: parent
            theme: barWindow ? barWindow.theme : null
            sysStats: barWindow ? barWindow.sysStats : null
        }

        MouseArea {
            id: netMouseArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onClicked: {
                if (typeof root !== "undefined" && barWindow) {
                    root.toggleLoaderActive(wifiLoader, barWindow.getWifiX());
                }
            }
        }
    }

    Rectangle {
        id: statsChip
        implicitHeight: 30
        implicitWidth: sysStatsItem.implicitWidth + 14
        radius: Design.radius.md
        color: statsMouseArea.containsMouse
            ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7)
            : "transparent"
        Layout.alignment: Qt.AlignVCenter

        Behavior on color { ColorAnimation { duration: Design.motion.fast } }

        SysStatsIndicator {
            id: sysStatsItem
            anchors.centerIn: parent
            theme: barWindow ? barWindow.theme : null
            sysStats: barWindow ? barWindow.sysStats : null
            toggleNotifications: barWindow ? barWindow.toggleNotifications : null
            toggleWifi: barWindow ? barWindow.toggleWifi : null
            notifCount: barWindow ? barWindow.notifCount : 0
        }

        MouseArea {
            id: statsMouseArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onClicked: {
                Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/scripts/terminal.sh", "--class", "sysmon-float", "-e", "htop"]);
            }
        }
    }

    MouseArea {
        id: notifButtonItem
        Layout.preferredWidth: 30
        Layout.preferredHeight: 30
        Layout.alignment: Qt.AlignVCenter
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true

        Rectangle {
            anchors.fill: parent
            radius: Design.radius.control
            color: (barWindow && barWindow.notifsActive)
                ? barWindow.theme.getColor("secondaryContainer")
                : (notifButtonItem.containsMouse
                    ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7)
                    : "transparent")
            border.width: (barWindow && barWindow.notifsActive) ? 1 : 0
            border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
            Behavior on color { ColorAnimation { duration: Design.motion.fast } }
        }

        onClicked: {
            if (root?.toggleLoaderActive && typeof notifsLoader !== "undefined" && barWindow) {
                root.toggleLoaderActive(notifsLoader, barWindow.getNotifX());
            }
        }

        UI.Icon {
            anchors.centerIn: parent
            size: Design.icon.md
            icon: {
                var cfg = shellConfig;
                if (cfg && cfg.getNotificationIcon) {
                    var dnd = Boolean(root?.shellState ? root.shellState.effectiveDnd : root?.dndEnabled);
                    return cfg.getNotificationIcon(dnd, (barWindow ? barWindow.notifCount : 0) > 0);
                }
                return "notifications/bell.svg";
            }
            color: (barWindow && barWindow.notifCount > 0)
                ? ((barWindow && barWindow.theme) ? barWindow.theme.getColor("primary") : "#ffb3b4")
                : (notifButtonItem.containsMouse
                    ? ((barWindow && barWindow.theme) ? barWindow.theme.getColor("primary") : "#ffb3b4")
                    : ((barWindow && barWindow.theme) ? barWindow.theme.getColor("onSurface") : "#FFFFFF"))

            Behavior on color { ColorAnimation { duration: Design.motion.fast } }
        }
    }
}
