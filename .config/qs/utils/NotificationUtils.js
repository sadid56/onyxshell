function snapshot(list) {
    if (!list || !list.length) return [];
    var copy = [];
    for (var i = 0; i < list.length; i++) {
        if (list[i]) copy.push(list[i]);
    }
    return copy;
}

function isMuted(settingsService, notification) {
    if (!settingsService || typeof settingsService.isAppMuted !== "function" || !notification) {
        return false;
    }
    if (settingsService.isAppMuted(notification)) return true;

    var keys = [notification.appName, notification.desktopEntry, notification.appIcon];
    for (var i = 0; i < keys.length; i++) {
        if (keys[i] && settingsService.isAppMuted(keys[i])) return true;
    }
    return false;
}
