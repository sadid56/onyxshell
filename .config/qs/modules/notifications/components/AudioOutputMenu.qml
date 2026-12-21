import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: audioMenuRoot
    Layout.fillWidth: true
    implicitHeight: expanded ? (cardWrapper.implicitHeight) : 0
    Layout.preferredHeight: implicitHeight
    opacity: expanded ? 1.0 : 0.0
    visible: expanded || opacity > 0.01
    clip: true

    property var theme: rootTheme
    property bool expanded: false

    readonly property var sinks: {
        var list = [];
        var nodes = Pipewire.nodes ? Pipewire.nodes.values : [];
        for (var i = 0; i < nodes.length; i++) {
            var n = nodes[i];
            if (n && n.audio && n.isSink && !n.isStream) {
                list.push(n);
            }
        }
        return list;
    }

    Behavior on implicitHeight { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
    Behavior on opacity { NumberAnimation { duration: Design.motion.fast } }

    Rectangle {
        id: cardWrapper
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: sinkCol.implicitHeight + 16
        radius: Design.radius.card
        color: Qt.alpha(audioMenuRoot.theme.getColor("surfaceVariant"), 0.45)

        ColumnLayout {
            id: sinkCol
            anchors.fill: parent
            anchors.margins: Design.space.sm
            spacing: Design.space.xs

            UI.Typography {
                visible: audioMenuRoot.sinks.length === 0
                Layout.fillWidth: true
                Layout.margins: Design.space.tight
                theme: audioMenuRoot.theme
                text: "No audio outputs found"
                variant: "bodySmall"
                colorRole: "onSurfaceVariant"
            }

            Repeater {
                model: audioMenuRoot.sinks

                delegate: Rectangle {
                    id: sinkItem
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: Design.radius.control
                    readonly property bool isDefault: Pipewire.defaultAudioSink === modelData
                    color: isDefault
                        ? audioMenuRoot.theme.getColor("primary")
                        : (sinkMouse.containsMouse
                            ? Qt.alpha(audioMenuRoot.theme.getColor("surfaceVariant"), 0.85)
                            : "transparent")

                    Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Design.space.compact
                        anchors.rightMargin: Design.space.compact
                        spacing: Design.space.sm

                        UI.Icon {
                            size: Design.icon.md
                            icon: "audio/speaker.svg"
                            color: sinkItem.isDefault
                                ? audioMenuRoot.theme.getColor("onPrimary")
                                : audioMenuRoot.theme.getColor("onSurfaceVariant")
                        }

                        UI.Typography {
                            Layout.fillWidth: true
                            theme: audioMenuRoot.theme
                            text: modelData.description || modelData.nickname || modelData.name || "Output"
                            variant: "labelMedium"
                            font.bold: sinkItem.isDefault
                            color: sinkItem.isDefault
                                ? audioMenuRoot.theme.getColor("onPrimary")
                                : audioMenuRoot.theme.getColor("onSurface")
                            elide: Text.ElideRight
                        }

                        UI.Icon {
                            visible: sinkItem.isDefault
                            size: Design.icon.sm
                            icon: "actions/check.svg"
                            color: audioMenuRoot.theme.getColor("onPrimary")
                        }
                    }

                    MouseArea {
                        id: sinkMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Pipewire.preferredDefaultAudioSink = modelData
                    }
                }
            }
        }
    }
}
