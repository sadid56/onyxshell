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
    readonly property var client: modelData?.top
    readonly property string title: client?.title || app?.name || client?.appId || "Window"
    readonly property string icon: app?.icon || shellConfig.getIcon(shellConfig.defaultAppIcon)
    signal chosen()
    signal hovered()

    Rectangle {
        anchors.fill: parent
        anchors.margins: Design.space.sm
        radius: Design.radius.panel
        color: card.theme.getColor("surface")
        border.width: card.selected ? Design.focusWidth : 1
        border.color: card.theme.getColor(card.selected ? "primary" : "outlineVariant")
        Behavior on border.color { ColorAnimation { duration: Design.motion.instant } }

        RowLayout {
            id: header
            z: 1
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Design.space.md
            anchors.rightMargin: Design.space.xs
            height: Design.targetSize + Design.space.sm
            spacing: Design.space.sm

            IconImage {
                source: card.icon
                asynchronous: true
                Layout.preferredWidth: Design.icon.md
                Layout.preferredHeight: Design.icon.md
            }

            UI.Typography {
                Layout.fillWidth: true
                theme: card.theme
                variant: "bodyMedium"
                text: card.title
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }

            UI.Typography {
                theme: card.theme
                variant: "labelMedium"
                colorRole: "onSurfaceVariant"
                text: String(card.modelData.workspace)
                Accessible.name: "Workspace " + text
            }

            UI.IconButton {
                theme: card.theme
                icon: "actions/dismiss.svg"
                accessibleName: "Close " + card.title
                onClicked: card.client?.close()
            }
        }

        UI.WindowPreview {
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: Design.space.xs
            anchors.rightMargin: Design.space.xs
            anchors.bottomMargin: Design.space.xs
            toplevel: card.ready ? card.client : null
            live: card.selected && card.ready
            fallbackIcon: card.icon
            cornerRadius: Design.radius.md
            backgroundColor: card.theme.getColor("surfaceVariant")
        }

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
    }
}
