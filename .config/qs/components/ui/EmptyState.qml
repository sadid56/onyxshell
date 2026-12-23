import QtQuick
import QtQuick.Layouts
import "../../design"

ColumnLayout {
    id: emptyStateRoot
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: Tokens.space.md
    Layout.topMargin: Tokens.space.xl
    Layout.bottomMargin: Tokens.space.xxl

    property var theme: UiDefaults.theme
    property string icon: ""
    property string defaultIcon: "actions/search.svg"
    property string title: ""
    property string subtitle: ""
    property string searchQuery: ""

    Rectangle {
        width: Tokens.icon.preview
        height: Tokens.icon.preview
        radius: height / 2
        color: emptyStateRoot.theme.getColor("surfaceVariant")
        Layout.alignment: Qt.AlignHCenter

        Icon {
            anchors.centerIn: parent
            size: Tokens.icon.xl
            icon: emptyStateRoot.icon !== "" ? emptyStateRoot.icon : emptyStateRoot.defaultIcon
            color: emptyStateRoot.theme.getColor("primary")
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Tokens.space.xs

        Typography {
            theme: emptyStateRoot.theme
            text: emptyStateRoot.title !== ""
                ? emptyStateRoot.title
                : (emptyStateRoot.searchQuery === "" ? "No items found" : "No matching items found")
            variant: "bodyMedium"
            font.bold: true
            colorRole: "onSurface"
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
        }

        Typography {
            theme: emptyStateRoot.theme
            text: emptyStateRoot.subtitle
            variant: "bodySmall"
            colorRole: "outline"
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            visible: emptyStateRoot.subtitle !== ""
        }
    }
}
