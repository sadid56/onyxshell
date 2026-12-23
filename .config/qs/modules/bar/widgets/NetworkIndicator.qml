import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: netRow
    spacing: Tokens.space.sm
    Layout.alignment: Qt.AlignVCenter

    property var theme: UiDefaults.theme
    property var sysStats

    readonly property bool wifiConnected: Boolean(sysStats && sysStats.networkSsid && sysStats.networkSsid !== "Disconnected" && sysStats.wifiSignal >= 0)

    function parseBytesPerSec(raw) {
        if (raw === null || raw === undefined)
            return 0
        var s = raw.toString().trim().replace(/\/s$/i, "").trim()
        var match = s.match(/^([\d.]+)\s*([a-zA-Z]+)?$/)
        if (!match)
            return 0

        var num = parseFloat(match[1])
        if (!isFinite(num) || num <= 0)
            return 0

        var unit = (match[2] || "B").toUpperCase()
        if (unit.startsWith("G"))
            return num * 1073741824
        if (unit.startsWith("M"))
            return num * 1048576
        if (unit.startsWith("K"))
            return num * 1024
        return num
    }

    function formatSpeed(raw) {
        var bytes = parseBytesPerSec(raw)
        if (bytes <= 0)
            return "0.0K"

        var kb = bytes / 1024
        if (kb < 9.95)
            return kb.toFixed(1) + "K"
        if (kb < 999.5)
            return Math.round(kb) + "K"

        var mb = kb / 1024
        if (mb < 9.95)
            return mb.toFixed(1) + "M"
        if (mb < 999.5)
            return Math.round(mb) + "M"

        var gb = mb / 1024
        if (gb < 9.95)
            return gb.toFixed(1) + "G"
        return Math.round(gb) + "G"
    }

    function speedColor(raw) {
        var bytes = parseBytesPerSec(raw)
        var fallback = theme ? theme.getColor("onSurface") : Tokens.fallback.white

        if (bytes >= 10 * 1048576)
            return Tokens.fallback.networkPeak
        // >= 10 MB/s
        if (bytes >= 5 * 1048576)
            return theme.getColor("error")
        // >= 5 MB/s
        if (bytes >= 1048576)
            return theme.getColor("tertiary")
        // >= 1 MB/s
        if (bytes >= 500 * 1024)
            return theme.getColor("secondary")
        // >= 500 KB/s
        if (bytes >= 100 * 1024)
            return theme.getColor("primary")
        // >= 100 KB/s
        if (bytes >= 10 * 1024)
            return Tokens.fallback.networkLow
        // >= 10 KB/s
        return fallback
    }

    component Rate: RowLayout {
        id: rate
        required property string arrow
        required property string label
        required property color tint
        required property var theme
        spacing: Tokens.space.xs
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            size: Tokens.icon.networkArrow
            icon: rate.arrow
            color: rateText.color
        }
        UI.Typography {
            id: rateText
            theme: rate.theme
            text: rate.label
            variant: "labelMedium"
            font.weight: Font.Bold
            Layout.preferredWidth: Tokens.bar.network
            Layout.minimumWidth: Tokens.bar.network
            Layout.maximumWidth: Tokens.bar.network
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            color: rate.tint
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.slow
                }
            }
        }
    }

    Rate {
        theme: netRow.theme
        arrow: "actions/arrow-down.svg"
        label: netRow.formatSpeed(netRow.sysStats?.networkDown)
        tint: netRow.speedColor(netRow.sysStats?.networkDown)
    }
    Rate {
        theme: netRow.theme
        arrow: "actions/arrow-up.svg"
        label: netRow.formatSpeed(netRow.sysStats?.networkUp)
        tint: netRow.speedColor(netRow.sysStats?.networkUp)
    }
    UI.Icon {
        size: Tokens.icon.md
        icon: UiIcons.getWifiIcon(netRow.sysStats?.wifiSignal ?? -1, netRow.wifiConnected, true)
        color: netRow.theme.getColor(netRow.wifiConnected ? "onSurface" : "error")
    }
}
