function nodeProp(node, key) {
    if (!node || !node.properties) return "";
    var val = node.properties[key];
    return val !== undefined && val !== null ? String(val) : "";
}

function appDisplayName(node) {
    var name = nodeProp(node, "application.name")
        || nodeProp(node, "node.description")
        || nodeProp(node, "media.name")
        || (node && (node.description || node.nickname || node.name))
        || "";
    return String(name).trim();
}

function isOnyxShellNode(node) {
    var bin = nodeProp(node, "application.process.binary").toLowerCase();
    var app = nodeProp(node, "application.name").toLowerCase();
    var name = String((node && node.name) || "").toLowerCase();
    return bin === "quickshell" || bin === "qs"
        || app.indexOf("quickshell") !== -1 || app.indexOf("onyxshell") !== -1
        || name.indexOf("quickshell") !== -1;
}

function isInfrastructureAudioNode(node) {
    var bin = nodeProp(node, "application.process.binary").toLowerCase();
    var app = nodeProp(node, "application.name").toLowerCase();
    var name = String((node && node.name) || "").toLowerCase();
    var role = nodeProp(node, "media.role").toLowerCase();
    if (isOnyxShellNode(node)) return true;
    if (role === "notification" && app === "") return true;
    var infra = ["pipewire", "wireplumber", "xdg-desktop-portal", "speech-dispatcher", "gnome-shell", "kwin"];
    for (var i = 0; i < infra.length; i++) {
        if (bin === infra[i] || app === infra[i] || name.indexOf(infra[i]) === 0) return true;
    }
    return false;
}

function isMonitorSource(node) {
    if (!node) return false;
    var name = String(node.name || "").toLowerCase();
    var desc = String(node.description || "").toLowerCase();
    var mediaClass = nodeProp(node, "media.class").toLowerCase();
    if (name.indexOf(".monitor") !== -1) return true;
    if (desc.indexOf("monitor of ") === 0) return true;
    if (mediaClass.indexOf("monitor") !== -1) return true;
    if (nodeProp(node, "node.loopback") === "true") return true;
    return false;
}

function isOutputSinkDevice(node) {
    if (!node || !node.audio) return false;
    return Boolean(node.isSink && !node.isStream);
}

function isInputSourceDevice(node) {
    if (!node || !node.audio) return false;
    if (node.isSink || node.isStream) return false;
    if (isMonitorSource(node)) return false;
    return true;
}

function isAudioCaptureNode(node) {
    if (!node || !node.isStream) return false;
    var mediaClass = nodeProp(node, "media.class");
    if (mediaClass && mediaClass !== "Stream/Input/Audio") return false;
    if (!mediaClass && (node.isSink || !node.audio)) return false;
    if (isOnyxShellNode(node)) return false;

    // Exclude loopback / spectrum visualizers capturing speaker monitor rather than mic
    var captureSink = nodeProp(node, "stream.capture.sink").toLowerCase();
    if (captureSink === "true") return false;
    var target = nodeProp(node, "target.object").toLowerCase() + " " + nodeProp(node, "node.target").toLowerCase();
    if (target.indexOf(".monitor") !== -1) return false;

    var state = String(node.state || nodeProp(node, "node.state") || "").toLowerCase();
    if (state === "suspended" || state === "idle" || state === "error") return false;

    return true;
}

function isScreenCaptureNode(node, ownRecordingActive, ownBackend) {
    if (!node) return false;
    if (isOnyxShellNode(node)) return false;

    var mediaClass = nodeProp(node, "media.class");
    var name = String(node.name || "").toLowerCase();
    var app = nodeProp(node, "application.name").toLowerCase();
    var bin = nodeProp(node, "application.process.binary").toLowerCase();
    var role = nodeProp(node, "media.role").toLowerCase();

    // Ignore normal audio streams and video playback sinks
    if (mediaClass === "Stream/Output/Video" || mediaClass === "Video/Sink") return false;
    if (mediaClass.indexOf("Audio") !== -1) return false;

    // Ignore webcams / V4L2 camera devices
    if (name.indexOf("v4l2") !== -1 || role === "camera" || nodeProp(node, "device.api") === "v4l2") return false;

    var isVideoCapture = mediaClass === "Stream/Input/Video"
        || (mediaClass === "Video/Source" && (app.indexOf("portal") !== -1 || name.indexOf("xdg-desktop-portal") !== -1 || name.indexOf("screencast") !== -1));

    if (!isVideoCapture) return false;

    var state = String(node.state || nodeProp(node, "node.state") || "").toLowerCase();
    if (state === "suspended" || state === "idle" || state === "error") return false;

    // Exclude OnyxShell's own active recorder backend from external screen-share list
    if (ownRecordingActive && ownBackend) {
        var backendLower = String(ownBackend).toLowerCase();
        if (bin.indexOf(backendLower) !== -1 || app.indexOf(backendLower) !== -1 || name.indexOf(backendLower) !== -1) {
            return false;
        }
    }

    return true;
}

function collectMicCaptureApps(nodes) {
    var seen = {};
    var apps = [];
    if (!nodes) return apps;
    for (var i = 0; i < nodes.length; i++) {
        var n = nodes[i];
        if (!isAudioCaptureNode(n)) continue;
        var label = appDisplayName(n) || "Application";
        if (!seen[label]) {
            seen[label] = true;
            apps.push(label);
        }
    }
    apps.sort();
    return apps;
}

function collectScreenCaptureApps(nodes, ownRecordingActive, ownBackend) {
    var seen = {};
    var apps = [];
    if (!nodes) return apps;
    for (var i = 0; i < nodes.length; i++) {
        var n = nodes[i];
        if (!isScreenCaptureNode(n, ownRecordingActive, ownBackend)) continue;
        var label = appDisplayName(n) || "Screen Capture";
        if (label.toLowerCase().indexOf("xdg-desktop-portal") !== -1) {
            label = "Screen Share (Portal)";
        }
        if (!seen[label]) {
            seen[label] = true;
            apps.push(label);
        }
    }
    apps.sort();
    return apps;
}

function isAudioPlaybackStream(node) {
    if (!node || !node.isStream || !node.audio) return false;
    var mediaClass = nodeProp(node, "media.class");
    if (mediaClass && mediaClass !== "Stream/Output/Audio") return false;
    if (!mediaClass && !node.isSink) return false;
    if (isInfrastructureAudioNode(node)) return false;
    return true;
}

function groupPlaybackStreams(nodes) {
    var groupsMap = {};
    var groups = [];
    if (!nodes) return groups;

    for (var i = 0; i < nodes.length; i++) {
        var n = nodes[i];
        if (!isAudioPlaybackStream(n)) continue;

        var appName = appDisplayName(n) || "Application";
        var key = appName.toLowerCase();
        var iconName = nodeProp(n, "application.icon-name")
            || nodeProp(n, "application.process.binary")
            || key;

        if (!groupsMap[key]) {
            groupsMap[key] = {
                key: key,
                appName: appName,
                iconName: iconName,
                nodes: []
            };
            groups.push(groupsMap[key]);
        }
        groupsMap[key].nodes.push(n);
    }

    groups.sort(function(a, b) {
        return a.appName.localeCompare(b.appName);
    });
    return groups;
}
