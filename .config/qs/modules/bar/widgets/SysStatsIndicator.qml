import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: sysStatsRoot

    property var theme: UiDefaults.theme
    property var sysStats

    implicitHeight: Tokens.targetSize
    implicitWidth: rowLayout.implicitWidth

    function pressureColor(value) {
        if (value >= 90)
            return sysStatsRoot.theme.getColor("error")
        if (value >= 70)
            return sysStatsRoot.theme.getColor("tertiary")
        if (value >= 50)
            return sysStatsRoot.theme.getColor("primary")
        return sysStatsRoot.theme.getColor("onSurface")
    }

    component Stat: RowLayout {
        id: stat
        required property var theme
        required property string icon
        required property real value
        required property color tint
        property bool battery: false
        spacing: Tokens.space.tight
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            size: stat.battery ? Tokens.icon.xl : Tokens.icon.md
            icon: stat.icon
            color: stat.tint
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.slow
                }
            }
        }
        UI.Typography {
            theme: stat.theme
            text: Math.round(stat.value) + "%"
            variant: "labelMedium"
            font.weight: Font.Bold
            font.letterSpacing: stat.battery ? 0 : 0.5
            Layout.preferredWidth: Tokens.bar.stat
            Layout.minimumWidth: Tokens.bar.stat
            Layout.maximumWidth: Tokens.bar.stat
            horizontalAlignment: Text.AlignLeft
            color: stat.tint
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.slow
                }
            }
        }
    }

    RowLayout {
        id: rowLayout
        anchors.fill: parent
        spacing: Tokens.space.md

        Stat {
            theme: sysStatsRoot.theme
            icon: UiIcons.getCpuIcon()
            value: sysStatsRoot.sysStats?.cpuUsage ?? 0
            tint: sysStatsRoot.pressureColor(value)
        }
        Stat {
            theme: sysStatsRoot.theme
            icon: UiIcons.getSwapIcon()
            value: sysStatsRoot.sysStats?.swapUsage ?? 0
            tint: sysStatsRoot.pressureColor(value)
        }
        Stat {
            theme: sysStatsRoot.theme
            icon: UiIcons.getMemoryIcon()
            value: sysStatsRoot.sysStats?.memUsage ?? 0
            tint: sysStatsRoot.pressureColor(value)
        }
        Stat {
            theme: sysStatsRoot.theme
            battery: true
            icon: UiIcons.getBatteryIcon(value, sysStatsRoot.sysStats?.batteryIsCharging ?? false)
            value: sysStatsRoot.sysStats?.batteryPercentage ?? 100
            tint: sysStatsRoot.theme.getColor(value < 20 ? "error" : "onSurface")
        }
    }
}
