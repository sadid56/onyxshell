import QtQuick
import Quickshell.Services.Pipewire

Item {
    id: monitor

    signal volumeChanged(int percent, bool muted)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var speaker: sink?.ready ? sink.audio : null

    PwObjectTracker {
        objects: monitor.sink ? [monitor.sink] : []
    }

    // Ignore the initial PipeWire state while the shell starts.
    Timer {
        id: startup
        interval: 800
        running: true
    }

    function publish() {
        if (startup.running || !speaker)
            return
        volumeChanged(Math.round(speaker.volume * 100), speaker.muted)
    }

    Connections {
        target: monitor.speaker
        ignoreUnknownSignals: true
        function onVolumeChanged() {
            monitor.publish()
        }
        function onMutedChanged() {
            monitor.publish()
        }
    }
}
