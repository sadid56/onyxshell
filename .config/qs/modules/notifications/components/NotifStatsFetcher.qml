import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

Item {
    id: stats

    signal brightnessRequested(int value)
    signal nightLightRequested(int value, bool enabled)
    required property bool active
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var speaker: sink?.ready ? sink.audio : null
    readonly property var mic: source?.ready ? source.audio : null
    readonly property int volume: speaker && !speaker.muted ? Math.round(speaker.volume * 100) : 0
    readonly property int micVolume: mic ? Math.round(mic.volume * 100) : 0

    property int brightness: 0
    property string uptime: ""
    readonly property string profile: {
        if (PowerProfiles.profile === PowerProfile.Performance)
            return "performance"
        if (PowerProfiles.profile === PowerProfile.PowerSaver)
            return "power-saver"
        if (PowerProfiles.profile === PowerProfile.Balanced)
            return "balanced"
        return ""
    }
    property bool nightLightEnabled: false
    property int nightLightValue: 50
    readonly property string nightScript: Quickshell.env("HOME") + "/.config/qs/scripts/nightlight.sh"

    PwObjectTracker {
        objects: [stats.sink, stats.source].filter(node => node !== null)
    }

    function setVolume(value) {
        if (!speaker)
            return
        if (value > 0)
            speaker.volume = Math.min(value, 150) / 100
        speaker.muted = value === 0
    }

    function setMic(value) {
        if (mic)
            mic.volume = value / 100
    }

    function toggleMute(audio) {
        if (audio)
            audio.muted = !audio.muted
    }

    FolderListModel {
        id: backlights
        folder: "file:///sys/class/backlight"
        showFiles: false
        showDotAndDotDot: false
    }

    readonly property string device: backlights.count ? backlights.get(0, "fileName") : ""
    readonly property string backlight: device ? "/sys/class/backlight/" + device + "/" : ""

    FileView {
        id: maximum
        path: stats.backlight ? stats.backlight + "max_brightness" : ""
        onLoaded: stats.readBrightness()
    }

    FileView {
        id: level
        path: stats.backlight ? stats.backlight + "brightness" : ""
        onLoaded: stats.readBrightness()
    }

    function readBrightness() {
        if (!maximum.loaded || !level.loaded || brightnessDelay.running || brightnessWriter.running)
            return
        const max = Number(maximum.text())
        if (max > 0)
            brightness = Math.round(Number(level.text()) * 100 / max)
    }

    function setBrightness(value) {
        if (!device)
            return
        brightness = value
        brightnessRequested(value)
        brightnessDelay.restart()
    }

    Timer {
        id: brightnessDelay
        interval: 50
        onTriggered: {
            if (brightnessWriter.running) {
                restart()
                return
            }
            brightnessWriter.command = ["brightnessctl", "-d", stats.device, "set", stats.brightness + "%"]
            brightnessWriter.running = true
        }
    }

    Process {
        id: brightnessWriter
        onExited: level.reload()
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: {
            const minutes = Math.floor(parseFloat(text()) / 60)
            const days = Math.floor(minutes / 1440)
            const hours = Math.floor(minutes / 60) % 24
            stats.uptime = "Up " + (days ? days + "d " : "") + (hours ? hours + "h " : "") + minutes % 60 + "m"
        }
    }

    Timer {
        interval: 60000
        running: stats.active
        triggeredOnStart: true
        repeat: true
        onTriggered: uptimeFile.reload()
    }

    Timer {
        interval: 2000
        running: stats.active && stats.device !== ""
        triggeredOnStart: true
        repeat: true
        onTriggered: level.reload()
    }

    function setProfile(name) {
        if (name === "performance" && PowerProfiles.hasPerformanceProfile) {
            PowerProfiles.profile = PowerProfile.Performance
        } else if (name === "power-saver") {
            PowerProfiles.profile = PowerProfile.PowerSaver
        } else if (name === "balanced") {
            PowerProfiles.profile = PowerProfile.Balanced
        }
    }

    function setNightLight(enabled, value) {
        nightLightEnabled = enabled
        nightLightValue = Math.round(value)
        nightLightRequested(nightLightValue, enabled)
        nightDelay.restart()
    }

    Timer {
        id: nightDelay
        interval: 60
        onTriggered: {
            if (nightWriter.running) {
                restart()
                return
            }
            nightWriter.command = [stats.nightScript, stats.nightLightEnabled ? "set" : "off", String(stats.nightLightValue)]
            nightWriter.running = true
        }
    }

    Process {
        id: nightWriter
        onExited: {
            if (!nightDelay.running)
                nightReader.running = true
        }
    }

    Process {
        id: nightReader
        command: [stats.nightScript, "read"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (nightDelay.running || nightWriter.running)
                    return
                const value = text.trim()
                stats.nightLightEnabled = /^\d+$/.test(value)
                if (stats.nightLightEnabled)
                    stats.nightLightValue = Number(value)
            }
        }
    }

    onActiveChanged: {
        if (active) {
            nightReader.running = true
        }
    }
}
