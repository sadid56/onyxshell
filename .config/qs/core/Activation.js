function focus(windows, appId) {
    if (!appId) return;
    const id = appId.replace(/\.desktop$/i, "").toLowerCase();
    for (const window of windows) {
        if (window.appId?.toLowerCase() === id) {
            window.activate();
            return;
        }
    }
}

function openNotification(windows, notification) {
    if (!notification) return;
    for (const action of notification.actions ?? []) {
        if (action.identifier === "default") {
            action.invoke();
            return;
        }
    }
    focus(windows, notification.desktopEntry || notification.appName);
}
