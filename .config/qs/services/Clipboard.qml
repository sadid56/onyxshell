import QtQuick
import Quickshell
import Quickshell.Io
import "../core"

QtObject {
    id: root

    property Paths paths: Paths {}
    property list<string> entries: []
    property var imagePreviews: ({})
    property var pinnedEntries: []
    property bool sensitiveMode: false
    readonly property string watchScript: (Quickshell.env("HOME") || "") + "/.config/hypr/scripts/clipboard_watch.sh"

    function setSensitiveMode(enabled) {
        const next = !!enabled;
        sensitiveMode = next;
        Quickshell.execDetached([watchScript, next ? "pause" : "resume"]);
    }

    function toggleSensitiveMode() {
        setSensitiveMode(!sensitiveMode);
    }

    property var sensitiveStatusProc: Process {
        id: sensitiveStatusProc
        command: [root.watchScript, "status"]
        stdout: SplitParser {
            onRead: line => {
                root.sensitiveMode = line.trim() === "sensitive";
            }
        }
    }

    function isPinned(entryText) {
        if (!entryText) return false;
        const content = entryId(entryText);
        return root.pinnedEntries.indexOf(content) !== -1;
    }

    function togglePin(entryText) {
        if (!entryText) return;
        const content = entryId(entryText);
        var arr = root.pinnedEntries.slice();
        var idx = arr.indexOf(content);
        if (idx !== -1) {
            arr.splice(idx, 1);
        } else {
            arr.push(content);
        }
        root.pinnedEntries = arr;
        savePinned();
    }

    readonly property string cacheDir: (paths && paths.cacheDir) ? paths.cacheDir : ((Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/qs")
    readonly property string pinnedFilePath: cacheDir + "/pinned_clips.json"

    function savePinned() {
        var jsonStr = JSON.stringify({ ids: root.pinnedEntries });
        pinnedFile.setText(jsonStr);
    }

    property var pinnedFile: FileView {
        id: pinnedFile
        path: root.pinnedFilePath
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onSaveFailed: error => console.error("Clipboard pins save failed", error)
        onTextChanged: root.loadPins()
    }

    function loadPins() {
        const text = pinnedFile.text();
        if (!text) return;
        try {
            const data = JSON.parse(text);
            if (Array.isArray(data)) {
                if (!entries.length) return;
                pinnedEntries = entries.filter(line => data.includes(line.slice(line.indexOf("\t") + 1)))
                                       .map(line => entryId(line));
                savePinned();
            } else if (Array.isArray(data.ids)) {
                pinnedEntries = data.ids.filter(id => /^\d+$/.test(id));
            }
        } catch (error) {
            console.error("Invalid clipboard pins", error);
        }
    }

    function refresh() {
        if (readProc.running) {
            refreshTimer.restart();
            return;
        }
        readProc.running = true;
    }

    function entryId(entry) {
        return entry.split("\t", 1)[0];
    }

    function copyEntry(entry) {
        Quickshell.execDetached([paths.clipboard, "copy", entryId(entry)]);
    }

    function deleteEntry(entry) {
        if (isPinned(entry)) {
            togglePin(entry);
        }
        var arr = root.entries.slice();
        var idx = arr.indexOf(entry);
        if (idx !== -1) {
            arr.splice(idx, 1);
            root.entries = arr;
        }
        Quickshell.execDetached([paths.clipboard, "delete", entryId(entry)]);
        refreshTimer.restart();
    }

    function wipe() {
        if (!wipeProcess.running) wipeProcess.running = true;
    }

    property var wipeProcess: Process {
        id: wipeProcess
        command: [root.paths.clipboard, "wipe"]
        onExited: code => {
            if (code === 0) {
                root.entries = [];
                root.imagePreviews = ({});
                root.pinnedEntries = [];
                root.savePinned();
            } else {
                console.error("Clipboard wipe failed", code);
            }
            refreshTimer.restart();
        }
    }

    function getImagePreview(entry) {
        const path = imagePreviews[entryId(entry)];
        return path ? "file://" + path : "";
    }

    function isImageEntry(entry) {
        return /\[\[\s*binary data/.test(entry);
    }

    property var readProc: Process {
        id: readProc
        command: [root.paths.clipboard, "list"]

        stdout: SplitParser {
            onRead: line => {
                if (!line.trim()) return;
                const result = JSON.parse(line);
                if (result.entries) {
                    root.entries = result.entries;
                    root.loadPins();
                }
                if (result.images) root.imagePreviews = result.images;
            }
        }
    }

    property var clipboardConnection: Connections {
        target: Quickshell

        function onClipboardTextChanged() {
            if (!root.sensitiveMode) refreshTimer.restart();
        }
    }

    property var refreshTimer: Timer {
        id: refreshTimer
        interval: 300
        running: false
        repeat: false
        onTriggered: refresh()
    }

    Component.onCompleted: {
        sensitiveStatusProc.running = true;
        refresh();
    }
}
