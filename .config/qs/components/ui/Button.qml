import QtQuick
import QtQuick.Layouts
import "../../design"

Rectangle {
    id: buttonRoot
    implicitWidth: buttonRoot.text !== "" ? (btnRow.implicitWidth + 2 * Tokens.space.md) : Tokens.targetSize
    implicitHeight: Tokens.targetSize
    radius: (customRadius >= 0) ? customRadius : (height / 2)
    color: {
        if (active)
            return buttonRoot.theme.getColor("primary");
        if (hoverArea.containsMouse)
            return buttonRoot.theme.getColor("surfaceVariant");
        return Qt.alpha(buttonRoot.theme.getColor("surfaceVariant"), 0.5);
    }
    opacity: enabled ? 1 : Tokens.disabledOpacity
    border.width: active ? 0 : Tokens.space.hairline
    border.color: Qt.alpha(buttonRoot.theme.getColor("outlineVariant"), 0.28)

    property var theme: UiDefaults.theme
    property string icon: ""
    property string text: ""
    property bool active: false
    property int iconSize: Tokens.icon.md
    property real customRadius: -1

    signal clicked()

    readonly property bool isImage: icon.length > 2 || icon.startsWith("/")

    readonly property color contentColor: theme.getColor(active ? "onPrimary" : "onSurface")

    RowLayout {
        id: btnRow
        anchors.centerIn: parent
        width: buttonRoot.text ? Math.max(0, buttonRoot.width - 2 * Tokens.space.md) : implicitWidth
        spacing: Tokens.space.sm

        Icon {
            size: buttonRoot.iconSize
            source: buttonRoot.isImage ? buttonRoot.icon : ""
            visible: buttonRoot.isImage
            color: buttonRoot.contentColor
        }

        Typography {
            theme: buttonRoot.theme
            text: buttonRoot.icon
            mono: true
            font.pixelSize: buttonRoot.text ? Tokens.typeScale.bodyLarge : Tokens.typeScale.titleSmall
            font.bold: true
            color: buttonRoot.contentColor
            visible: buttonRoot.icon !== "" && !buttonRoot.isImage
        }

        Typography {
            theme: buttonRoot.theme
            text: buttonRoot.text
            visible: text !== ""
            variant: "labelMedium"
            color: buttonRoot.contentColor
            Layout.fillWidth: true
            elide: Text.ElideRight
        }
    }

    ActionArea {
        id: hoverArea
        label: buttonRoot.text || buttonRoot.icon
        highlight: buttonRoot.active ? buttonRoot.theme.getColor("onPrimary") : buttonRoot.theme.getColor("primary")
        anchors.fill: parent
        onActivated: {
            buttonRoot.clicked();
        }
    }
}
