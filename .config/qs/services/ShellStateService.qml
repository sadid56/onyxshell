import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.UPower
import "../core/StateLogic.js" as StateLogic

QtObject {
    id: stateService

    property var settingsService: null
    property bool manualDndOverride: false
    property bool manualCaffeine: false
    property int caffeineElapsedSeconds: 0
    property bool gamingMode: false
    readonly property bool caffeineEnabled: manualCaffeine
    readonly property string caffeineDurationText: {
        const total = Math.max(0, caffeineElapsedSeconds)
        const h = Math.floor(total / 3600)
        const m = Math.floor((total % 3600) / 60)
        const s = total % 60
        const pad = n => (n < 10 ? "0" : "") + n
        return h > 0 ? (h + ":" + pad(m) + ":" + pad(s)) : (pad(m) + ":" + pad(s))
    }
    property var _caffeineTimer: Timer {
        interval: 1000
        repeat: true
        running: stateService.manualCaffeine
        onTriggered: stateService.caffeineElapsedSeconds += 1
    }
    readonly property bool gamingModeEnabled: gamingMode
    property bool _gamingOwnedPowerProfile: false
    property string _previousPowerProfile: ""

    readonly property string runtimeDir: {
        const xdg = Quickshell.env("XDG_RUNTIME_DIR") || "/tmp";
        const sig = Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || ""
        return sig ? (xdg + "/hypr/" + sig) : xdg
    }
    readonly property string gamingStatePath: runtimeDir + "/onyx-gaming.json"

    readonly property bool hasFullscreenWindow: {
        const workspaces = Hyprland.workspaces ? Hyprland.workspaces.values : []
        for (let i = 0; i < workspaces.length; i++) {
            const ws = workspaces[i]
            if (ws && Boolean(ws.hasfullscreen || ws.hasFullscreen))
                return true
        }
        const tops = ToplevelManager.toplevels ? ToplevelManager.toplevels.values : []
        for (let j = 0; j < tops.length; j++) {
            if (tops[j] && tops[j].fullscreen)
                return true
        }
        return false
    }

    readonly property bool manualDnd: manualDndOverride || Boolean(settingsService && settingsService.dndEnabled)
    readonly property bool fullscreenDnd: Boolean(settingsService && settingsService.fullscreenAutoDnd && hasFullscreenWindow)
    readonly property bool gamingModeDnd: Boolean(gamingMode && (!settingsService || settingsService.gamingAutoDnd !== false))
    readonly property bool effectiveDnd: StateLogic.computeEffectiveDnd(manualDnd, fullscreenDnd, gamingModeDnd)

    readonly property bool gamingModeInhibit: Boolean(gamingMode && (!settingsService || settingsService.gamingIdleInhibit !== false))
    readonly property bool effectiveIdleInhibit: StateLogic.computeEffectiveIdleInhibit(manualCaffeine, gamingModeInhibit)

    readonly property bool effectiveAnimationsEnabled: {
        const userAnim = settingsService ? settingsService.animationsEnabled : true
        if (gamingMode && (!settingsService || settingsService.gamingDisableAnimations !== false)) {
            return false
        }
        return userAnim
    }

    readonly property bool effectiveShadowsEnabled: {
        const userShadows = settingsService ? settingsService.shadowsEnabled : true
        if (gamingMode && (!settingsService || settingsService.gamingDisableShadows !== false)) {
            return false
        }
        return userShadows
    }

    function currentPowerProfileName() {
        if (PowerProfiles.profile === PowerProfile.Performance)
            return "performance"
        if (PowerProfiles.profile === PowerProfile.PowerSaver)
            return "power-saver"
        if (PowerProfiles.profile === PowerProfile.Balanced)
            return "balanced"
        return ""
    }

    function applyPowerProfile(name) {
        if (name === "performance" && PowerProfiles.hasPerformanceProfile) {
            PowerProfiles.profile = PowerProfile.Performance
            return true
        }
        if (name === "power-saver") {
            PowerProfiles.profile = PowerProfile.PowerSaver
            return true
        }
        if (name === "balanced") {
            PowerProfiles.profile = PowerProfile.Balanced
            return true
        }
        return false
    }

    function applyGamingCompositorOverrides(enable) {
        const cfg = settingsService
        if (enable) {
            const disableAnim = !cfg || cfg.gamingDisableAnimations !== false
            const disableBlur = !cfg || cfg.gamingDisableBlur !== false
            const disableShadows = !cfg || cfg.gamingDisableShadows !== false
            const parts = []
            if (disableAnim)
                parts.push("animations = { enabled = false }")
            if (disableBlur || disableShadows) {
                const dec = []
                if (disableBlur)
                    dec.push("blur = { enabled = false }")
                if (disableShadows)
                    dec.push("shadow = { enabled = false }")
                parts.push("decoration = { " + dec.join(", ") + " }")
            }
            if (parts.length > 0) {
                Quickshell.execDetached(["hyprctl", "eval", "hl.config({ " + parts.join(", ") + " })"])
            }
        } else {
            const animVal = (cfg ? cfg.animationsEnabled : true) ? "true" : "false"
            const blurVal = (cfg ? cfg.blurEnabled : true) ? "true" : "false"
            Quickshell.execDetached(["hyprctl", "eval", "hl.config({ animations = { enabled = " + animVal + " }, decoration = { blur = { enabled = " + blurVal + " }, shadow = { enabled = true } } })"])
        }
    }

    function persistGamingState() {
        gamingStateFile.setText(JSON.stringify({
            active: gamingMode,
            ownedPowerProfile: _gamingOwnedPowerProfile,
            previousPowerProfile: _previousPowerProfile
        }))
    }

    function setGamingMode(enabled) {
        const next = !!enabled
        if (next === gamingMode)
            return
        if (next) {
            _gamingOwnedPowerProfile = false
            _previousPowerProfile = ""
            if (Boolean(settingsService && settingsService.gamingPerformanceProfile) && PowerProfiles.hasPerformanceProfile) {
                const prev = currentPowerProfileName()
                if (prev && prev !== "performance") {
                    _previousPowerProfile = prev
                    _gamingOwnedPowerProfile = applyPowerProfile("performance")
                }
            }
            gamingMode = true
            applyGamingCompositorOverrides(true)
            persistGamingState()
        } else {
            gamingMode = false
            applyGamingCompositorOverrides(false)
            if (StateLogic.shouldRestorePowerProfile(_gamingOwnedPowerProfile, _previousPowerProfile, currentPowerProfileName())) {
                applyPowerProfile(_previousPowerProfile)
            }
            _gamingOwnedPowerProfile = false
            _previousPowerProfile = ""
            persistGamingState()
        }
    }

    function toggleGamingMode() {
        setGamingMode(!gamingMode)
    }

    function toggleCaffeine() {
        manualCaffeine = !manualCaffeine
        caffeineElapsedSeconds = 0
    }

    property var gamingStateFile: FileView {
        id: gamingStateFile
        path: stateService.gamingStatePath
        printErrors: false
        onLoaded: {
            const raw = text().trim()
            if (!raw)
                return
            try {
                const data = JSON.parse(raw)
                if (data && data.active === true) {
                    stateService._gamingOwnedPowerProfile = !!data.ownedPowerProfile
                    stateService._previousPowerProfile = data.previousPowerProfile || ""
                    stateService.gamingMode = true
                    stateService.applyGamingCompositorOverrides(true)
                }
            } catch (e) {}
        }
    }
}
