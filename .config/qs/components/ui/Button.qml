import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../design"

Rectangle {
    id: buttonRoot
    implicitWidth: buttonRoot.text !== "" ? (btnRow.implicitWidth + 24) : 32
    implicitHeight: Design.targetSize
    radius: (customRadius >= 0) ? customRadius : (height / 2)
    color: {
        if (active)
            return buttonRoot.theme.getColor("primary");
        if (hoverArea.containsMouse)
            return buttonRoot.theme.getColor("surfaceVariant");
        return Qt.alpha(buttonRoot.theme.getColor("surfaceVariant"), 0.5);
    }
    opacity: enabled ? 1 : Design.disabledOpacity
    border.width: active ? 0 : 1
    border.color: Qt.alpha(buttonRoot.theme.getColor("outlineVariant"), 0.28)

    property var theme: rootTheme
    property string icon: ""
    property string text: ""
    property bool active: false
    property int iconSize: Design.icon.md
    property real customRadius: -1

    signal clicked()

    readonly property string resolvedIcon: shellConfig.getIcon(icon)

    readonly property bool isSvgIcon: resolvedIcon.endsWith(".svg") || resolvedIcon.startsWith("file://") || resolvedIcon.startsWith("/")

    RowLayout {
        id: btnRow
        anchors.fill: parent
        anchors.leftMargin: buttonRoot.text !== "" ? 12 : 0
        anchors.rightMargin: buttonRoot.text !== "" ? 12 : 0
        spacing: Design.space.sm
        visible: buttonRoot.text !== ""

        Icon {
            size: buttonRoot.iconSize
            source: buttonRoot.isSvgIcon ? buttonRoot.resolvedIcon : ""
            visible: buttonRoot.isSvgIcon
            Layout.alignment: Qt.AlignVCenter
            color: buttonRoot.active
                ? buttonRoot.theme.getColor("onPrimary")
                : buttonRoot.theme.getColor("onSurface")
        }

        Typography {
            theme: buttonRoot.theme
            text: buttonRoot.icon
            mono: true
            font.pixelSize: Design.typeScale.bodyLarge
            font.bold: true
            color: buttonRoot.active
                ? buttonRoot.theme.getColor("onPrimary")
                : buttonRoot.theme.getColor("onSurface")
            visible: buttonRoot.icon !== "" && !buttonRoot.isSvgIcon
            Layout.alignment: Qt.AlignVCenter
        }

        Typography {
            theme: buttonRoot.theme
            text: buttonRoot.text
            variant: "labelMedium"
            color: buttonRoot.active
                ? buttonRoot.theme.getColor("onPrimary")
                : buttonRoot.theme.getColor("onSurface")
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            horizontalAlignment: Text.AlignLeft
        }
    }

    Item {
        anchors.centerIn: parent
        width: buttonRoot.iconSize
        height: buttonRoot.iconSize
        visible: buttonRoot.text === ""

        Icon {
            anchors.fill: parent
            size: buttonRoot.iconSize
            source: buttonRoot.isSvgIcon ? buttonRoot.resolvedIcon : ""
            visible: buttonRoot.isSvgIcon
            color: buttonRoot.active
                ? buttonRoot.theme.getColor("onPrimary")
                : buttonRoot.theme.getColor("onSurface")
        }

        Typography {
            theme: buttonRoot.theme
            anchors.centerIn: parent
            text: buttonRoot.icon
            mono: true
            font.pixelSize: Design.typeScale.titleSmall
            font.bold: true
            color: buttonRoot.active
                ? buttonRoot.theme.getColor("onPrimary")
                : buttonRoot.theme.getColor("onSurface")
            visible: buttonRoot.icon !== "" && !buttonRoot.isSvgIcon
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
