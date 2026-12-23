import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../components/ui" as UI
import "../../design"

Item {
    id: card

    required property int index
    required property var modelData
    required property var theme
    required property var app
    required property bool selected
    required property bool ready
    property bool allowMove: false
    property bool showWorkspaceBadge: true
    property bool moveExpanded: false

    readonly property var client: modelData?.top
    readonly property string title: client?.title || app?.name || client?.appId || "Window"
    readonly property string icon: app?.icon || UiIcons.defaultAppIcon

    signal chosen()
    signal hovered()
    signal closeRequested()
    signal moveExpandRequested()
    signal moveCollapseRequested()
    signal moveToWorkspace(int workspaceId)

    Rectangle {
        id: frame
        anchors.fill: parent
        anchors.margins: Tokens.space.sm
        radius: Tokens.radius.panel
        color: card.theme.getColor("surface")
        border.width: card.selected ? Tokens.focusWidth : 1
        border.color: card.theme.getColor(card.selected ? "primary" : (card.modelData?.active ? "secondary" : "outlineVariant"))

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onPositionChanged: card.hovered()
            onClicked: card.chosen()
            Accessible.role: Accessible.Button
            Accessible.name: card.title
            Accessible.onPressAction: card.chosen()
        }

        RowLayout {
            id: header
            z: 2
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Tokens.space.md
            anchors.rightMargin: Tokens.space.xs
            height: Tokens.targetSize + Tokens.space.sm
            spacing: Tokens.space.xs

            IconImage {
                source: card.icon
                asynchronous: true
                Layout.preferredWidth: Tokens.icon.md
                Layout.preferredHeight: Tokens.icon.md
            }

            UI.Typography {
                Layout.fillWidth: true
                theme: card.theme
                variant: "bodyMedium"
                text: card.title
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }

            Rectangle {
                visible: card.showWorkspaceBadge
                height: Tokens.control.tiny
                implicitWidth: Math.max(Tokens.control.small, wsLabel.implicitWidth + Tokens.space.sm)
                radius: height / 2
                color: card.selected
                    ? card.theme.getColor("primary")
                    : card.theme.getColor("secondaryContainer")

                UI.Typography {
                    id: wsLabel
                    anchors.centerIn: parent
                    theme: card.theme
                    variant: "labelSmall"
                    font.bold: true
                    color: card.selected
                        ? card.theme.getColor("onPrimary")
                        : card.theme.getColor("onSecondaryContainer")
                    text: String(card.modelData.workspace)
                    Accessible.name: "Workspace " + text
                }
            }

            WorkspaceMoveSelector {
                visible: card.allowMove
                accessibleName: card.allowMove ? "Move " + card.title + " to another workspace" : ""
                theme: card.theme
                currentWorkspace: card.modelData.workspace
                expanded: card.allowMove && card.moveExpanded
                maxExpandedWidth: Math.max(168, frame.width - Tokens.targetSize - Tokens.space.lg)
                onExpandRequested: card.moveExpandRequested()
                onCollapseRequested: card.moveCollapseRequested()
                onWorkspaceSelected: wsId => card.moveToWorkspace(wsId)
            }

            UI.IconButton {
                theme: card.theme
                icon: "actions/dismiss.svg"
                accessibleName: "Close " + card.title
                onClicked: card.closeRequested()
            }
        }

        UI.WindowPreview {
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: Tokens.space.xs
            anchors.rightMargin: Tokens.space.xs
            anchors.bottomMargin: Tokens.space.xs
            toplevel: card.ready ? card.client : null
            live: card.selected && card.ready
            fallbackIcon: card.icon
            cornerRadius: Tokens.radius.md
            backgroundColor: card.theme.getColor("surfaceVariant")
        }
    }
}
