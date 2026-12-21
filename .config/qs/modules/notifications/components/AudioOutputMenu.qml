import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../../../components/ui" as UI

Item {
    id: audioMenuRoot
    Layout.fillWidth: true
    implicitHeight: expanded ? (cardWrapper.implicitHeight) : 0
    Layout.preferredHeight: implicitHeight
    opacity: expanded ? 1.0 : 0.0
    visible: expanded || opacity > 0.01
    clip: true

    property var theme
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

    Behavior on implicitHeight { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 150 } }

    Rectangle {
        id: cardWrapper
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: sinkCol.implicitHeight + 16
        radius: 14
        color: audioMenuRoot.theme ? Qt.alpha(audioMenuRoot.theme.getColor("surfaceVariant"), 0.45) : "#2a272b"

        ColumnLayout {
            id: sinkCol
            anchors.fill: parent
            anchors.margins: 8
            spacing: 4

            UI.Typography {
                visible: audioMenuRoot.sinks.length === 0
                Layout.fillWidth: true
                Layout.margins: 6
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
                    radius: 10
                    readonly property bool isDefault: Pipewire.defaultAudioSink === modelData
                    color: isDefault
                        ? (audioMenuRoot.theme ? audioMenuRoot.theme.getColor("primary") : "#ffb3b4")
                        : (sinkMouse.containsMouse
                            ? (audioMenuRoot.theme ? Qt.alpha(audioMenuRoot.theme.getColor("surfaceVariant"), 0.85) : "#3d383c")
                            : "transparent")

                    Behavior on color { ColorAnimation { duration: 120 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        UI.Icon {
                            size: 15
                            icon: "audio/speaker.svg"
                            color: sinkItem.isDefault
                                ? (audioMenuRoot.theme ? audioMenuRoot.theme.getColor("onPrimary") : "#1b1111")
                                : (audioMenuRoot.theme ? audioMenuRoot.theme.getColor("onSurfaceVariant") : "#c8c5cc")
                        }

                        UI.Typography {
                            Layout.fillWidth: true
                            theme: audioMenuRoot.theme
                            text: modelData.description || modelData.nickname || modelData.name || "Output"
                            variant: "labelMedium"
                            font.bold: sinkItem.isDefault
                            color: sinkItem.isDefault
                                ? (audioMenuRoot.theme ? audioMenuRoot.theme.getColor("onPrimary") : "#1b1111")
                                : (audioMenuRoot.theme ? audioMenuRoot.theme.getColor("onSurface") : "#e5e1e3")
                            elide: Text.ElideRight
                        }

                        UI.Icon {
                            visible: sinkItem.isDefault
                            size: 14
                            icon: "actions/check.svg"
                            color: audioMenuRoot.theme ? audioMenuRoot.theme.getColor("onPrimary") : "#1b1111"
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
