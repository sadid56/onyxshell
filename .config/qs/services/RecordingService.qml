import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: recordingService

    property var settingsService: null
    property var notifyCallback: null

    property bool available: false
    property string backend: ""
    property bool regionSupported: false
    property bool isRecording: false
    property bool busy: false
    property bool micInRecording: false
    property bool systemAudioInRecording: false
    property string currentFile: ""
    property string lastError: ""
    property double startedAt: 0
    property int elapsedSeconds: 0

    readonly property string scriptPath: Quickshell.env("HOME") + "/.config/qs/scripts/recorder.py"
    readonly property string durationText: {
        var secs = Math.max(0, elapsedSeconds)
        var mins = Math.floor(secs / 60)
        var rem = secs % 60
        var hrs = Math.floor(mins / 60)
        mins = mins % 60
        var mm = (mins < 10 ? "0" : "") + mins
        var ss = (rem < 10 ? "0" : "") + rem
        return hrs > 0 ? (hrs + ":" + mm + ":" + ss) : (mm + ":" + ss)
    }

    property Timer elapsedTimer: Timer {
        interval: 1000
        repeat: true
        running: recordingService.isRecording
        onTriggered: {
            if (recordingService.startedAt > 0) {
                recordingService.elapsedSeconds = Math.max(0, Math.floor((Date.now() / 1000) - recordingService.startedAt))
            } else {
                recordingService.elapsedSeconds += 1
            }
        }
    }

    property Process detectProc: Process {
        command: ["python3", recordingService.scriptPath, "detect"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var res = JSON.parse(text.trim() || "{}")
                    recordingService.available = Boolean(res.available)
                    recordingService.backend = String(res.backend || "")
                    recordingService.regionSupported = Boolean(res.regionSupported)
                    if (res.active && res.state) {
                        recordingService.applyActiveState(res.state)
                    } else {
                        recordingService.clearActiveState()
                    }
                } catch (e) {}
            }
        }
    }

    property Process startProc: Process {
        onExited: (exitCode, exitStatus) => {
            recordingService.busy = false
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim())
                    console.warn("RecordingService stderr:", text.trim())
            }
        }
        stdout: StdioCollector {
            onStreamFinished: {
                recordingService.busy = false
                try {
                    var res = JSON.parse(text.trim() || "{}")
                    if (res.ok && res.state) {
                        recordingService.applyActiveState(res.state)
                        recordingService.lastError = ""
                    } else if (!res.cancelled) {
                        recordingService.lastError = res.error || "Failed to start recording"
                    }
                } catch (e) {
                    recordingService.lastError = "Failed to start recording"
                }
            }
        }
    }

    property Process stopProc: Process {
        command: ["python3", recordingService.scriptPath, "stop"]
        stdout: StdioCollector {
            onStreamFinished: {
                recordingService.busy = false
                var savedPath = ""
                try {
                    var res = JSON.parse(text.trim() || "{}")
                    savedPath = String(res.outputFile || "")
                } catch (e) {}
                recordingService.clearActiveState()
                if (savedPath && typeof recordingService.notifyCallback === "function") {
                    var fileName = savedPath.split("/").pop()
                    recordingService.notifyCallback({
                        appName: "Screen Recorder",
                        summary: "Recording Saved",
                        body: fileName,
                        appIcon: "actions/crop.svg"
                    })
                }
            }
        }
    }

    Component.onCompleted: refresh()

    function applyActiveState(st) {
        isRecording = true
        currentFile = String(st.outputFile || "")
        startedAt = Number(st.startedAt || (Date.now() / 1000))
        micInRecording = Boolean(st.mic)
        systemAudioInRecording = Boolean(st.systemAudio)
        elapsedSeconds = Math.max(0, Math.floor((Date.now() / 1000) - startedAt))
    }

    function clearActiveState() {
        isRecording = false
        currentFile = ""
        startedAt = 0
        elapsedSeconds = 0
        micInRecording = false
        systemAudioInRecording = false
    }

    function refresh() {
        detectProc.running = false
        detectProc.running = true
    }

    property int _regionPollCount: 0
    property Timer regionPollTimer: Timer {
        interval: 700
        repeat: true
        onTriggered: {
            recordingService._regionPollCount += 1
            recordingService.refresh()
            if (recordingService.isRecording || recordingService._regionPollCount >= 20) {
                stop()
                recordingService._regionPollCount = 0
            }
        }
    }

    function startRecording(mode, systemAudio, micConsent) {
        if (busy || isRecording)
            return
        if (!available) {
            lastError = "Install wf-recorder or gpu-screen-recorder to record."
            return
        }
        lastError = ""
        var dir = settingsService ? String(settingsService.recordingDir || "") : ""
        var quality = settingsService ? String(settingsService.recordingQuality || "standard") : "standard"
        var isRegion = mode === "region"
        var args = ["python3", scriptPath, "start", "--mode", isRegion ? "region" : "monitor", "--quality", quality === "high" ? "high" : "standard"]
        if (dir) {
            args.push("--output-dir")
            args.push(dir)
        }
        if (systemAudio)
            args.push("--system-audio")
        if (micConsent)
            args.push("--mic")
        if (isRegion) {
            Quickshell.execDetached(args)
            _regionPollCount = 0
            regionPollTimer.restart()
            return
        }
        busy = true
        startProc.running = false
        startProc.command = args
        startProc.running = true
    }

    function stopRecording() {
        if (busy || !isRecording)
            return
        busy = true
        stopProc.running = false
        stopProc.running = true
    }

    function toggleRecording() {
        if (isRecording) {
            stopRecording()
        } else {
            var sysAudio = settingsService ? Boolean(settingsService.recordingSystemAudio) : true
            // Never silently enable microphone recording from a generic shortcut unless explicitly consented in settings
            var mic = settingsService ? Boolean(settingsService.recordingMicAudio) : false
            startRecording("monitor", sysAudio, mic)
        }
    }
}
