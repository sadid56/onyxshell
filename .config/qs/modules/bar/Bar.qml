import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "./widgets"
import "./components"

PanelWindow {
    id: barWindow
    anchors { top: true; left: true; right: true }
    implicitHeight: Math.max(56, barHeight + barCornerRadius)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay

    readonly property bool isFullscreen: (Hyprland.focusedWorkspace && Boolean(Hyprland.focusedWorkspace.hasfullscreen || Hyprland.focusedWorkspace.hasFullscreen))
    visible: !barWindow.isFullscreen

    margins { top: 0; left: 0; right: 0 }
    exclusiveZone: isFullscreen ? 0 : barHeight

    property var theme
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

    property int barHeight: (typeof root !== "undefined" && root && root.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 40
    property int barCornerRadius: (typeof root !== "undefined" && root && root.settingsService && root.settingsService.cornerRadius !== undefined) ? root.settingsService.cornerRadius : ((typeof root !== "undefined" && root && root.shellConfig) ? root.shellConfig.cornerRadius : 16)
    readonly property color barSurfaceColor: barWindow.theme ? barWindow.theme.getColor("surface") : "#1e1e2e"
    readonly property real rightIslandBaseWidth: 230

    function showNotification(notif) {
        if (!notif) return;
        if (typeof root !== "undefined" && root.toastNotificationPopup) {
            root.toastNotificationPopup.showNotification(notif);
        }
    }

    function getClockX() { return barWindow.width / 2; }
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
    function getPowerX() { return barWindow.width - 32; }

    Item {
        anchors.fill: parent

        // 1. Flat Full-Width Main Bar Surface
        Rectangle {
            id: mainBarSurface
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: barWindow.barHeight
            color: barWindow.barSurfaceColor

            // Left Section (Distro, Workspaces, Media)
            BarLeftSection {
                id: leftSection
                barWindow: barWindow
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
            }

            // Center Section (Clock & Inline Notifications)
            BarCenterSection {
                id: centerSection
                barWindow: barWindow
                anchors.centerIn: parent
            }

            // Right Section (Tray, Network, SysStats, Notif Button)
            BarRightSection {
                id: rightSection
                barWindow: barWindow
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // 2. Rounded Screen Canvas Corners on Bottom-Left and Bottom-Right
        Corner {
            id: leftScreenCorner
            anchors.top: mainBarSurface.bottom
            anchors.left: parent.left
            alignRight: false
            alignBottom: false
            color: barWindow.barSurfaceColor
            cornerRadius: barWindow.barCornerRadius
        }

        Corner {
            id: rightScreenCorner
            anchors.top: mainBarSurface.bottom
            anchors.right: parent.right
            alignRight: true
            alignBottom: false
            color: barWindow.barSurfaceColor
            cornerRadius: barWindow.barCornerRadius
        }
    }
}
