import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import "../../../core/PrivacyLogic.js" as PrivacyLogic
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: mixerRoot
    Layout.fillWidth: true
    implicitHeight: expanded ? Math.min(200, cardWrapper.implicitHeight) : 0
    Layout.preferredHeight: implicitHeight
    opacity: expanded ? 1.0 : 0.0
    visible: expanded || opacity > 0.01
    clip: true

    property var theme: rootTheme
    property bool expanded: false

    readonly property var appGroups: {
        if (!expanded || !Pipewire.ready || !Pipewire.nodes) return [];
        return PrivacyLogic.groupPlaybackStreams(Pipewire.nodes.values);
    }

    readonly property var trackedNodes: {
        if (!expanded) return [];
        var nodes = [];
        for (var i = 0; i < appGroups.length; i++) {
            var grp = appGroups[i].nodes;
            for (var j = 0; j < grp.length; j++) {
                nodes.push(grp[j]);
            }
        }
        return nodes;
    }

    PwObjectTracker {
        objects: mixerRoot.trackedNodes
    }

    function groupVolumePercent(nodes) {
        if (!nodes || nodes.length === 0) return 0;
        var sum = 0;
        var count = 0;
        for (var i = 0; i < nodes.length; i++) {
            var a = nodes[i] && nodes[i].ready ? nodes[i].audio : null;
            if (a) {
                sum += a.muted ? 0 : Math.round(a.volume * 100);
                count++;
            }
        }
        return count > 0 ? Math.min(150, Math.round(sum / count)) : 0;
    }

    function isGroupMuted(nodes) {
        if (!nodes || nodes.length === 0) return false;
        var anyReady = false;
        for (var i = 0; i < nodes.length; i++) {
            var a = nodes[i] && nodes[i].ready ? nodes[i].audio : null;
            if (a) {
                anyReady = true;
                if (!a.muted) return false;
            }
        }
        return anyReady;
    }

    function setGroupVolume(nodes, percent) {
        if (!nodes) return;
        var clamped = Math.max(0, Math.min(150, percent)) / 100.0;
        for (var i = 0; i < nodes.length; i++) {
            var a = nodes[i] && nodes[i].ready ? nodes[i].audio : null;
            if (a) {
                if (percent > 0) a.volume = clamped;
                a.muted = percent === 0;
            }
        }
    }

    function toggleGroupMute(nodes) {
        if (!nodes) return;
        var nextMuted = !isGroupMuted(nodes);
        for (var i = 0; i < nodes.length; i++) {
            var a = nodes[i] && nodes[i].ready ? nodes[i].audio : null;
            if (a) a.muted = nextMuted;
        }
    }

    Behavior on implicitHeight { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
    Behavior on opacity { NumberAnimation { duration: Design.motion.fast } }

    Rectangle {
        id: cardWrapper
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: mixerFlick.contentHeight + Design.space.compact * 2
        height: Math.min(200, implicitHeight)
        radius: Design.radius.panel
        color: Qt.alpha(mixerRoot.theme.getColor("surfaceVariant"), 0.38)
        border.width: 1
        border.color: Qt.alpha(mixerRoot.theme.getColor("outlineVariant"), 0.22)

        Flickable {
            id: mixerFlick
            anchors.fill: parent
            anchors.margins: Design.space.compact
            contentHeight: mixerCol.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: mixerCol
                width: mixerFlick.width
                spacing: Design.space.sm

                UI.Typography {
                    visible: mixerRoot.appGroups.length === 0
                    Layout.fillWidth: true
                    Layout.margins: Design.space.tight
                    theme: mixerRoot.theme
                    text: "No active audio apps"
                    variant: "bodySmall"
                    colorRole: "onSurfaceVariant"
                }

                Repeater {
                    model: mixerRoot.appGroups

                    delegate: ColumnLayout {
                        id: appRow
                        Layout.fillWidth: true
                        spacing: Design.space.xs

                        readonly property var groupNodes: modelData.nodes
                        readonly property bool muted: mixerRoot.isGroupMuted(groupNodes)
                        readonly property int vol: mixerRoot.groupVolumePercent(groupNodes)

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Design.space.sm

                            IconImage {
                                Layout.preferredWidth: 16
                                Layout.preferredHeight: 16
                                source: shellConfig.getAppIcon(modelData.iconName)
                            }

                            UI.Typography {
                                Layout.fillWidth: true
                                theme: mixerRoot.theme
                                text: modelData.nodes.length > 1
                                    ? (modelData.appName + " (" + modelData.nodes.length + ")")
                                    : modelData.appName
                                variant: "labelMedium"
                                colorRole: "onSurface"
                                elide: Text.ElideRight
                            }

                            UI.Typography {
                                theme: mixerRoot.theme
                                text: appRow.muted ? "Muted" : (appRow.vol + "%")
                                variant: "bodySmall"
                                colorRole: "onSurfaceVariant"
                            }

                            UI.IconButton {
                                theme: mixerRoot.theme
                                icon: shellConfig.getSpeakerIcon(appRow.muted)
                                accessibleName: (appRow.muted ? "Unmute " : "Mute ") + modelData.appName
                                buttonSize: 24
                                iconSize: Design.icon.sm
                                active: !appRow.muted
                                onClicked: mixerRoot.toggleGroupMute(appRow.groupNodes)
                            }
                        }

                        UI.Slider {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            implicitHeight: 28
                            theme: mixerRoot.theme
                            accessibleName: modelData.appName + " volume"
                            min: 0
                            max: 100
                            value: Math.min(100, appRow.vol)
                            icon: shellConfig.getSpeakerIcon(appRow.muted || appRow.vol === 0)
                            onMoved: val => mixerRoot.setGroupVolume(appRow.groupNodes, val)
                        }
                    }
                }
            }
        }
    }
}
