import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: headerRow
    Layout.fillWidth: true
    spacing: Tokens.space.compact

    property var cardItem
    property var theme: UiDefaults.theme
    ClippingRectangle {
        id: iconWrapper
        width: Tokens.notification.avatar
        height: Tokens.notification.avatar
        radius: height / 2
        color: headerRow.cardItem.theme.getColor("surfaceVariant")
        Layout.alignment: Qt.AlignTop

        Image {
            anchors.fill: parent
            anchors.margins: 0
            fillMode: Image.PreserveAspectCrop
            smooth: true
            asynchronous: true
            source: headerRow.cardItem.getNotifIcon()
            onStatusChanged: {
                if (status === Image.Error && source !== UiIcons.defaultAppIcon)
                    source = UiIcons.defaultAppIcon
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Tokens.space.micro
        Layout.alignment: Qt.AlignVCenter

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.tight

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
                width: Tokens.icon.xl
                height: Tokens.icon.xl
                radius: height / 2
                color: headerRow.cardItem.theme.getColor("surface")
                opacity: arrowMouse.containsMouse ? 0.7 : 1.0
                Layout.alignment: Qt.AlignVCenter
                z: 2
                Behavior on opacity {
                    NumberAnimation {
                        duration: Tokens.motion.instant
                    }
                }

                IconImage {
                    anchors.centerIn: parent
                    width: Tokens.icon.tiny
                    height: Tokens.icon.tiny
                    source: UiIcons.getIcon("actions/chevron-down.svg")
                    rotation: headerRow.cardItem.expanded ? 180 : 0
                    Behavior on rotation {
                        NumberAnimation {
                            duration: Tokens.motion.normal
                            easing.type: Tokens.motion.enter
                        }
                    }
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
