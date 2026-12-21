import QtQuick
import Quickshell

QtObject {
    id: paths

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string quickshellDir: home + "/.config/qs"
    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || (home + "/.cache")) + "/qs"
    readonly property string clipboard: quickshellDir + "/scripts/clipboard.py"
}
