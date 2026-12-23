import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../widgets"
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: rightSectionRoot

    property var barWindow
    property alias netChip: netChip
    property alias statsChip: statsChip
    property alias notifButtonItem: notifButtonItem

    spacing: Tokens.space.sm
    Layout.alignment: Qt.AlignVCenter

    Loader {
        sourceComponent: rightSectionRoot.barWindow.statusIndicators
        visible: item?.hasIndicators ?? false
        Layout.alignment: Qt.AlignVCenter
    }

    Row {
        id: trayRow
        spacing: Tokens.space.tight
        Layout.alignment: Qt.AlignVCenter
        visible: rightSectionRoot.barWindow.trayItems.length > 0

        Repeater {
            model: rightSectionRoot.barWindow.trayItems

            delegate: Item {
                id: singleTrayItem
                width: Tokens.icon.largePlus
                height: Tokens.icon.largePlus

                IconImage {
                    anchors.centerIn: parent
                    width: Tokens.icon.mediumPlus
                    height: Tokens.icon.mediumPlus
                    source: modelData.icon ? UiIcons.getAppIcon(modelData.icon) : ""
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: {
                        var pos = singleTrayItem.mapToItem(null, 0, 0)
                        var pRight = pos.x + singleTrayItem.width
                        rightSectionRoot.barWindow.trayRequested(modelData, pRight)
                    }
                    onExited: {
                        rightSectionRoot.barWindow.trayDismissed()
                    }
                    onClicked: {
                        rightSectionRoot.barWindow.trayDismissed()
                        rightSectionRoot.barWindow.trayActivationRequested(modelData)
                    }
                }
            }
        }
    }

    Rectangle {
        id: netChip
        implicitHeight: Tokens.bar.chip
        implicitWidth: netIndicator.implicitWidth + Tokens.space.inset
        radius: Tokens.radius.md
        color: barWindow.chipColor(barWindow.wifiActive, netMouseArea.containsMouse)
        border.width: (barWindow && barWindow.wifiActive) ? 1 : 0
        border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
        Layout.alignment: Qt.AlignVCenter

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
            onClicked: rightSectionRoot.barWindow.wifiRequested()
        }
    }

    Rectangle {
        id: statsChip
        implicitHeight: Tokens.bar.chip
        implicitWidth: sysStatsItem.implicitWidth + Tokens.space.inset
        radius: Tokens.radius.md
        color: statsMouseArea.containsMouse ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7) : "transparent"
        Layout.alignment: Qt.AlignVCenter

        Behavior on color {
            ColorAnimation {
                duration: Tokens.motion.fast
            }
        }

        SysStatsIndicator {
            id: sysStatsItem
            anchors.centerIn: parent
            theme: barWindow ? barWindow.theme : null
            sysStats: barWindow ? barWindow.sysStats : null
        }

        MouseArea {
            id: statsMouseArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onClicked: rightSectionRoot.barWindow.systemMonitorRequested()
        }
    }

    MouseArea {
        id: notifButtonItem
        Layout.preferredWidth: Tokens.bar.chip
        Layout.preferredHeight: Tokens.bar.chip
        Layout.alignment: Qt.AlignVCenter
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true

        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius.control
            color: barWindow.chipColor(barWindow.notifsActive, notifButtonItem.containsMouse)
            border.width: (barWindow && barWindow.notifsActive) ? 1 : 0
            border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.fast
                }
            }
        }

        onClicked: rightSectionRoot.barWindow.notificationsRequested()

        UI.Icon {
            anchors.centerIn: parent
            size: Tokens.icon.md
            icon: UiIcons.getNotificationIcon(barWindow.dnd, barWindow.notifCount > 0)
            color: (barWindow.notifCount > 0 || notifButtonItem.containsMouse) ? barWindow.theme.getColor("primary") : barWindow.theme.getColor("onSurface")

            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.fast
                }
            }
        }
    }
}
