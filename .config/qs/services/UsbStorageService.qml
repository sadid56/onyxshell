import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: usbStorageService

    property var drives: []
    property bool available: false
    property bool busy: false
    property string busyTarget: ""
    property string lastError: ""
    property string lastMessage: ""

    readonly property int driveCount: drives ? drives.length : 0
    readonly property bool hasDrives: driveCount > 0
    readonly property string scriptPath: Quickshell.env("HOME") + "/.config/qs/scripts/usb_storage.py"

    property Timer refreshDebounce: Timer {
        interval: 250
        repeat: false
        onTriggered: usbStorageService.refresh()
    }

    // Event-driven hotplug monitor via udisksctl (zero polling)
    property Process udisksMonitor: Process {
        command: ["udisksctl", "monitor"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (line && (line.indexOf("/org/freedesktop/UDisks2/") !== -1 || line.indexOf("Added") !== -1 || line.indexOf("Removed") !== -1 || line.indexOf("MountPoints") !== -1)) {
                    refreshDebounce.restart();
                }
            }
        }
    }

    property Process listProc: Process {
        command: ["python3", usbStorageService.scriptPath, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var res = JSON.parse(text.trim() || "{}");
                    usbStorageService.available = Boolean(res.available);
                    usbStorageService.drives = res.drives || [];
                    if (!res.ok && res.error) {
                        usbStorageService.lastError = res.error;
                    }
                } catch (e) {}
            }
        }
    }

    property Process actionProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                usbStorageService.busy = false;
                usbStorageService.busyTarget = "";
                try {
                    var res = JSON.parse(text.trim() || "{}");
                    if (res.ok) {
                        usbStorageService.lastError = "";
                        usbStorageService.lastMessage = res.message || "";
                    } else {
                        usbStorageService.lastError = res.error || "Storage operation failed";
                    }
                } catch (e) {
                    usbStorageService.lastError = "Storage operation failed";
                }
                usbStorageService.refresh();
            }
        }
    }

    Component.onCompleted: refresh()

    function refresh() {
        listProc.running = false;
        listProc.running = true;
    }

    function runAction(action, path) {
        if (busy || !path) return;
        busy = true;
        busyTarget = path;
        lastError = "";
        lastMessage = "";
        actionProc.running = false;
        actionProc.command = ["python3", scriptPath, action, String(path)];
        actionProc.running = true;
    }

    function mountPartition(devPath) {
        runAction("mount", devPath);
    }

    function unmountPartition(devPath) {
        runAction("unmount", devPath);
    }

    function ejectDrive(diskPath) {
        runAction("eject", diskPath);
    }

    function openMountpoint(mountpoint) {
        if (!mountpoint) return;
        Quickshell.execDetached(["xdg-open", String(mountpoint)]);
    }
}
