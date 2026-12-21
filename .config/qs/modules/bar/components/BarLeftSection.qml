import QtQuick
import QtQuick.Layouts
import "../widgets"
import "../../../core"
import "../../../design"

RowLayout {
    id: leftSectionRoot

    property var barWindow
    property alias distroButton: distroButton
    property alias mediaChip: mediaChip

    spacing: Design.space.sm
    Layout.alignment: Qt.AlignVCenter

    MouseArea {
        id: distroButton
        Layout.preferredWidth: 32
        Layout.preferredHeight: 30
        Layout.alignment: Qt.AlignVCenter
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true

        Rectangle {
            anchors.fill: parent
            radius: Design.radius.control
            color: (barWindow && barWindow.dashboardActive)
                ? barWindow.theme.getColor("secondaryContainer")
                : (distroButton.containsMouse
                    ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7)
                    : "transparent")
            border.width: (barWindow && barWindow.dashboardActive) ? 1 : 0
            border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
            Behavior on color { ColorAnimation { duration: Design.motion.fast } }
        }

        DistroLogo {
            anchors.centerIn: parent
        }

        onClicked: {
            if (typeof root !== "undefined") root.toggleLoaderActive(dashboardLoader);
        }
    }

    Rectangle {
        id: workspacesChip
        implicitHeight: 30
        implicitWidth: workspacesItem.implicitWidth + 14
        radius: Design.radius.md
        color: "transparent"
        Layout.alignment: Qt.AlignVCenter

        Workspaces {
            id: workspacesItem
            anchors.centerIn: parent
            theme: barWindow ? barWindow.theme : null
        }
    }

    Rectangle {
        id: mediaChip
        implicitHeight: 30
        implicitWidth: mediaBarItem.implicitWidth + 14
        radius: Design.radius.md
        color: (barWindow && barWindow.mediaActive)
            ? barWindow.theme.getColor("secondaryContainer")
            : (mediaBarItem.containsMouse
                ? Qt.alpha(barWindow.theme.getColor("surfaceVariant"), 0.7)
                : "transparent")
        border.width: (barWindow && barWindow.mediaActive) ? 1 : 0
        border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
        Layout.alignment: Qt.AlignVCenter
        visible: mediaBarItem.hasMedia

        Behavior on color { ColorAnimation { duration: Design.motion.fast } }
        Behavior on border.width { NumberAnimation { duration: Design.motion.fast } }

        MediaBarWidget {
            id: mediaBarItem
            anchors.centerIn: parent
            theme: barWindow ? barWindow.theme : null
            mediaService: barWindow ? barWindow.mediaService : null
            toggleMedia: barWindow ? barWindow.toggleMedia : null
        }
    }
}
