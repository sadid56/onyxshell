import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../design"

Rectangle {
    id: buttonRoot
    implicitWidth: buttonRoot.text !== "" ? (btnRow.implicitWidth + 24) : 32
    implicitHeight: Design.targetSize
    radius: Design.radius.control
    color: active
        ? buttonRoot.theme.getColor("primary")
        : (hoverArea.containsMouse
            ? buttonRoot.theme.getColor("surfaceVariant")
            : Qt.alpha(buttonRoot.theme.getColor("surfaceVariant"), 0.4))
    opacity: enabled ? 1 : Design.disabledOpacity
    border.width: 1
    border.color: Qt.alpha(buttonRoot.theme.getColor("outlineVariant"), 0.2)

    property var theme: rootTheme
    property string icon: ""
    property string text: ""
    property bool active: false
    property int iconSize: Design.icon.md

    signal clicked()

    Behavior on color { ColorAnimation { duration: Design.motion.fast } }

    readonly property string resolvedIcon: shellConfig.getIcon(icon)

    readonly property bool isSvgIcon: resolvedIcon.endsWith(".svg") || resolvedIcon.startsWith("file://") || resolvedIcon.startsWith("/")

    RowLayout {
        id: btnRow
        anchors.fill: parent
        anchors.leftMargin: buttonRoot.text !== "" ? 12 : 0
        anchors.rightMargin: buttonRoot.text !== "" ? 12 : 0
        spacing: Design.space.sm
        visible: buttonRoot.text !== ""

        IconImage {
            width: buttonRoot.iconSize
            height: buttonRoot.iconSize
            source: buttonRoot.isSvgIcon ? buttonRoot.resolvedIcon : ""
            visible: buttonRoot.isSvgIcon
            Layout.alignment: Qt.AlignVCenter
            asynchronous: true
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: buttonRoot.active
                    ? buttonRoot.theme.getColor("onPrimary")
                    : buttonRoot.theme.getColor("onSurface")
            }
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

        IconImage {
            anchors.fill: parent
            source: buttonRoot.isSvgIcon ? buttonRoot.resolvedIcon : ""
            visible: buttonRoot.isSvgIcon
            asynchronous: true
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: buttonRoot.active
                    ? buttonRoot.theme.getColor("onPrimary")
                    : buttonRoot.theme.getColor("onSurface")
            }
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
