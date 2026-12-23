import QtQuick
import "../design"
import Quickshell
import Quickshell.Io

QtObject {
    id: config

    readonly property string homeDir: Quickshell.env("HOME") || "/home"
    readonly property string quickshellDir: homeDir + "/.config/qs"
    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || (homeDir + "/.cache")) + "/qs"
    readonly property string assetsDir: quickshellDir + "/assets"
    readonly property string scriptsDir: quickshellDir + "/scripts"

    readonly property string iconsDir: assetsDir + "/icons"
    readonly property string distrosDir: assetsDir + "/distros"
    readonly property string defaultWallpaper: assetsDir + "/images/default-wallpaper.png"

    readonly property string defaultAppIcon: iconsDir + "/system/default-app.svg"

    readonly property int cornerRadius: {
        const value = parseInt(Quickshell.env("ROUNDED"), 10);
        return Number.isFinite(value) ? Math.max(0, Math.min(28, value)) : Tokens.radius.panelDefault;
    }
    readonly property string defaultFont: "Inter"
    readonly property string defaultFontMono: "JetBrainsMono Nerd Font"

    property string currentDistro: "arch"

    function getScript(scriptName) {
        return scriptsDir + "/" + scriptName;
    }

    function getDistroIcon(distroId) {
        var id = (distroId || currentDistro || "arch").toLowerCase();
        return "file://" + distrosDir + "/" + id + ".svg";
    }
}
