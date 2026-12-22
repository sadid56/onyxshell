import QtQuick
import Quickshell
import Quickshell.Io
import "./components"

Item {
    id: settingsService

    // Appearance
    property string accentColor: "auto"
    property string iconTheme: "auto"
    property var availableIconThemes: []
    property bool iconThemeRestartNeeded: false
    property string cursorTheme: "auto"
    property var availableCursorThemes: []
    property int barHeight: 40
    property string barPosition: "top"
    property bool clock24h: false
    property int cornerRadius: (root?.shellConfig) ? root.shellConfig.cornerRadius : (parseInt(Quickshell.env("ROUNDED")) || 16)
    property string fontFamily: "Noto Sans"
    property string fontMono: "JetBrainsMono Nerd Font"
    property int fontSize: 12
    property int cursorSize: 24

    // Layout & Hyprland
    property int gapsIn: 5
    property int gapsOut: 8
    property bool blurEnabled: true
    property bool shadowsEnabled: true
    property bool animationsEnabled: true
    property bool allowTearing: true
    property int vrrMode: 1

    // Input & Display
    property bool naturalScroll: true
    property real touchpadSensitivity: 0.8
    property real scrollFactor: 1.0
    property int repeatRate: 50
    property int repeatDelay: 250
    property real monitorScale: 1.0

    // Idle & Power (minutes)
    property int idleDimMins: 3
    property int idleLockMins: 5
    property int idleSuspendMins: 30

    // Notifications
    property bool dndEnabled: false
    property bool fullscreenAutoDnd: true
    property bool batteryNotifications: true
    property var mutedApps: []
    property int notifTimeout: 5

    // Gaming Mode
    property bool gamingDisableAnimations: true
    property bool gamingDisableBlur: true
    property bool gamingDisableShadows: true
    property bool gamingAutoDnd: true
    property bool gamingIdleInhibit: true
    property bool gamingPerformanceProfile: false

    // Privacy Indicators
    property bool showMicIndicator: true
    property bool showScreenCaptureIndicator: true

    // Recording
    property string recordingDir: ""
    property bool recordingSystemAudio: true
    property bool recordingMicAudio: false
    property string recordingQuality: "standard"

    // Confirmed per-monitor refresh rate overrides { "DP-1": "2560x1440@144.00" }
    property var monitorModes: ({})

    readonly property string configDir: (root?.shellConfig)
        ? root.shellConfig.quickshellDir
        : (Quickshell.env("HOME") + "/.config/qs")
    readonly property string settingsFilePath: configDir + "/user_settings.json"
    readonly property string hyprOverridesPath: Quickshell.env("HOME") + "/.config/hypr/lua/overrides.lua"
    readonly property string hypridlePath: Quickshell.env("HOME") + "/.config/hypr/config/hypridle.conf"

    FileView {
        id: settingsFile
        path: settingsService.settingsFilePath
        watchChanges: true
        onFileChanged: reload()
        onSaveFailed: error => console.error("Settings save failed", error)
        onLoaded: loadSettings()
        onTextChanged: loadSettings()
    }

    FileView {
        id: hyprOverridesFile
        path: settingsService.hyprOverridesPath
        onSaved: Quickshell.execDetached(["hyprctl", "reload"])
        onSaveFailed: error => console.error("Hyprland settings save failed", error)
    }

    FileView {
        id: hypridleFile
        path: settingsService.hypridlePath
        onSaved: idleRestart.running = true
        onSaveFailed: error => console.error("Idle settings save failed", error)
    }

    Process {
        id: idleRestart
        command: [Quickshell.env("HOME") + "/.config/hypr/scripts/idle.sh", "reload"]
        onExited: code => {
            if (code !== 0) console.error("Failed to restart idle locking", code);
        }
    }

    Timer {
        id: hyprReloadDelay
        interval: 160
        repeat: false
        onTriggered: {
            hyprOverridesFile.setText(buildHyprOverridesLua());
        }
    }

    Timer {
        id: hypridleReloadDelay
        interval: 260
        repeat: false
        onTriggered: {
            hypridleFile.setText(buildHypridleConf());
        }
    }

    MutedAppsHelper { id: mutedHelper }

    property var rootTheme: null
    property bool isInternalSave: false

    Process {
        id: matugenProc
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.error("Matugen palette update failed", exitCode);
                return;
            }
            if (settingsService.rootTheme && typeof settingsService.rootTheme.reloadColors === "function") {
                settingsService.rootTheme.reloadColors();
            } else if (root?.rootTheme && typeof root.rootTheme.reloadColors === "function") {
                root.rootTheme.reloadColors();
            }
        }
    }

    Process {
        id: iconThemeListProc
        command: ["python3", settingsService.configDir + "/scripts/icon_themes.py", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text.trim());
                    if (Array.isArray(parsed)) settingsService.availableIconThemes = parsed;
                } catch (e) {}
            }
        }
    }

    Process {
        id: iconThemeApplyProc
        onExited: code => {
            if (code !== 0) console.error("Failed to apply icon theme", code);
        }
    }

    Process {
        id: cursorThemeListProc
        command: ["python3", settingsService.configDir + "/scripts/cursor_themes.py", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text.trim());
                    if (Array.isArray(parsed)) settingsService.availableCursorThemes = parsed;
                } catch (e) {}
            }
        }
    }

    Process {
        id: cursorThemeApplyProc
        onExited: code => {
            if (code !== 0) console.error("Failed to apply cursor theme", code);
        }
    }

    Component.onCompleted: {
        loadSettings();
        refreshIconThemes();
        refreshCursorThemes();
    }

    function isAppMuted(app) {
        return mutedHelper.isAppMuted(app, mutedApps);
    }

    function setMuteApp(app, isMuted) {
        mutedApps = mutedHelper.computeMutedApps(app, isMuted, mutedApps);
        saveSettings();
    }

    property var catppuccinPalette: ({
        "mauve": "#cba6f7",
        "lavender": "#b4befe",
        "blue": "#89b4fa",
        "sapphire": "#74c7ec",
        "sky": "#89dceb",
        "teal": "#94e2d5",
        "green": "#a6e3a1",
        "yellow": "#f9e2af",
        "peach": "#fab387",
        "maroon": "#eba0ac",
        "red": "#f38ba8",
        "pink": "#f5c2e7",
        "flamingo": "#f2cdcd",
        "rosewater": "#f5e0dc"
    })

    function getSettingsObject() {
        return {
            accentColor: settingsService.accentColor,
            iconTheme: settingsService.iconTheme,
            cursorTheme: settingsService.cursorTheme,
            barHeight: settingsService.barHeight,
            barPosition: settingsService.barPosition,
            clock24h: settingsService.clock24h,
            cornerRadius: settingsService.cornerRadius,
            fontFamily: settingsService.fontFamily,
            fontMono: settingsService.fontMono,
            fontSize: settingsService.fontSize,
            cursorSize: settingsService.cursorSize,
            gapsIn: settingsService.gapsIn,
            gapsOut: settingsService.gapsOut,
            blurEnabled: settingsService.blurEnabled,
            shadowsEnabled: settingsService.shadowsEnabled,
            animationsEnabled: settingsService.animationsEnabled,
            allowTearing: settingsService.allowTearing,
            vrrMode: settingsService.vrrMode,
            naturalScroll: settingsService.naturalScroll,
            touchpadSensitivity: settingsService.touchpadSensitivity,
            scrollFactor: settingsService.scrollFactor,
            repeatRate: settingsService.repeatRate,
            repeatDelay: settingsService.repeatDelay,
            monitorScale: settingsService.monitorScale,
            idleDimMins: settingsService.idleDimMins,
            idleLockMins: settingsService.idleLockMins,
            idleSuspendMins: settingsService.idleSuspendMins,
            dndEnabled: settingsService.dndEnabled,
            fullscreenAutoDnd: settingsService.fullscreenAutoDnd,
            batteryNotifications: settingsService.batteryNotifications,
            mutedApps: settingsService.mutedApps,
            notifTimeout: settingsService.notifTimeout,
            gamingDisableAnimations: settingsService.gamingDisableAnimations,
            gamingDisableBlur: settingsService.gamingDisableBlur,
            gamingDisableShadows: settingsService.gamingDisableShadows,
            gamingAutoDnd: settingsService.gamingAutoDnd,
            gamingIdleInhibit: settingsService.gamingIdleInhibit,
            gamingPerformanceProfile: settingsService.gamingPerformanceProfile,
            showMicIndicator: settingsService.showMicIndicator,
            showScreenCaptureIndicator: settingsService.showScreenCaptureIndicator,
            recordingDir: settingsService.recordingDir,
            recordingSystemAudio: settingsService.recordingSystemAudio,
            recordingMicAudio: settingsService.recordingMicAudio,
            recordingQuality: settingsService.recordingQuality,
            monitorModes: settingsService.monitorModes,
            catppuccinAccents: settingsService.catppuccinPalette
        };
    }

    function setMonitorMode(output, mode) {
        if (!output || !mode) return;
        if (!/^[A-Za-z0-9_.:-]+$/.test(output) || !/^\d+x\d+@\d+(?:\.\d+)?$/.test(mode)) return;
        var next = Object.assign({}, settingsService.monitorModes || {});
        next[output] = mode;
        settingsService.monitorModes = next;
        saveSettings(true, false);
    }

    function buildMonitorsLua() {
        var map = settingsService.monitorModes || {};
        var keys = Object.keys(map);
        if (keys.length === 0) return "{}";
        var entries = [];
        for (var i = 0; i < keys.length; i++) {
            var k = keys[i];
            var v = String(map[k] || "");
            if (/^[A-Za-z0-9_.:-]+$/.test(k) && /^\d+x\d+@\d+(?:\.\d+)?$/.test(v)) {
                entries.push('["' + k + '"] = "' + v + '"');
            }
        }
        return entries.length > 0 ? ("{ " + entries.join(", ") + " }") : "{}";
    }

    function buildHyprOverridesLua() {
        return [
            "-- Auto-generated by Onyxshell Settings UI",
            "return {",
            "    corner_radius = " + Math.round(settingsService.cornerRadius) + ",",
            "    cursor_size = " + Math.round(settingsService.cursorSize) + ",",
            "    cursor_theme = " + JSON.stringify(String(settingsService.cursorTheme || "auto")) + ",",
            "    gaps_in = " + Math.round(settingsService.gapsIn) + ",",
            "    gaps_out = " + Math.round(settingsService.gapsOut) + ",",
            "    blur_enabled = " + (settingsService.blurEnabled ? "true" : "false") + ",",
            "    animations_enabled = " + (settingsService.animationsEnabled ? "true" : "false") + ",",
            "    allow_tearing = " + (settingsService.allowTearing ? "true" : "false") + ",",
            "    vrr_mode = " + Math.round(settingsService.vrrMode) + ",",
            "    natural_scroll = " + (settingsService.naturalScroll ? "true" : "false") + ",",
            "    touchpad_sensitivity = " + Number(settingsService.touchpadSensitivity).toFixed(2) + ",",
            "    scroll_factor = " + Number(settingsService.scrollFactor).toFixed(2) + ",",
            "    repeat_rate = " + Math.round(settingsService.repeatRate) + ",",
            "    repeat_delay = " + Math.round(settingsService.repeatDelay) + ",",
            "    monitor_scale = " + Number(settingsService.monitorScale).toFixed(2) + ",",
            "    monitors = " + buildMonitorsLua() + ",",
            "}",
            ""
        ].join("\n");
    }

    function buildHypridleConf() {
        var dimSec = Math.max(30, Math.round(settingsService.idleDimMins * 60));
        var lockSec = Math.max(60, Math.round(settingsService.idleLockMins * 60));
        dimSec = Math.min(dimSec, lockSec - 30);
        var dpmsSec = lockSec + 30;
        var suspSec = Math.max(dpmsSec + 60, Math.round(settingsService.idleSuspendMins * 60));
        var acCheck = "~/.config/hypr/scripts/idle.sh battery";
        return [
            "general {",
            "    lock_cmd = hyprlock -c ~/.config/hypr/config/hyprlock.conf",
            "    before_sleep_cmd = ~/.config/hypr/scripts/idle.sh lock",
            "    after_sleep_cmd = hyprctl eval 'hl.dispatch(hl.dsp.dpms({ action = \"enable\" }))'",
            "    ignore_dbus_inhibit = false",
            "    ignore_systemd_inhibit = false",
            "}",
            "",
            "listener {",
            "    timeout = " + dimSec,
            "    on-timeout = brightnessctl -s set 10",
            "    on-resume = brightnessctl -r",
            "}",
            "",
            "listener {",
            "    timeout = " + dimSec,
            "    on-timeout = brightnessctl -sd rgb:kbd_backlight set 0",
            "    on-resume = brightnessctl -rd rgb:kbd_backlight",
            "}",
            "",
            "listener {",
            "    timeout = " + lockSec,
            "    on-timeout = ~/.config/hypr/scripts/idle.sh lock",
            "}",
            "",
            "listener {",
            "    timeout = " + dpmsSec,
            "    condition_cmd = " + acCheck,
            "    on-timeout = hyprctl eval 'hl.dispatch(hl.dsp.dpms({ action = \"disable\" }))'",
            "    on-resume = hyprctl eval 'hl.dispatch(hl.dsp.dpms({ action = \"enable\" }))' && brightnessctl -r",
            "}",
            "",
            "listener {",
            "    timeout = " + suspSec,
            "    condition_cmd = " + acCheck,
            "    on-timeout = systemctl suspend",
            "}",
            ""
        ].join("\n");
    }

    function resolveColor(val) {
        if (!val || val === "" || val === "auto") return "auto";
        var lower = String(val).toLowerCase().trim();
        if (catppuccinPalette[lower]) return catppuccinPalette[lower];
        return val;
    }

    function triggerMatugenUpdate(rawVal) {
        var hex = resolveColor(rawVal);
        const script = Quickshell.env("HOME") + "/.config/hypr/scripts/palette.sh";
        matugenProc.running = false;
        matugenProc.command = hex === "auto" ? [script, "auto"] : [script, "color", hex];
        matugenProc.running = true;
    }

    function applyAccentColor(hex) {
        settingsService.accentColor = (!hex || hex === "") ? "auto" : hex;
        saveSettings();
        triggerMatugenUpdate(settingsService.accentColor);
    }

    function refreshIconThemes() {
        iconThemeListProc.running = false;
        iconThemeListProc.running = true;
    }

    function applyIconTheme(themeId) {
        var next = (!themeId || themeId === "") ? "auto" : String(themeId);
        if (settingsService.iconTheme === next) return;
        settingsService.iconTheme = next;
        settingsService.iconThemeRestartNeeded = true;
        saveSettings(false, false);
        iconThemeApplyProc.running = false;
        iconThemeApplyProc.command = ["python3", settingsService.configDir + "/scripts/icon_themes.py", "apply", next];
        iconThemeApplyProc.running = true;
    }

    function restartShell() {
        var home = Quickshell.env("HOME") || "";
        Quickshell.execDetached(["sh", "-c", "pkill -x qs; sleep 0.2; exec '" + home + "/.config/hypr/scripts/start_qs.sh'"]);
    }

    function refreshCursorThemes() {
        cursorThemeListProc.running = false;
        cursorThemeListProc.running = true;
    }

    function applyCursorTheme(themeId) {
        var next = (!themeId || themeId === "") ? "auto" : String(themeId);
        settingsService.cursorTheme = next;
        saveSettings(true, false);
        cursorThemeApplyProc.running = false;
        cursorThemeApplyProc.command = ["python3", settingsService.configDir + "/scripts/cursor_themes.py", "apply", next, String(Math.round(settingsService.cursorSize || 24))];
        cursorThemeApplyProc.running = true;
    }

    function applyCursorSize(size) {
        var nextSize = Math.max(12, Math.min(64, Math.round(Number(size) || 24)));
        settingsService.cursorSize = nextSize;
        saveSettings(true, false);
        cursorThemeApplyProc.running = false;
        cursorThemeApplyProc.command = ["python3", settingsService.configDir + "/scripts/cursor_themes.py", "apply", String(settingsService.cursorTheme || "auto"), String(nextSize)];
        cursorThemeApplyProc.running = true;
    }

    function saveSettings(syncHyprland, syncIdle) {
        if (syncIdle) {
            idleDimMins = Math.max(1, Math.min(idleDimMins, idleLockMins - 1));
            idleSuspendMins = Math.max(idleSuspendMins, idleLockMins + 2);
        }
        isInternalSave = true;
        var str = JSON.stringify(getSettingsObject(), null, 2);
        settingsFile.setText(str);
        if (syncHyprland) {
            hyprReloadDelay.restart();
        }
        if (syncIdle) {
            hypridleReloadDelay.restart();
        }
        Qt.callLater(() => { isInternalSave = false; });
    }

    function resetToDefaults() {
        accentColor = "auto";
        iconTheme = "auto";
        iconThemeRestartNeeded = false;
        cursorTheme = "auto";
        barHeight = 40;
        barPosition = "top";
        clock24h = false;
        cornerRadius = 20;
        fontFamily = "Noto Sans";
        fontMono = "JetBrainsMono Nerd Font";
        fontSize = 12;
        cursorSize = 24;
        gapsIn = 5;
        gapsOut = 8;
        blurEnabled = true;
        shadowsEnabled = true;
        animationsEnabled = true;
        allowTearing = true;
        vrrMode = 1;
        naturalScroll = true;
        touchpadSensitivity = 0.8;
        scrollFactor = 1.0;
        repeatRate = 50;
        repeatDelay = 250;
        monitorScale = 1.0;
        idleDimMins = 3;
        idleLockMins = 5;
        idleSuspendMins = 30;
        dndEnabled = false;
        fullscreenAutoDnd = true;
        batteryNotifications = true;
        notifTimeout = 5;
        gamingDisableAnimations = true;
        gamingDisableBlur = true;
        gamingDisableShadows = true;
        gamingAutoDnd = true;
        gamingIdleInhibit = true;
        gamingPerformanceProfile = false;
        showMicIndicator = true;
        showScreenCaptureIndicator = true;
        recordingDir = "";
        recordingSystemAudio = true;
        recordingMicAudio = false;
        recordingQuality = "standard";
        monitorModes = ({});
        saveSettings(true, true);
        triggerMatugenUpdate("auto");
    }

    function loadFromJson(jsonStr) {
        try {
            var data = JSON.parse(jsonStr);
            var prevAccent = settingsService.accentColor;

            if (data.accentColor !== undefined) settingsService.accentColor = data.accentColor;
            if (data.iconTheme !== undefined && data.iconTheme !== "") settingsService.iconTheme = String(data.iconTheme);
            if (data.cursorTheme !== undefined && data.cursorTheme !== "") settingsService.cursorTheme = String(data.cursorTheme);
            if (data.barHeight !== undefined && data.barHeight > 0) settingsService.barHeight = data.barHeight;
            if (data.barPosition === "top" || data.barPosition === "bottom") settingsService.barPosition = data.barPosition;
            if (data.clock24h !== undefined) settingsService.clock24h = !!data.clock24h;
            if (data.cornerRadius !== undefined && data.cornerRadius >= 0) settingsService.cornerRadius = data.cornerRadius;
            if (data.fontFamily !== undefined && data.fontFamily !== "") settingsService.fontFamily = data.fontFamily;
            if (data.fontMono !== undefined && data.fontMono !== "") settingsService.fontMono = data.fontMono;
            if (data.fontSize !== undefined && data.fontSize > 0) settingsService.fontSize = data.fontSize;
            if (data.cursorSize !== undefined && data.cursorSize > 0) settingsService.cursorSize = data.cursorSize;
            if (data.gapsIn !== undefined && data.gapsIn >= 0) settingsService.gapsIn = data.gapsIn;
            if (data.gapsOut !== undefined && data.gapsOut >= 0) settingsService.gapsOut = data.gapsOut;
            if (data.blurEnabled !== undefined) settingsService.blurEnabled = !!data.blurEnabled;
            if (data.shadowsEnabled !== undefined) settingsService.shadowsEnabled = !!data.shadowsEnabled;
            if (data.animationsEnabled !== undefined) settingsService.animationsEnabled = !!data.animationsEnabled;
            if (data.allowTearing !== undefined) settingsService.allowTearing = !!data.allowTearing;
            if (data.vrrMode !== undefined) settingsService.vrrMode = data.vrrMode;
            if (data.naturalScroll !== undefined) settingsService.naturalScroll = !!data.naturalScroll;
            if (data.touchpadSensitivity !== undefined) settingsService.touchpadSensitivity = Number(data.touchpadSensitivity);
            if (data.scrollFactor !== undefined && data.scrollFactor > 0) settingsService.scrollFactor = Number(data.scrollFactor);
            if (data.repeatRate !== undefined && data.repeatRate > 0) settingsService.repeatRate = data.repeatRate;
            if (data.repeatDelay !== undefined && data.repeatDelay > 0) settingsService.repeatDelay = data.repeatDelay;
            if (data.monitorScale !== undefined && data.monitorScale > 0) settingsService.monitorScale = Number(data.monitorScale);
            if (data.idleDimMins !== undefined && data.idleDimMins > 0) settingsService.idleDimMins = data.idleDimMins;
            if (data.idleLockMins !== undefined && data.idleLockMins > 0) settingsService.idleLockMins = data.idleLockMins;
            if (data.idleSuspendMins !== undefined && data.idleSuspendMins > 0) settingsService.idleSuspendMins = data.idleSuspendMins;
            if (data.dndEnabled !== undefined) settingsService.dndEnabled = !!data.dndEnabled;
            if (data.fullscreenAutoDnd !== undefined) settingsService.fullscreenAutoDnd = !!data.fullscreenAutoDnd;
            if (data.batteryNotifications !== undefined) settingsService.batteryNotifications = !!data.batteryNotifications;
            if (Array.isArray(data.mutedApps)) settingsService.mutedApps = data.mutedApps;
            if (data.notifTimeout !== undefined) settingsService.notifTimeout = data.notifTimeout;
            if (data.gamingDisableAnimations !== undefined) settingsService.gamingDisableAnimations = !!data.gamingDisableAnimations;
            if (data.gamingDisableBlur !== undefined) settingsService.gamingDisableBlur = !!data.gamingDisableBlur;
            if (data.gamingDisableShadows !== undefined) settingsService.gamingDisableShadows = !!data.gamingDisableShadows;
            if (data.gamingAutoDnd !== undefined) settingsService.gamingAutoDnd = !!data.gamingAutoDnd;
            if (data.gamingIdleInhibit !== undefined) settingsService.gamingIdleInhibit = !!data.gamingIdleInhibit;
            if (data.gamingPerformanceProfile !== undefined) settingsService.gamingPerformanceProfile = !!data.gamingPerformanceProfile;
            if (data.showMicIndicator !== undefined) settingsService.showMicIndicator = !!data.showMicIndicator;
            if (data.showScreenCaptureIndicator !== undefined) settingsService.showScreenCaptureIndicator = !!data.showScreenCaptureIndicator;
            if (data.recordingDir !== undefined) settingsService.recordingDir = String(data.recordingDir || "");
            if (data.recordingSystemAudio !== undefined) settingsService.recordingSystemAudio = !!data.recordingSystemAudio;
            if (data.recordingMicAudio !== undefined) settingsService.recordingMicAudio = !!data.recordingMicAudio;
            if (data.recordingQuality === "high" || data.recordingQuality === "standard") settingsService.recordingQuality = data.recordingQuality;
            if (data.monitorModes && typeof data.monitorModes === "object") settingsService.monitorModes = data.monitorModes;
            if (data.catppuccinAccents && typeof data.catppuccinAccents === "object") {
                settingsService.catppuccinPalette = Object.assign({}, settingsService.catppuccinPalette, data.catppuccinAccents);
            }

            if (!isInternalSave && data.accentColor !== undefined && data.accentColor !== prevAccent) {
                triggerMatugenUpdate(data.accentColor);
            }
        } catch (e) {}
    }

    function loadSettings() {
        var fileText = "";
        try {
            fileText = settingsFile.text();
        } catch (e) {}

        if (fileText && fileText.trim().length > 0) {
            loadFromJson(fileText);
        }
    }
}
