import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import "../containers"

LayerWindow {
    id: osdWindow

    fillScreen: false
    anchors { bottom: true }
    margins { bottom: 38 }
    implicitWidth: 244
    implicitHeight: 58

    property var theme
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

    // Avoid firing OSD on initial Quickshell startup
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

    // Reusable entry point for Volume, Brightness, Night Light, Mic, etc.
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

    // Native reactive PipeWire listener so hardware volume keys auto-trigger OSD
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
        radius: 27
        color: osdWindow.theme ? Qt.alpha(osdWindow.theme.getColor("surface"), 0.94) : "#131314"
        border.width: 1
        border.color: osdWindow.theme ? Qt.alpha(osdWindow.theme.getColor("outlineVariant"), 0.4) : "#46464c"

        opacity: osdWindow.active ? 1.0 : 0.0
        scale: osdWindow.active ? 1.0 : 0.92
        transform: Translate {
            y: osdWindow.active ? 0 : 12
            Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }

        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 18
            spacing: 12

            Icon {
                size: 22
                icon: osdWindow.osdIcon
                color: osdWindow.osdMuted
                    ? (osdWindow.theme ? osdWindow.theme.getColor("onSurfaceVariant") : "#919096")
                    : (osdWindow.theme ? osdWindow.theme.getColor("onSurface") : "#e5e1e3")
                Layout.alignment: Qt.AlignVCenter
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 6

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
                            : (osdWindow.theme ? osdWindow.theme.getColor("onSurface") : "#e5e1e3")
                    }
                }

                // Material 3 Expressive thin split progress bar with end-dot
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
                        radius: 2.5
                        width: barTrack.activeW
                        color: osdWindow.osdValue > 100
                            ? "#ff5252"
                            : (osdWindow.theme ? osdWindow.theme.getColor("primary") : "#ffb3b4")

                        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        height: 5
                        radius: 2.5
                        width: Math.max(0, barTrack.width - barTrack.activeW - (barTrack.activeW > 0 ? barTrack.gap : 0))
                        color: osdWindow.theme ? Qt.alpha(osdWindow.theme.getColor("surfaceVariant"), 0.85) : "#3a3030"

                        // Signature M3 Expressive end-dot
                        Rectangle {
                            width: 3
                            height: 3
                            radius: 1.5
                            anchors.right: parent.right
                            anchors.rightMargin: 1.5
                            anchors.verticalCenter: parent.verticalCenter
                            visible: parent.width > 10
                            color: osdWindow.theme ? osdWindow.theme.getColor("primary") : "#ffb3b4"
                        }
                    }
                }
            }
        }
    }
}
