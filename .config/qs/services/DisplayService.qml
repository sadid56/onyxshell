import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: displayService

    property var settingsService: null

    property var monitors: []
    property bool loading: false
    property string lastError: ""

    property bool awaitingConfirmation: false
    property string pendingOutput: ""
    property string pendingMode: ""
    property string previousMode: ""
    property int remainingSeconds: 0

    readonly property string scriptPath: Quickshell.env("HOME") + "/.config/qs/scripts/display_modes.py"

    property Process listProc: Process {
        command: ["python3", displayService.scriptPath, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                displayService.loading = false;
                try {
                    var res = JSON.parse(text.trim() || "{}");
                    if (res.ok) {
                        displayService.monitors = res.monitors || [];
                        displayService.lastError = "";
                    } else {
                        displayService.lastError = res.error || "Unable to read monitors";
                    }
                } catch (e) {
                    displayService.lastError = "Failed to parse monitor list";
                }
            }
        }
    }

    property Process applyProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var res = JSON.parse(text.trim() || "{}");
                    if (res.ok) {
                        displayService.pendingOutput = res.output || "";
                        displayService.pendingMode = res.appliedMode || "";
                        displayService.previousMode = res.previousMode || "";
                        displayService.remainingSeconds = res.timeout || 15;
                        displayService.awaitingConfirmation = true;
                        displayService.lastError = "";
                        countdownTimer.restart();
                    } else {
                        displayService.lastError = res.error || "Failed to switch refresh rate";
                    }
                } catch (e) {
                    displayService.lastError = "Failed to switch refresh rate";
                }
            }
        }
    }

    property Process confirmProc: Process {
        command: ["python3", displayService.scriptPath, "confirm"]
        onExited: displayService.refresh()
    }

    property Process revertProc: Process {
        command: ["python3", displayService.scriptPath, "revert"]
        onExited: displayService.refresh()
    }

    property Timer countdownTimer: Timer {
        interval: 1000
        repeat: true
        running: false
        onTriggered: {
            if (displayService.remainingSeconds > 1) {
                displayService.remainingSeconds -= 1;
            } else {
                stop();
                displayService.awaitingConfirmation = false;
                displayService.pendingOutput = "";
                displayService.pendingMode = "";
                displayService.previousMode = "";
                displayService.refresh();
            }
        }
    }

    function refresh() {
        loading = true;
        listProc.running = false;
        listProc.running = true;
    }

    function applyRefreshRate(output, mode) {
        if (!output || !mode) return;
        lastError = "";
        applyProc.running = false;
        applyProc.command = ["python3", scriptPath, "apply", String(output), String(mode)];
        applyProc.running = true;
    }

    function confirmChange() {
        if (!awaitingConfirmation) return;
        var out = pendingOutput;
        var mode = pendingMode;
        countdownTimer.stop();
        awaitingConfirmation = false;
        pendingOutput = "";
        pendingMode = "";
        previousMode = "";

        confirmProc.running = false;
        confirmProc.running = true;

        if (settingsService && out && mode && typeof settingsService.setMonitorMode === "function") {
            settingsService.setMonitorMode(out, mode);
        }
    }

    function revertChange() {
        countdownTimer.stop();
        awaitingConfirmation = false;
        pendingOutput = "";
        pendingMode = "";
        previousMode = "";
        revertProc.running = false;
        revertProc.running = true;
    }
}
