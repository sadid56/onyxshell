import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import "../../components/containers"
import "./widgets"
import "./components"
import "../../design"

LayerWindow {
    id: barWindow
    fillScreen: false
    exclusionPolicy: "normal"
    readonly property bool isBottom: (root?.settingsService && root.settingsService.barPosition === "bottom")
    anchors { top: !barWindow.isBottom; bottom: barWindow.isBottom; left: true; right: true }
    implicitHeight: Math.max(56, barHeight + barCornerRadius)

    property bool userHidden: false
    readonly property bool isFullscreen: (Hyprland.focusedWorkspace && Boolean(Hyprland.focusedWorkspace.hasfullscreen || Hyprland.focusedWorkspace.hasFullscreen))
    visible: !barWindow.isFullscreen && !barWindow.userHidden

    margins { top: 0; bottom: 0; left: 0; right: 0 }
    exclusiveZone: visible ? barHeight : 0

    property var theme: rootTheme
    property var sysStats
    property var mediaService
    property var popupManager: null

    property var toggleLauncher
    property var toggleNotifications
    property var toggleCalendar
    property var toggleWifi
    property var toggleMedia
    property int notifCount: 0

    readonly property bool wifiActive: Boolean(popupManager && popupManager.wifiLoader && popupManager.wifiLoader.isPopupActive)
    readonly property bool notifsActive: Boolean(popupManager && popupManager.notifsLoader && popupManager.notifsLoader.isPopupActive)
    readonly property bool calendarActive: Boolean(popupManager && popupManager.calendarLoader && popupManager.calendarLoader.isPopupActive)
    readonly property bool mediaActive: Boolean(popupManager && popupManager.mediaLoader && popupManager.mediaLoader.isPopupActive)
    readonly property bool dashboardActive: Boolean(popupManager && popupManager.dashboardLoader && popupManager.dashboardLoader.isPopupActive)

    property int barHeight: (root?.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 40
    property int barCornerRadius: (root?.settingsService && root.settingsService.cornerRadius !== undefined) ? root.settingsService.cornerRadius : ((root?.shellConfig) ? root.shellConfig.cornerRadius : 16)
    readonly property color barSurfaceColor: barWindow.theme.getColor("surface")
    readonly property real rightIslandBaseWidth: 230

    function showNotification(notif) {
        if (!notif) return;
        if (root?.toastNotificationPopup) {
            root.toastNotificationPopup.showNotification(notif);
        }
    }

    function getClockX() {
        return barWindow.width / 2;
    }

    function getDistroX() {
        if (leftSection && leftSection.distroButton) {
            var p = leftSection.distroButton.mapToItem(null, 0, 0);
            return p.x + leftSection.distroButton.width / 2;
        }
        return 32;
    }

    function getMediaX() {
        if (leftSection && leftSection.mediaChip && leftSection.mediaChip.visible) {
            var p = leftSection.mediaChip.mapToItem(null, 0, 0);
            return p.x + leftSection.mediaChip.width / 2;
        }
        return 120;
    }

    function getWifiX() {
        if (rightSection && rightSection.netChip) {
            var p = rightSection.netChip.mapToItem(null, 0, 0);
            return p.x + rightSection.netChip.width / 2;
        }
        return barWindow.width - 200;
    }

    function getNotifX() {
        if (rightSection && rightSection.notifButtonItem) {
            var p = rightSection.notifButtonItem.mapToItem(null, 0, 0);
            return p.x + rightSection.notifButtonItem.width / 2;
        }
        return barWindow.width - 32;
    }

    function getPowerX() {
        return barWindow.width - 32;
    }

    Item {
        anchors.fill: parent

        Rectangle {
            id: mainBarSurface
            y: barWindow.isBottom ? (parent.height - height) : 0
            anchors.left: parent.left
            anchors.right: parent.right
            height: barWindow.barHeight
            color: barWindow.barSurfaceColor

            BarLeftSection {
                id: leftSection
                barWindow: barWindow
                anchors.left: parent.left
                anchors.leftMargin: Design.space.sm
                anchors.verticalCenter: parent.verticalCenter
            }

            BarCenterSection {
                id: centerSection
                barWindow: barWindow
                anchors.centerIn: parent
            }

            BarRightSection {
                id: rightSection
                barWindow: barWindow
                anchors.right: parent.right
                anchors.rightMargin: Design.space.sm
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Corner {
            id: leftScreenCorner
            y: barWindow.isBottom ? (mainBarSurface.y - height) : (mainBarSurface.y + mainBarSurface.height)
            anchors.left: parent.left
            alignRight: false
            alignBottom: barWindow.isBottom
            color: barWindow.barSurfaceColor
            cornerRadius: barWindow.barCornerRadius
        }

        Corner {
            id: rightScreenCorner
            y: barWindow.isBottom ? (mainBarSurface.y - height) : (mainBarSurface.y + mainBarSurface.height)
            anchors.right: parent.right
            alignRight: true
            alignBottom: barWindow.isBottom
            color: barWindow.barSurfaceColor
            cornerRadius: barWindow.barCornerRadius
        }
    }
}
