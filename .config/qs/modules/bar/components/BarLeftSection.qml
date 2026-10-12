import QtQuick
import QtQuick.Layouts
import "../widgets"
import "../../../core"

RowLayout {
    id: leftSectionRoot

    property var barWindow
    property alias distroButton: distroButton
    property alias mediaChip: mediaChip

    spacing: 8
    Layout.alignment: Qt.AlignVCenter

    // Distro Logo (Launcher Button)
    MouseArea {
        id: distroButton
        Layout.preferredWidth: 32
        Layout.preferredHeight: 30
        Layout.alignment: Qt.AlignVCenter
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: (barWindow && barWindow.dashboardActive)
                ? (barWindow.theme ? barWindow.theme.getColor("secondaryContainer") : "#3d3d4e")
                : (distroButton.containsMouse
                    ? (barWindow && barWindow.theme ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7) : "#2b2b36")
                    : "transparent")
            border.width: (barWindow && barWindow.dashboardActive) ? 1 : 0
            border.color: (barWindow && barWindow.theme) ? Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5) : "#505060"
            Behavior on color { ColorAnimation { duration: 160 } }
        }

        DistroLogo {
            anchors.centerIn: parent
        }

        onClicked: {
            if (typeof root !== "undefined") root.toggleLoaderActive(dashboardLoader);
        }
    }

    // Workspaces (Material chip container)
    Rectangle {
        id: workspacesChip
        implicitHeight: 30
        implicitWidth: workspacesItem.implicitWidth + 14
        radius: 12
        color: "transparent"
        Layout.alignment: Qt.AlignVCenter

        Workspaces {
            id: workspacesItem
            anchors.centerIn: parent
            theme: barWindow ? barWindow.theme : null
        }
    }

    // Media Bar Widget (Material chip, visible when active)
    Rectangle {
        id: mediaChip
        implicitHeight: 30
        implicitWidth: mediaBarItem.implicitWidth + 14
        radius: 12
        color: (barWindow && barWindow.mediaActive)
            ? (barWindow.theme ? barWindow.theme.getColor("secondaryContainer") : "#3d3d4e")
            : (mediaBarItem.containsMouse
                ? (barWindow && barWindow.theme ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7) : "#2b2b36")
                : "transparent")
        border.width: (barWindow && barWindow.mediaActive) ? 1 : 0
        border.color: (barWindow && barWindow.theme) ? Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5) : "#505060"
        Layout.alignment: Qt.AlignVCenter
        visible: mediaBarItem.hasMedia

        Behavior on color { ColorAnimation { duration: 160 } }
        Behavior on border.width { NumberAnimation { duration: 160 } }

        MediaBarWidget {
            id: mediaBarItem
            anchors.centerIn: parent
            theme: barWindow ? barWindow.theme : null
            mediaService: barWindow ? barWindow.mediaService : null
            toggleMedia: barWindow ? barWindow.toggleMedia : null
        }
    }
}
