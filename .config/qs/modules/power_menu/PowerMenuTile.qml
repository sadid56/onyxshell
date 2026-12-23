import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../components/ui" as UI
import "../../design"

Rectangle {
    id: tileRoot
    Layout.alignment: Qt.AlignVCenter
    implicitWidth: isHighlighted ? 134 : 114
    implicitHeight: isHighlighted ? 184 : 160
    radius: isHighlighted ? Design.radius.dialog : Design.radius.lg
    clip: true

    property var theme: null
    property var itemData: null
    property bool isSelected: false
    property bool isHovered: tileMouseArea.containsMouse
    readonly property bool isHighlighted: isHovered || isSelected
    signal tileClicked()
    signal hoverEntered()

    readonly property string role: itemData ? (itemData.role || "primary") : "primary"
    readonly property bool isDanger: role === "error"

    Behavior on implicitWidth { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }
    Behavior on implicitHeight { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }
    Behavior on radius { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }

    function getCardBg() {
        if (isHighlighted) {
            return tileRoot.theme.getColor(isDanger ? "error" : "primary");
        }
        return Qt.alpha(tileRoot.theme.getColor("surfaceVariant"), 0.55);
    }

    function getOnCardColor() {
        if (!isHighlighted) {
            return tileRoot.theme.getColor("onSurface");
        }
        return tileRoot.theme.getColor(isDanger ? "onError" : "onPrimary");
    }

    color: getCardBg()
    border.width: 1
    border.color: isHighlighted
        ? Qt.alpha(getOnCardColor(), 0.3)
        : Qt.alpha(tileRoot.theme.getColor("outlineVariant"), 0.20)

    Behavior on color { ColorAnimation { duration: Design.motion.slow; easing.type: Design.motion.standard } }
    Behavior on border.color { ColorAnimation { duration: Design.motion.slow; easing.type: Design.motion.standard } }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: isHighlighted ? 26 : 22
        anchors.bottomMargin: isHighlighted ? 26 : 22
        spacing: 0

        Behavior on anchors.topMargin { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }

        Rectangle {
            id: iconBadge
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: isHighlighted ? 64 : 58
            Layout.preferredHeight: isHighlighted ? 64 : 58
            radius: width / 2
            color: isHighlighted
                ? Qt.alpha(getOnCardColor(), 0.18)
                : Qt.alpha(tileRoot.theme.getColor("surface"), 0.65)

            Behavior on Layout.preferredWidth { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }
            Behavior on Layout.preferredHeight { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }
            Behavior on radius { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }
            Behavior on color { ColorAnimation { duration: Design.motion.normal; easing.type: Design.motion.standard } }

            Item {
                anchors.centerIn: parent
                width: isHighlighted ? 30 : 26
                height: isHighlighted ? 30 : 26

                Behavior on width { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }
                Behavior on height { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }

                IconImage {
                    anchors.fill: parent
                    source: {
                        if (!tileRoot.itemData || !tileRoot.itemData.icon) return "";
                        var cfg = shellConfig;
                        return cfg ? cfg.getIcon(tileRoot.itemData.icon) : "";
                    }
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: getOnCardColor()
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }

        UI.Typography {
            Layout.alignment: Qt.AlignHCenter
            theme: tileRoot.theme
            text: tileRoot.itemData ? tileRoot.itemData.label : ""
            variant: "titleMedium"
            font.bold: true
            font.pixelSize: isHighlighted ? Design.typeScale.titleSmall + 2 : Design.typeScale.titleSmall
            horizontalAlignment: Text.AlignHCenter
            color: getOnCardColor()

            Behavior on font.pixelSize { NumberAnimation { duration: Design.motion.slow; easing.type: Easing.OutQuint } }
            Behavior on color { ColorAnimation { duration: Design.motion.normal; easing.type: Design.motion.standard } }
        }
    }

    MouseArea {
        id: tileMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: tileRoot.hoverEntered()
        onClicked: tileRoot.tileClicked()
    }
}
