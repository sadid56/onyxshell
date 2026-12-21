import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import "../containers"
import "../../design"

LayerWindow {
    id: osdWindow

    fillScreen: false
    anchors { bottom: true }
    margins { bottom: 38 }
    implicitWidth: 244
    implicitHeight: 58

    property var theme: rootTheme
    property bool active: false
    property string osdLabel: "Volume"
    property string osdIcon: "audio/speaker.svg"
    property int osdValue: 0
    property int osdMax: 100
    property bool osdMuted: false
    property bool _ready: false

    visible: active || pillCard.opacity > 0.01

    readonly property real ratio: osdMax > 0 ? Math.max(0.0, Math.min(1.0, osdValue / osdMax)) : 0.0
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var speaker: sink?.ready ? sink.audio : null

    PwObjectTracker {
        objects: osdWindow.sink ? [osdWindow.sink] : []
    }

    Timer {
        interval: 800
        running: true
        repeat: false
        onTriggered: osdWindow._ready = true
    }

    Timer {
        id: hideTimer
        interval: 1600
        repeat: false
        onTriggered: osdWindow.active = false
    }

    function show(label, icon, value, maxVal, muted) {
        osdLabel = label;
        osdIcon = icon;
        osdValue = Math.round(value);
        osdMax = maxVal !== undefined ? maxVal : 100;
        osdMuted = !!muted;
        active = true;
        hideTimer.restart();
    }

    function showVolume(value, muted) {
        show("Volume", muted || value === 0 ? "audio/speaker-off.svg" : "audio/speaker.svg", muted ? 0 : value, 150, muted);
    }

    function showBrightness(value) {
        show("Brightness", "system/brightness.svg", value, 100, false);
    }

    function showNightLight(value, enabled) {
        show("Night Light", "system/moon.svg", enabled ? value : 0, 100, !enabled);
    }

    Connections {
        target: osdWindow.speaker
        ignoreUnknownSignals: true

        function onVolumeChanged() {
            if (!osdWindow._ready || !osdWindow.speaker) return;
            osdWindow.showVolume(Math.round(osdWindow.speaker.volume * 100), osdWindow.speaker.muted);
        }

        function onMutedChanged() {
            if (!osdWindow._ready || !osdWindow.speaker) return;
            osdWindow.showVolume(Math.round(osdWindow.speaker.volume * 100), osdWindow.speaker.muted);
        }
    }

    Rectangle {
        id: pillCard
        anchors.centerIn: parent
        width: 236
        height: 54
        radius: height / 2
        color: Qt.alpha(osdWindow.theme.getColor("surface"), 0.94)
        border.width: 1
        border.color: Qt.alpha(osdWindow.theme.getColor("outlineVariant"), 0.4)

        opacity: osdWindow.active ? 1.0 : 0.0
        scale: osdWindow.active ? 1.0 : 0.92
        transform: Translate {
            y: osdWindow.active ? 0 : 12
            Behavior on y { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
        }

        Behavior on opacity { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.standard } }
        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Design.space.lg
            anchors.rightMargin: Design.space.xl
            spacing: Design.space.md

            Icon {
                size: Design.icon.xl
                icon: osdWindow.osdIcon
                color: osdWindow.osdMuted
                    ? osdWindow.theme.getColor("onSurfaceVariant")
                    : osdWindow.theme.getColor("onSurface")
                Layout.alignment: Qt.AlignVCenter
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Design.space.tight

                RowLayout {
                    Layout.fillWidth: true

                    Typography {
                        Layout.fillWidth: true
                        theme: osdWindow.theme
                        text: osdWindow.osdLabel
                        variant: "labelLarge"
                        font.bold: true
                        colorRole: "onSurface"
                        elide: Text.ElideRight
                    }

                    Typography {
                        theme: osdWindow.theme
                        text: osdWindow.osdMuted ? "Off" : String(osdWindow.osdValue)
                        variant: "labelLarge"
                        font.bold: true
                        color: osdWindow.osdValue > 100
                            ? "#ff5252"
                            : osdWindow.theme.getColor("onSurface")
                    }
                }

                Item {
                    id: barTrack
                    Layout.fillWidth: true
                    height: 5

                    readonly property real gap: 4
                    readonly property real activeW: Math.max(0, Math.min(width, width * osdWindow.ratio))

                    Rectangle {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        height: 5
                        radius: height / 2
                        width: barTrack.activeW
                        color: osdWindow.osdValue > 100
                            ? "#ff5252"
                            : osdWindow.theme.getColor("primary")

                        Behavior on width { NumberAnimation { duration: Design.motion.instant; easing.type: Design.motion.enter } }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        height: 5
                        radius: height / 2
                        width: Math.max(0, barTrack.width - barTrack.activeW - (barTrack.activeW > 0 ? barTrack.gap : 0))
                        color: Qt.alpha(osdWindow.theme.getColor("surfaceVariant"), 0.85)

                        Rectangle {
                            width: 3
                            height: 3
                            radius: height / 2
                            anchors.right: parent.right
                            anchors.rightMargin: 1.5
                            anchors.verticalCenter: parent.verticalCenter
                            visible: parent.width > 10
                            color: osdWindow.theme.getColor("primary")
                        }
                    }
                }
            }
        }
    }
}
