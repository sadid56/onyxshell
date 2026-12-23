import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: netRow
    spacing: Design.space.sm
    Layout.alignment: Qt.AlignVCenter

    property var theme: rootTheme
    property var sysStats

    readonly property bool wifiConnected: Boolean(
        sysStats
        && sysStats.networkSsid
        && sysStats.networkSsid !== "Disconnected"
        && sysStats.wifiSignal >= 0
    )

    function parseBytesPerSec(raw) {
        if (raw === null || raw === undefined) return 0;
        var s = raw.toString().trim().replace(/\/s$/i, "").trim();
        var match = s.match(/^([\d.]+)\s*([a-zA-Z]+)?$/);
        if (!match) return 0;

        var num = parseFloat(match[1]);
        if (!isFinite(num) || num <= 0) return 0;

        var unit = (match[2] || "B").toUpperCase();
        if (unit.startsWith("G")) return num * 1073741824;
        if (unit.startsWith("M")) return num * 1048576;
        if (unit.startsWith("K")) return num * 1024;
        return num;
    }

    function formatSpeed(raw) {
        var bytes = parseBytesPerSec(raw);
        if (bytes <= 0) return "0.0K";

        var kb = bytes / 1024;
        if (kb < 9.95) return kb.toFixed(1) + "K";
        if (kb < 999.5) return Math.round(kb) + "K";

        var mb = kb / 1024;
        if (mb < 9.95) return mb.toFixed(1) + "M";
        if (mb < 999.5) return Math.round(mb) + "M";

        var gb = mb / 1024;
        if (gb < 9.95) return gb.toFixed(1) + "G";
        return Math.round(gb) + "G";
    }

    function speedColor(raw) {
        var bytes = parseBytesPerSec(raw);
        var fallback = theme ? theme.getColor("onSurface") : "#ffffff";

        if (bytes >= 10 * 1048576) return "#ff1744";                      // >= 10 MB/s
        if (bytes >= 5 * 1048576) return theme.getColor("error");         // >= 5 MB/s
        if (bytes >= 1048576) return theme.getColor("tertiary");          // >= 1 MB/s
        if (bytes >= 500 * 1024) return theme.getColor("secondary");      // >= 500 KB/s
        if (bytes >= 100 * 1024) return theme.getColor("primary");        // >= 100 KB/s
        if (bytes >= 10 * 1024) return "#8be9fd";                         // >= 10 KB/s
        return fallback;
    }

    RowLayout {
        spacing: Design.space.xs
        Layout.alignment: Qt.AlignVCenter

        IconImage {
            implicitWidth: 11
            implicitHeight: 11
            source: shellConfig.getIcon("actions/arrow-down.svg")
            Layout.alignment: Qt.AlignVCenter
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: netDownText.color
            }
        }

        UI.Typography {
            id: netDownText
            theme: netRow.theme
            text: netRow.formatSpeed(netRow.sysStats?.networkDown)
            variant: "labelMedium"
            font.weight: Font.Bold
            Layout.preferredWidth: 38
            Layout.minimumWidth: 38
            Layout.maximumWidth: 38
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
            color: netRow.speedColor(netRow.sysStats?.networkDown)

            Behavior on color { ColorAnimation { duration: Design.motion.slow } }
        }
    }

    RowLayout {
        spacing: Design.space.xs
        Layout.alignment: Qt.AlignVCenter

        IconImage {
            implicitWidth: 11
            implicitHeight: 11
            source: shellConfig.getIcon("actions/arrow-up.svg")
            Layout.alignment: Qt.AlignVCenter
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: netUpText.color
            }
        }

        UI.Typography {
            id: netUpText
            theme: netRow.theme
            text: netRow.formatSpeed(netRow.sysStats?.networkUp)
            variant: "labelMedium"
            font.weight: Font.Bold
            Layout.preferredWidth: 38
            Layout.minimumWidth: 38
            Layout.maximumWidth: 38
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
            color: netRow.speedColor(netRow.sysStats?.networkUp)

            Behavior on color { ColorAnimation { duration: Design.motion.slow } }
        }
    }

    IconImage {
        id: wifiIcon
        implicitWidth: 16
        implicitHeight: 16
        Layout.alignment: Qt.AlignVCenter
        source: shellConfig.getWifiIcon(
            netRow.sysStats?.wifiSignal ?? -1,
            netRow.wifiConnected,
            true
        )
        layer.enabled: true
        layer.effect: MultiEffect {
            colorization: 1.0
            colorizationColor: netRow.wifiConnected
                ? netRow.theme.getColor("onSurface")
                : netRow.theme.getColor("error")
        }
    }
}