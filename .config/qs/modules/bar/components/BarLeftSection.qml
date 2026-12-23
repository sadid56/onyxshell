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

    spacing: Tokens.space.sm
    Layout.alignment: Qt.AlignVCenter

    MouseArea {
        id: distroButton
        Layout.preferredWidth: Tokens.targetSize
        Layout.preferredHeight: Tokens.bar.chip
        Layout.alignment: Qt.AlignVCenter
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true

        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius.control
            color: barWindow.chipColor(barWindow.dashboardActive, distroButton.containsMouse)
            border.width: (barWindow && barWindow.dashboardActive) ? 1 : 0
            border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.fast
                }
            }
        }

        DistroLogo {
            theme: barWindow.theme
            source: barWindow.distroIcon
            anchors.centerIn: parent
        }

        onClicked: leftSectionRoot.barWindow.launcherRequested()
    }

    Rectangle {
        id: workspacesChip
        implicitHeight: Tokens.bar.chip
        implicitWidth: workspacesItem.implicitWidth + Tokens.space.inset
        radius: Tokens.radius.md
        color: "transparent"
        Layout.alignment: Qt.AlignVCenter

        Workspaces {
            id: workspacesItem
            workspaces: barWindow.workspaces
            focusedId: barWindow.focusedWorkspaceId
            onWorkspaceRequested: (id, workspace) => leftSectionRoot.barWindow.workspaceRequested(id, workspace)
            anchors.centerIn: parent
            theme: barWindow ? barWindow.theme : null
        }
    }

    Rectangle {
        id: mediaChip
        implicitHeight: Tokens.bar.chip
        implicitWidth: mediaBarItem.implicitWidth + Tokens.space.inset
        radius: Tokens.radius.md
        color: barWindow.chipColor(barWindow.mediaActive, mediaBarItem.containsMouse)
        border.width: (barWindow && barWindow.mediaActive) ? 1 : 0
        border.color: Qt.alpha(barWindow.theme.getColor("outlineVariant"), 0.5)
        Layout.alignment: Qt.AlignVCenter
        visible: mediaBarItem.hasMedia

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

        MediaBarWidget {
            id: mediaBarItem
            anchors.centerIn: parent
            theme: barWindow ? barWindow.theme : null
            mediaService: barWindow ? barWindow.mediaService : null
            onMediaRequested: leftSectionRoot.barWindow.mediaRequested()
        }
    }
}
