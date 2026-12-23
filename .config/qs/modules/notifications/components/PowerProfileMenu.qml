import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: profileRoot

    property var theme: UiDefaults.theme
    property bool expanded: false
    property string currentProfile: "performance"

    signal profileSelected(string profileId)

    readonly property int selectedIndex: {
        if (profileRoot.currentProfile === "balanced")
            return 1
        if (profileRoot.currentProfile === "power-saver")
            return 2
        return 0
    }

    Layout.fillWidth: true
    implicitHeight: expanded ? Tokens.list.deviceRow : 0
    opacity: expanded ? 1.0 : 0.0
    visible: expanded || opacity > 0.01
    clip: true

    Behavior on implicitHeight {
        NumberAnimation {
            duration: Tokens.motion.normal
            easing.type: Tokens.motion.enter
        }
    }
    Behavior on opacity {
        NumberAnimation {
            duration: Tokens.motion.fast
        }
    }

    Rectangle {
        id: cardWrapper
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Tokens.list.deviceRow
        radius: Tokens.radius.md
        color: profileRoot.theme.getColor("surfaceVariant")

        Rectangle {
            id: activePill
            height: parent.height - 6
            y: 3
            radius: Tokens.radius.control
            color: profileRoot.theme.getColor("primary")
            z: 0

            readonly property real segWidth: (cardWrapper.width - 12) / 3
            width: Math.max(0, segWidth)
            x: 3 + profileRoot.selectedIndex * (segWidth + 3)

            Behavior on x {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.enter
                }
            }
            Behavior on width {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.enter
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space.xs
            spacing: Tokens.space.xs
            z: 1

            Repeater {
                model: [
                    {
                        profileId: "performance",
                        name: "Performance",
                        icon: "system/zap.svg"
                    },
                    {
                        profileId: "balanced",
                        name: "Balanced",
                        icon: "system/memory.svg"
                    },
                    {
                        profileId: "power-saver",
                        name: "Saver",
                        icon: "system/leaf-two.svg"
                    }
                ]

                delegate: Item {
                    id: segmentItem
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: Tokens.space.tight

                        IconImage {
                            width: Tokens.icon.mediumPlus
                            height: Tokens.icon.mediumPlus
                            source: UiIcons.getIcon(modelData.icon)
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                colorization: 1.0
                                colorizationColor: profileRoot.currentProfile === modelData.profileId ? profileRoot.theme.getColor("onPrimary") : profileRoot.theme.getColor("onSurface")
                            }
                        }

                        UI.Typography {
                            theme: profileRoot.theme
                            text: modelData.name
                            variant: "bodySmall"
                            font.bold: profileRoot.currentProfile === modelData.profileId
                            color: profileRoot.currentProfile === modelData.profileId ? profileRoot.theme.getColor("onPrimary") : profileRoot.theme.getColor("onSurface")

                            Behavior on color {
                                ColorAnimation {
                                    duration: Tokens.motion.fast
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: segMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: profileRoot.profileSelected(modelData.profileId)
                    }
                }
            }
        }
    }
}
