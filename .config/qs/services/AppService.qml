import QtQuick
import Quickshell
import Quickshell.Io
import "../core"

Item {
    id: appService

    property var apps: []
    property var appsMap: ({})
    property bool isLoaded: false
    property bool isLoading: false

    signal appsReloaded

    property var resolvedIconMap: ({})

    Process {
        id: iconResolveProc
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text.trim())
                    if (!parsed || typeof parsed !== "object")
                        return
                    appService.resolvedIconMap = parsed
                    const updated = appService.apps.map(a => {
                        if (!a)
                            return a
                        const raw = a.rawIcon || ""
                        if (!raw || raw.startsWith("/") || raw.startsWith("file://") || raw.startsWith("image://"))
                            return a
                        const realUrl = parsed[raw]
                        if (!realUrl || realUrl === a.icon)
                            return a
                        return Object.assign({}, a, {
                            icon: realUrl
                        })
                    })
                    appService.apps = updated
                    appService.buildAppsMap(updated)
                    appService.appsReloaded()
                } catch (e) {}
            }
        }
    }

    function resolveThemeIcons(list) {
        const seen = {}
        const names = []
        for (let i = 0; i < list.length; i++) {
            const raw = list[i] ? (list[i].rawIcon || "") : ""
            if (!raw || raw.startsWith("/") || raw.startsWith("file://") || raw.startsWith("image://"))
                continue
            if (!seen[raw]) {
                seen[raw] = true
                names.push(raw)
            }
        }
        if (names.length === 0)
            return
        const script = Quickshell.env("HOME") + "/.config/qs/scripts/icon_themes.py";
        iconResolveProc.running = false
        iconResolveProc.command = ["python3", script, "resolve"].concat(names)
        iconResolveProc.running = true
    }

    function reloadApps() {
        if (!DesktopEntries.applications || !DesktopEntries.applications.values)
            return
        var list = DesktopEntries.applications.values
        var result = []

        for (var i = 0; i < list.length; i++) {
            var entry = list[i]
            if (!entry)
                continue
            if (entry.noDisplay)
                continue
            var name = entry.name ? entry.name.trim() : ""
            if (!name)
                continue
            var dId = entry.id ? entry.id.trim() : ""
            var exec = entry.execString ? entry.execString.trim() : ""
            var rawIcon = entry.icon ? entry.icon.trim() : ""
            var resolvedIcon = ""
            if (rawIcon) {
                if (rawIcon.indexOf("/") === 0) {
                    resolvedIcon = "file://" + rawIcon
                } else if (rawIcon.startsWith("file://") || rawIcon.startsWith("image://")) {
                    resolvedIcon = rawIcon
                } else if (appService.resolvedIconMap && appService.resolvedIconMap[rawIcon]) {
                    resolvedIcon = appService.resolvedIconMap[rawIcon]
                } else {
                    resolvedIcon = Quickshell.iconPath(rawIcon, true) || ""
                }
            }

            var comment = entry.comment ? entry.comment.trim() : (entry.genericName ? entry.genericName.trim() : "")
            var wmClass = entry.startupClass ? entry.startupClass.trim() : ""
            var cats = entry.categories ? Array.from(entry.categories) : ["Utilities"]

            result.push({
                desktopId: dId,
                name: name,
                exec: exec,
                icon: resolvedIcon,
                rawIcon: rawIcon,
                comment: comment,
                description: comment,
                wmClass: wmClass,
                categories: cats,
                entry: entry
            })
        }

        result.sort(function (a, b) {
            return a.name.localeCompare(b.name, undefined, {
                sensitivity: "base"
            })
        })

        appService.apps = result
        appService.buildAppsMap(result)
        appService.isLoaded = true
        appService.isLoading = false
        appService.appsReloaded()
        appService.resolveThemeIcons(result)
    }

    function buildAppsMap(list) {
        var map = {}
        for (var i = 0; i < list.length; i++) {
            var a = list[i]
            if (!a)
                continue
            var dId = (a.desktopId || "").toLowerCase().trim()
            var name = (a.name || "").toLowerCase().trim()
            var exec = (a.exec || "").toLowerCase().trim()
            var execBase = exec.split(/\s+/)[0].split("/").pop().toLowerCase()

            if (dId)
                map[dId] = a
            if (name && !map[name])
                map[name] = a
            if (execBase && !map[execBase])
                map[execBase] = a
        }
        appsMap = map
    }

    function refresh() {
        reloadApps()
    }

    function launchApp(app) {
        if (!app)
            return
        const entry = app.entry || (app.desktopId && DesktopEntries.byId(app.desktopId))
        if (entry)
            entry.execute()
    }

    function findApp(str) {
        if (!str || !apps || apps.length === 0)
            return null
        var key = String(str).toLowerCase().trim()
        if (appsMap && appsMap[key])
            return appsMap[key]
        var cleanKey = key.replace(/\.desktop$/i, "").replace(/[\s\-_.]/g, "")
        for (var i = 0; i < apps.length; i++) {
            var a = apps[i]
            if (!a)
                continue
            var dId = (a.desktopId || "").toLowerCase().replace(/\.desktop$/i, "").replace(/[\s\-_.]/g, "")
            var name = (a.name || "").toLowerCase().replace(/[\s\-_.]/g, "")
            var exec = (a.exec || "").toLowerCase().split(/\s+/)[0].split("/").pop().replace(/[\s\-_.]/g, "")
            if (dId === cleanKey || name === cleanKey || exec === cleanKey)
                return a
        }
        return null
    }

    Connections {
        target: DesktopEntries

        function onApplicationsChanged() {
            appService.reloadApps()
        }
    }

    Component.onCompleted: {
        reloadApps()
    }
}
