const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const path = require("node:path");

function loadQmlJs(relPath) {
    const raw = fs.readFileSync(path.join(__dirname, "..", relPath), "utf8");
    const cleaned = raw.replace(/^\.pragma\s+library\s*\n/, "");
    const ctx = vm.createContext({});
    vm.runInContext(cleaned, ctx);
    return ctx;
}

const battery = loadQmlJs(".config/qs/core/BatteryLogic.js");
const state = loadQmlJs(".config/qs/core/StateLogic.js");
const privacy = loadQmlJs(".config/qs/core/PrivacyLogic.js");
const search = loadQmlJs(".config/qs/core/SearchUtils.js");

// 1. Battery threshold crossing, deduplication, hysteresis, skip-threshold, charging reset
{
    let st = battery.createState();
    // Discharging above 20% -> no alert
    let r = battery.evaluate(st, 25, true);
    assert.equal(r.alert, null);
    st = r.state;

    // Crosses 20% -> notifies once
    r = battery.evaluate(st, 20, true);
    assert.equal(r.alert.level, 20);
    assert.equal(r.alert.critical, false);
    st = r.state;

    // Stays at 20% -> deduplicated
    r = battery.evaluate(st, 20, true);
    assert.equal(r.alert, null);
    st = r.state;

    // Minor fluctuation 20 -> 21 -> 20 (below 20 + 3 hysteresis) -> must NOT re-trigger
    r = battery.evaluate(st, 21, true);
    assert.equal(r.alert, null);
    st = r.state;
    r = battery.evaluate(st, 20, true);
    assert.equal(r.alert, null);
    st = r.state;

    // Skip threshold 20% -> 4% directly -> notifies 5% critical and marks 10% as handled
    r = battery.evaluate(st, 4, true);
    assert.equal(r.alert.level, 5);
    assert.equal(r.alert.critical, true);
    assert.equal(r.state.notified[10], true);
    assert.equal(r.state.notified[5], true);
    st = r.state;

    // Repeated reading at 4% -> deduplicated
    r = battery.evaluate(st, 4, true);
    assert.equal(r.alert, null);
    st = r.state;

    // Charging past 23% resets all thresholds cleanly
    r = battery.evaluate(st, 25, false);
    assert.equal(r.alert, null);
    assert.equal(Object.keys(r.state.notified).length, 0);
    st = r.state;

    // New discharge cycle triggers 20% again
    r = battery.evaluate(st, 18, true);
    assert.equal(r.alert.level, 20);

    // Percent normalization (fraction 0..1 and integer 0..100)
    assert.equal(battery.normalizePercent(0.15), 15);
    assert.equal(battery.normalizePercent(5), 5);
    assert.equal(battery.normalizePercent(NaN), -1);
}

// 2. Shared state coordination: DND, Idle Inhibition, Gaming Mode power profile ownership
{
    assert.equal(state.computeEffectiveDnd(false, false, false), false);
    assert.equal(state.computeEffectiveDnd(true, false, false), true);
    assert.equal(state.computeEffectiveDnd(false, true, false), true);
    assert.equal(state.computeEffectiveDnd(false, false, true), true);
    // Disabling fullscreen DND while gaming DND is active keeps DND enabled
    assert.equal(state.computeEffectiveDnd(false, false, true), true);

    // Critical warnings bypass DND; ordinary toasts are suppressed
    assert.equal(state.shouldShowNotificationToast(true, true), true);
    assert.equal(state.shouldShowNotificationToast(true, false), false);
    assert.equal(state.shouldShowNotificationToast(false, false), true);

    // Shared idle inhibition ownership: Caffeine + Gaming Mode
    assert.equal(state.computeEffectiveIdleInhibit(false, false), false);
    assert.equal(state.computeEffectiveIdleInhibit(true, false), true);
    assert.equal(state.computeEffectiveIdleInhibit(false, true), true);
    assert.equal(state.computeEffectiveIdleInhibit(true, true), true);

    // Power profile restoration only when still owned by Gaming Mode
    assert.equal(state.shouldRestorePowerProfile(true, "balanced", "performance"), true);
    assert.equal(state.shouldRestorePowerProfile(true, "balanced", "power-saver"), false);
    assert.equal(state.shouldRestorePowerProfile(false, "balanced", "performance"), false);
    assert.equal(state.shouldRestorePowerProfile(true, "", "performance"), false);
}

// 3. Privacy indicators, audio device filtering, and per-app volume mixer grouping
{
    const nodes = [
        // Physical speaker sink
        { name: "alsa_output.pci", description: "Speakers", audio: {}, isSink: true, isStream: false, properties: { "media.class": "Audio/Sink" } },
        // Physical mic source
        { name: "alsa_input.usb", description: "USB Mic", audio: {}, isSink: false, isStream: false, properties: { "media.class": "Audio/Source" } },
        // Bluetooth headset mic
        { name: "bluez_input.headset", description: "BT Headset", audio: {}, isSink: false, isStream: false, properties: { "media.class": "Audio/Source", "device.bus": "bluetooth" } },
        // Monitor source (MUST be excluded from input devices!)
        { name: "alsa_output.pci.monitor", description: "Monitor of Speakers", audio: {}, isSink: false, isStream: false, properties: { "media.class": "Audio/Source" } },
        // Active microphone capture stream (Discord)
        { name: "discord-rec", audio: {}, isSink: false, isStream: true, state: "running", properties: { "media.class": "Stream/Input/Audio", "application.name": "Discord" } },
        // Suspended mic capture stream (MUST NOT trigger active mic indicator)
        { name: "obs-idle", audio: {}, isSink: false, isStream: true, state: "suspended", properties: { "media.class": "Stream/Input/Audio", "application.name": "OBS" } },
        // Loopback / cava monitor capture (MUST NOT trigger mic indicator!)
        { name: "cava", audio: {}, isSink: false, isStream: true, state: "running", properties: { "media.class": "Stream/Input/Audio", "application.name": "cava", "stream.capture.sink": "true" } },
        // Normal playback streams (2 Firefox tabs + 1 Spotify + 1 PipeWire infra)
        { name: "ff-1", audio: { volume: 0.8, muted: false }, isSink: true, isStream: true, properties: { "media.class": "Stream/Output/Audio", "application.name": "Firefox" } },
        { name: "ff-2", audio: { volume: 0.6, muted: false }, isSink: true, isStream: true, properties: { "media.class": "Stream/Output/Audio", "application.name": "Firefox" } },
        { name: "spotify", audio: { volume: 0.5, muted: false }, isSink: true, isStream: true, properties: { "media.class": "Stream/Output/Audio", "application.name": "Spotify" } },
        { name: "pw-infra", audio: { volume: 1.0, muted: false }, isSink: true, isStream: true, properties: { "media.class": "Stream/Output/Audio", "application.name": "wireplumber" } },
        // External WebRTC screen share capture
        { name: "chromium-share", isSink: false, isStream: true, state: "running", properties: { "media.class": "Stream/Input/Video", "application.name": "Chromium" } },
        // OnyxShell Overview ScreencopyView (MUST NOT trigger external screen share!)
        { name: "qs-overview", isSink: false, isStream: true, state: "running", properties: { "media.class": "Stream/Input/Video", "application.process.binary": "quickshell" } },
        // Webcam V4L2 node (MUST NOT trigger screen share!)
        { name: "v4l2_input.pci-webcam", isSink: false, isStream: false, state: "running", properties: { "media.class": "Video/Source", "device.api": "v4l2" } },
        // OnyxShell's own active wf-recorder stream
        { name: "wf-rec", isSink: false, isStream: true, state: "running", properties: { "media.class": "Stream/Input/Video", "application.process.binary": "wf-recorder" } },
        // Normal video playback (MUST NOT trigger screen share!)
        { name: "mpv-video", isSink: true, isStream: true, state: "running", properties: { "media.class": "Stream/Output/Video", "application.name": "mpv" } }
    ];

    // Mic capture detection: only Discord
    assert.deepEqual(Array.from(privacy.collectMicCaptureApps(nodes)), ["Discord"]);

    // Screen capture detection: Chromium only when ownRecordingActive with wf-recorder
    assert.deepEqual(Array.from(privacy.collectScreenCaptureApps(nodes, true, "wf-recorder")), ["Chromium"]);
    // When not ownRecordingActive, wf-recorder would also show as external capture
    assert.deepEqual(Array.from(privacy.collectScreenCaptureApps(nodes, false, "")), ["Chromium", "wf-rec"]);

    // Audio device filtering: monitor excluded from inputs
    const inputs = nodes.filter(n => privacy.isInputSourceDevice(n)).map(n => n.name);
    assert.deepEqual(inputs, ["alsa_input.usb", "bluez_input.headset"]);
    const outputs = nodes.filter(n => privacy.isOutputSinkDevice(n)).map(n => n.name);
    assert.deepEqual(outputs, ["alsa_output.pci"]);

    // Playback stream grouping: Firefox grouped (2 streams), Spotify (1), wireplumber excluded
    const groups = privacy.groupPlaybackStreams(nodes);
    assert.equal(groups.length, 2);
    assert.equal(groups[0].appName, "Firefox");
    assert.equal(groups[0].nodes.length, 2);
    assert.equal(groups[1].appName, "Spotify");
}

// 4. Reusable multi-field search filtering
{
    const items = [
        { keys: "SUPER + /", desc: "Keyboard Shortcuts Popup", group: "App launchers" },
        { keys: "SUPER + V", desc: "Clipboard History", group: "Clipboard" }
    ];
    assert.equal(search.filterByFields(items, "", ["keys", "desc"]).length, 2);
    assert.equal(search.filterByFields(items, "clip", ["keys", "desc", "group"]).length, 1);
    assert.equal(search.filterByFields(items, "super + /", ["keys", "desc"]).length, 1);
    assert.equal(search.filterByFields(items, "popup", item => [item.desc]).length, 1);
    assert.equal(search.filterByFields(items, "nomatch", ["keys", "desc"]).length, 0);
}

console.log("Logic tests passed");
