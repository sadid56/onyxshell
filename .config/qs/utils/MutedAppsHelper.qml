import QtQuick

QtObject {
    id: mutedHelper

    function normalize(value) {
        return String(value || "").toLowerCase().trim().replace(/\.desktop$/i, "").replace(/[_\-\s]+/g, "")
    }

    function matches(a, b) {
        var lowerA = String(a || "").toLowerCase().trim()
        var lowerB = String(b || "").toLowerCase().trim()
        if (!lowerA || !lowerB)
            return false
        var cleanA = normalize(lowerA)
        var cleanB = normalize(lowerB)
        if (lowerA === lowerB || cleanA === cleanB)
            return true
        if (cleanB.length >= 3 && cleanA.indexOf(cleanB) !== -1)
            return true
        if (cleanA.length >= 3 && cleanB.indexOf(cleanA) !== -1)
            return true
        return lowerA.indexOf(lowerB) !== -1 || lowerB.indexOf(lowerA) !== -1
    }

    function isAppMuted(app, mutedApps) {
        if (!app || !mutedApps || mutedApps.length === 0)
            return false
        if (typeof app === "object") {
            var fields = [app.appName, app.applicationName, app.desktopEntry, app.appIcon, app.icon, app.id, app.name]
            if (Array.isArray(app.aliases))
                fields = fields.concat(app.aliases)
            for (var j = 0; j < fields.length; j++) {
                if (fields[j] && isAppMuted(fields[j], mutedApps))
                    return true
            }
            return false
        }
        for (var i = 0; i < mutedApps.length; i++) {
            if (matches(app, mutedApps[i]))
                return true
        }
        return false
    }

    function computeMutedApps(app, isMuted, currentMuted) {
        if (!app)
            return currentMuted || []
        var keys = []
        if (typeof app === "object") {
            if (app.id)
                keys.push(app.id)
            if (app.desktopId)
                keys.push(app.desktopId)
            if (app.name)
                keys.push(app.name)
            if (Array.isArray(app.aliases)) {
                for (var a = 0; a < app.aliases.length; a++) {
                    if (app.aliases[a])
                        keys.push(app.aliases[a])
                }
            }
        } else {
            keys.push(String(app))
        }

        var arr = currentMuted ? currentMuted.slice() : []
        for (var k = 0; k < keys.length; k++) {
            var targetKey = keys[k]
            if (isMuted) {
                var exists = false
                for (var i = 0; i < arr.length; i++) {
                    if (matches(arr[i], targetKey)) {
                        exists = true
                        break
                    }
                }
                if (!exists)
                    arr.push(String(targetKey).toLowerCase().trim())
            } else {
                var next = []
                for (var j = 0; j < arr.length; j++) {
                    if (!matches(arr[j], targetKey))
                        next.push(arr[j])
                }
                arr = next
            }
        }
        return arr
    }
}
