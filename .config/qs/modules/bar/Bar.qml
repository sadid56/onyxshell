import QtQuick
import QtQuick.Layouts
import "../../components/containers"
import "./widgets"
import "./components"
import "../../design"

LayerWindow {
    id: barWindow
    fillScreen: false
    exclusionPolicy: "normal"
    property bool isBottom: false
    anchors {
        top: !barWindow.isBottom
        bottom: barWindow.isBottom
        left: true
        right: true
    }
    implicitHeight: Math.max(Tokens.bar.minWindowHeight, barHeight + barCornerRadius)

    property bool userHidden: false
    property bool isFullscreen: false
    visible: !barWindow.isFullscreen && !barWindow.userHidden

    margins {
        top: 0
        bottom: 0
        left: 0
        right: 0
    }
    exclusiveZone: visible ? barHeight : 0

    property var theme: UiDefaults.theme
    property var sysStats
    property var mediaService
    property var workspaces: []
    property int focusedWorkspaceId: 1
    property var trayItems: []
    property string distroIcon: ""
    signal workspaceRequested(int workspaceId, var workspace)
    signal trayActivationRequested(var item)

    property Component statusIndicators
    property bool dnd: false
    property bool clock24h: true
    signal launcherRequested
    signal notificationsRequested
    signal calendarRequested
    signal wifiRequested
    signal mediaRequested
    signal systemMonitorRequested
    signal trayRequested(var item, real centerX)
    signal trayDismissed
    signal showNotification(var notification)
    property int notifCount: 0

    property bool wifiActive: false
    property bool notifsActive: false
    property bool calendarActive: false
    property bool mediaActive: false
    property bool dashboardActive: false

    property int barHeight: Tokens.bar.height
    property int barCornerRadius: Tokens.radius.base
    readonly property color barSurfaceColor: barWindow.theme.getColor("surface")
    readonly property real rightIslandBaseWidth: Tokens.bar.rightIsland

    function chipColor(active, hovered) {
        if (active)
            return barWindow.theme.getColor("secondaryContainer")
        if (hovered)
            return Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7)
        return "transparent"
    }

    function getClockX() {
        return barWindow.width / 2
    }

    function getDistroX() {
        if (leftSection && leftSection.distroButton) {
            var p = leftSection.distroButton.mapToItem(null, 0, 0)
            return p.x + leftSection.distroButton.width / 2
        }
        return 32
    }

    function getMediaX() {
        if (leftSection && leftSection.mediaChip && leftSection.mediaChip.visible) {
            var p = leftSection.mediaChip.mapToItem(null, 0, 0)
            return p.x + leftSection.mediaChip.width / 2
        }
        return 120
    }

    function getWifiX() {
        if (rightSection && rightSection.netChip) {
            var p = rightSection.netChip.mapToItem(null, 0, 0)
            return p.x + rightSection.netChip.width / 2
        }
        return barWindow.width - 200
    }

    function getNotifX() {
        if (rightSection && rightSection.notifButtonItem) {
            var p = rightSection.notifButtonItem.mapToItem(null, 0, 0)
            return p.x + rightSection.notifButtonItem.width / 2
        }
        return barWindow.width - 32
    }

    function getPowerX() {
        return barWindow.width - 32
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
                anchors.leftMargin: Tokens.space.sm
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
                anchors.rightMargin: Tokens.space.sm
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
