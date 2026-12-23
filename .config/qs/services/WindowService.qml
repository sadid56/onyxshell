import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

QtObject {
    id: service

    property var recent: []
    property var pendingMoves: ({})
    property int moveRevision: 0

    property Connections history: Connections {
        target: ToplevelManager

        function onActiveToplevelChanged() {
            const top = ToplevelManager.activeToplevel
            if (!top)
                return
            const live = ToplevelManager.toplevels.values
            service.recent = [top, ...service.recent.filter(item => item && item !== top && live.indexOf(item) !== -1)].slice(0, 32)
        }
    }

    function normalizeAddress(raw) {
        if (raw === undefined || raw === null)
            return ""
        const value = String(raw).trim().toLowerCase()
        if (/^0x[0-9a-f]+$/.test(value))
            return value
        if (/^[0-9a-f]+$/.test(value))
            return "0x" + value
        return ""
    }

    function moveWindowToWorkspace(address, workspaceId) {
        const cleanAddr = normalizeAddress(address)
        const targetWs = Number(workspaceId)
        if (!cleanAddr || !Number.isInteger(targetWs) || targetWs < 1 || targetWs > 9) {
            return false
        }

        const next = Object.assign({}, pendingMoves)
        next[cleanAddr] = targetWs
        pendingMoves = next
        moveRevision++

        const luaExpr = "hl.dispatch(hl.dsp.window.move({ workspace = " + targetWs + ", window = 'address:" + cleanAddr + "', follow = false }))"
        Quickshell.execDetached(["hyprctl", "eval", luaExpr])
        return true
    }

    function clearPendingMoves() {
        if (Object.keys(pendingMoves).length === 0)
            return
        pendingMoves = ({})
        moveRevision++
    }

    function windows(currentOnly) {
        void moveRevision
        const workspace = Hyprland.focusedWorkspace
        const active = ToplevelManager.activeToplevel
        const result = []
        for (const top of ToplevelManager.toplevels.values) {
            const client = top.HyprlandToplevel?.handle
            if (!client?.workspace)
                continue
            const address = normalizeAddress(client.address ?? client.lastIpcObject?.address)
            const pendingWs = address && pendingMoves[address] !== undefined ? pendingMoves[address] : null
            const wsId = pendingWs !== null ? pendingWs : client.workspace.id

            if (currentOnly && wsId !== workspace?.id)
                continue
            if (!currentOnly && wsId < 0)
                continue
            const info = client.lastIpcObject
            if (info?.hidden || (currentOnly && top.minimized))
                continue
            const rank = recent.indexOf(top)
            result.push({
                top,
                address,
                workspace: wsId,
                active: top === active,
                rank: top === active ? -1 : rank >= 0 ? rank : recent.length + (info?.focusHistoryID ?? 999 + result.length)
            })
        }
        if (!currentOnly) {
            return result.sort((a, b) => (a.workspace - b.workspace) || (a.rank - b.rank))
        }
        return result.sort((a, b) => a.rank - b.rank)
    }
}
