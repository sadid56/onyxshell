import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../components/ui" as UI
import "../../design"

Rectangle {
    id: tileRoot
    Layout.alignment: Qt.AlignVCenter
    implicitWidth: isHighlighted ? Tokens.power.activeWidth : Tokens.power.tileWidth
    implicitHeight: isHighlighted ? Tokens.power.activeHeight : Tokens.power.tileHeight
    radius: isHighlighted ? Tokens.radius.dialog : Tokens.radius.lg
    clip: true

    property var theme: UiDefaults.theme
    property var itemData: null
    property bool isSelected: false
    property bool isHovered: tileMouseArea.containsMouse
    readonly property bool isHighlighted: isHovered || isSelected
    signal tileClicked
    signal hoverEntered

    readonly property string role: itemData ? (itemData.role || "primary") : "primary"
    readonly property bool isDanger: role === "error"

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.emphasized
        }
    }
    Behavior on implicitHeight {
        NumberAnimation {
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.emphasized
        }
    }
    Behavior on radius {
        NumberAnimation {
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.emphasized
        }
    }

    function getCardBg() {
        if (isHighlighted) {
            return tileRoot.theme.getColor(isDanger ? "error" : "primary")
        }
        return Qt.alpha(tileRoot.theme.getColor("surfaceVariant"), 0.55)
    }

    function getOnCardColor() {
        if (!isHighlighted) {
            return tileRoot.theme.getColor("onSurface")
        }
        return tileRoot.theme.getColor(isDanger ? "onError" : "onPrimary")
    }

    color: getCardBg()
    border.width: Tokens.space.hairline
    border.color: isHighlighted ? Qt.alpha(getOnCardColor(), 0.3) : Qt.alpha(tileRoot.theme.getColor("outlineVariant"), 0.20)

    Behavior on color {
        ColorAnimation {
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.standard
        }
    }
    Behavior on border.color {
        ColorAnimation {
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.standard
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: isHighlighted ? Tokens.power.activeInset : Tokens.power.inset
        anchors.bottomMargin: isHighlighted ? Tokens.power.activeInset : Tokens.power.inset
        spacing: 0

        Behavior on anchors.topMargin {
            NumberAnimation {
                duration: Tokens.motion.slow
                easing.type: Tokens.motion.emphasized
            }
        }
        Behavior on anchors.bottomMargin {
            NumberAnimation {
                duration: Tokens.motion.slow
                easing.type: Tokens.motion.emphasized
            }
        }

        Rectangle {
            id: iconBadge
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: isHighlighted ? Tokens.power.activeBadge : Tokens.power.badge
            Layout.preferredHeight: isHighlighted ? Tokens.power.activeBadge : Tokens.power.badge
            radius: width / 2
            color: isHighlighted ? Qt.alpha(getOnCardColor(), 0.18) : Qt.alpha(tileRoot.theme.getColor("surface"), 0.65)

            Behavior on Layout.preferredWidth {
                NumberAnimation {
                    duration: Tokens.motion.slow
                    easing.type: Tokens.motion.emphasized
                }
            }
            Behavior on Layout.preferredHeight {
                NumberAnimation {
                    duration: Tokens.motion.slow
                    easing.type: Tokens.motion.emphasized
                }
            }
            Behavior on radius {
                NumberAnimation {
                    duration: Tokens.motion.slow
                    easing.type: Tokens.motion.emphasized
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.standard
                }
            }

            Item {
                anchors.centerIn: parent
                width: isHighlighted ? Tokens.power.activeIcon : Tokens.power.icon
                height: isHighlighted ? Tokens.power.activeIcon : Tokens.power.icon

                Behavior on width {
                    NumberAnimation {
                        duration: Tokens.motion.slow
                        easing.type: Tokens.motion.emphasized
                    }
                }
                Behavior on height {
                    NumberAnimation {
                        duration: Tokens.motion.slow
                        easing.type: Tokens.motion.emphasized
                    }
                }

                IconImage {
                    anchors.fill: parent
                    source: {
                        if (!tileRoot.itemData || !tileRoot.itemData.icon)
                            return ""
                        return UiIcons.getIcon(tileRoot.itemData.icon)
                    }
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: getOnCardColor()
                    }
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }

        UI.Typography {
            Layout.alignment: Qt.AlignHCenter
            theme: tileRoot.theme
            text: tileRoot.itemData ? tileRoot.itemData.label : ""
            variant: "titleMedium"
            font.bold: true
            font.pixelSize: isHighlighted ? Tokens.typeScale.titleSmall + 2 : Tokens.typeScale.titleSmall
            horizontalAlignment: Text.AlignHCenter
            color: getOnCardColor()

            Behavior on font.pixelSize {
                NumberAnimation {
                    duration: Tokens.motion.slow
                    easing.type: Tokens.motion.emphasized
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.standard
                }
            }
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
