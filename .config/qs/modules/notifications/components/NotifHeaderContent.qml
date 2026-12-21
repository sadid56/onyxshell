import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: headerRow
    Layout.fillWidth: true
    spacing: Design.space.compact

    property var cardItem
    property var theme: rootTheme
    ClippingRectangle {
        id: iconWrapper
        width: 36
        height: 36
        radius: height / 2
        color: headerRow.cardItem.theme.getColor("surfaceVariant")
        Layout.alignment: Qt.AlignTop

        IconImage {
            anchors.fill: parent
            anchors.margins: 0
            source: headerRow.cardItem.getNotifIcon()
            onStatusChanged: {
                if (status === Image.Error) source = "file://" + shellConfig.defaultAppIcon;
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Design.space.micro
        Layout.alignment: Qt.AlignVCenter

        RowLayout {
            Layout.fillWidth: true
            spacing: Design.space.tight

            UI.Typography {
                theme: headerRow.cardItem.theme
                text: headerRow.cardItem.summaryText
                variant: "labelMedium"
                font.bold: true
                colorRole: "onSurface"
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Rectangle {
                width: 24
                height: 24
                radius: height / 2
                color: headerRow.cardItem.theme.getColor("surface")
                opacity: arrowMouse.containsMouse ? 0.7 : 1.0
                Layout.alignment: Qt.AlignVCenter
                z: 2
                Behavior on opacity { NumberAnimation { duration: Design.motion.instant } }

                IconImage {
                    anchors.centerIn: parent
                    width: 12
                    height: 12
                    source: shellConfig.getIcon("actions/chevron-down.svg")
                    rotation: headerRow.cardItem.expanded ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: headerRow.cardItem.theme.getColor("onSurface")
                    }
                }

                MouseArea {
                    id: arrowMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    onClicked: headerRow.cardItem.toggleExpandedRequested()
                }
            }
        }

        UI.Typography {
            theme: headerRow.cardItem.theme
            text: headerRow.cardItem.bodyText
            variant: "bodySmall"
            colorRole: "onSurfaceVariant"
            elide: headerRow.cardItem.expanded ? Text.ElideNone : Text.ElideRight
            maximumLineCount: headerRow.cardItem.expanded ? 8 : 2
            wrapMode: Text.Wrap
            Layout.fillWidth: true
            visible: headerRow.cardItem.bodyText !== ""
        }
    }
}
