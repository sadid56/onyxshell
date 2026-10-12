import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import "../widgets"
import "../../../components/ui" as UI

RowLayout {
    id: rightSectionRoot

    property var barWindow
    property alias netChip: netChip
    property alias statsChip: statsChip
    property alias notifButtonItem: notifButtonItem

    spacing: 8
    Layout.alignment: Qt.AlignVCenter

    // System Tray Icons
    Row {
        id: trayRow
        spacing: 6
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

    // Network Indicator (Material chip)
    Rectangle {
        id: netChip
        implicitHeight: 30
        implicitWidth: netIndicator.implicitWidth + 14
        radius: 12
        color: (barWindow && barWindow.wifiActive)
            ? (barWindow.theme ? barWindow.theme.getColor("secondaryContainer") : "#3d3d4e")
            : (netMouseArea.containsMouse
                ? (barWindow && barWindow.theme ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7) : "#2b2b36")
                : "transparent")
        border.width: (barWindow && barWindow.wifiActive) ? 1 : 0
        border.color: (barWindow && barWindow.theme) ? Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5) : "#505060"
        Layout.alignment: Qt.AlignVCenter

        Behavior on color { ColorAnimation { duration: 160 } }
        Behavior on border.width { NumberAnimation { duration: 160 } }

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

    // System Stats (RAM, Swap, CPU, Battery) (Material chip)
    Rectangle {
        id: statsChip
        implicitHeight: 30
        implicitWidth: sysStatsItem.implicitWidth + 14
        radius: 12
        color: statsMouseArea.containsMouse
            ? (barWindow && barWindow.theme ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7) : "#2b2b36")
            : "transparent"
        Layout.alignment: Qt.AlignVCenter

        Behavior on color { ColorAnimation { duration: 160 } }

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
                Quickshell.execDetached(["kitty", "--class", "sysmon-float", "-e", "htop"]);
            }
        }
    }

    // Notification Bell Button
    MouseArea {
        id: notifButtonItem
        Layout.preferredWidth: 30
        Layout.preferredHeight: 30
        Layout.alignment: Qt.AlignVCenter
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: (barWindow && barWindow.notifsActive)
                ? (barWindow.theme ? barWindow.theme.getColor("secondaryContainer") : "#3d3d4e")
                : (notifButtonItem.containsMouse
                    ? (barWindow && barWindow.theme ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7) : "#2b2b36")
                    : "transparent")
            border.width: (barWindow && barWindow.notifsActive) ? 1 : 0
            border.color: (barWindow && barWindow.theme) ? Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5) : "#505060"
            Behavior on color { ColorAnimation { duration: 160 } }
        }

        onClicked: {
            if (typeof root !== "undefined" && root.toggleLoaderActive && typeof notifsLoader !== "undefined" && barWindow) {
                root.toggleLoaderActive(notifsLoader, barWindow.getNotifX());
            }
        }

        UI.Icon {
            anchors.centerIn: parent
            size: 16
            icon: {
                var cfg = ((typeof shellConfig !== "undefined" && shellConfig) ? shellConfig : (typeof root !== "undefined" ? root.shellConfig : null));
                if (cfg && cfg.getNotificationIcon) {
                    return cfg.getNotificationIcon((typeof root !== "undefined" && root.dndEnabled), (barWindow ? barWindow.notifCount : 0) > 0);
                }
                return "system/notification.svg";
            }
            color: (barWindow && barWindow.notifCount > 0)
                ? ((barWindow && barWindow.theme) ? barWindow.theme.getColor("primary") : "#ffb3b4")
                : (notifButtonItem.containsMouse
                    ? ((barWindow && barWindow.theme) ? barWindow.theme.getColor("primary") : "#ffb3b4")
                    : ((barWindow && barWindow.theme) ? barWindow.theme.getColor("onSurface") : "#FFFFFF"))

            Behavior on color { ColorAnimation { duration: 140 } }
        }
    }
}
