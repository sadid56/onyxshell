import QtQuick
import Quickshell.Wayland
import Quickshell.Hyprland

QtObject {
    id: service

    property var recent: []

    property Connections history: Connections {
        target: ToplevelManager

        function onActiveToplevelChanged() {
            const top = ToplevelManager.activeToplevel;
            if (!top) return;
            const live = ToplevelManager.toplevels.values;
            service.recent = [top, ...service.recent.filter(item => item && item !== top && live.indexOf(item) !== -1)].slice(0, 32);
        }
    }

    function windows(currentOnly) {
        const workspace = Hyprland.focusedWorkspace;
        const active = ToplevelManager.activeToplevel;
        const result = [];
        for (const top of ToplevelManager.toplevels.values) {
            const client = top.HyprlandToplevel?.handle;
            if (!client?.workspace) continue;
            if (currentOnly && client.workspace.id !== workspace?.id) continue;
            if (!currentOnly && client.workspace.id < 0) continue;
            const info = client.lastIpcObject;
            if (info?.hidden || (currentOnly && top.minimized)) continue;

            const rank = recent.indexOf(top);
            result.push({
                top,
                workspace: client.workspace.id,
                rank: top === active ? -1 : rank >= 0 ? rank : recent.length + (info?.focusHistoryID ?? 999 + result.length)
            });
        }
        return result.sort((a, b) => a.rank - b.rank);
    }
}
