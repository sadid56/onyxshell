import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: sysStatsRoot

    property var theme: rootTheme
    property var sysStats
    property var toggleNotifications: null
    property var toggleWifi: null
    property int notifCount: 0

    implicitHeight: 32
    implicitWidth: rowLayout.implicitWidth

    function pressureColor(value) {
        if (value >= 90) return sysStatsRoot.theme.getColor("error");
        if (value >= 70) return sysStatsRoot.theme.getColor("tertiary");
        if (value >= 50) return sysStatsRoot.theme.getColor("primary");
        return sysStatsRoot.theme.getColor("onSurface");
    }

    RowLayout {
        id: rowLayout
        anchors.fill: parent
        spacing: Design.space.md

        RowLayout {
            spacing: Design.space.tight
            Layout.alignment: Qt.AlignVCenter
            UI.Icon {
                size: Design.icon.md
                icon: shellConfig.getCpuIcon()
                color: sysStatsRoot.pressureColor(sysStatsRoot.sysStats.cpuUsage)
                Layout.alignment: Qt.AlignVCenter
                Behavior on color { ColorAnimation { duration: Design.motion.slow } }
            }
            UI.Typography {
                theme: sysStatsRoot.theme
                text: Math.round(sysStatsRoot.sysStats.cpuUsage) + "%"
                variant: "labelMedium"
                font.weight: Font.Bold
                font.letterSpacing: 0.5
                Layout.preferredWidth: 28
                Layout.minimumWidth: 28
                Layout.maximumWidth: 28
                horizontalAlignment: Text.AlignLeft
                color: sysStatsRoot.pressureColor(sysStatsRoot.sysStats.cpuUsage)
                Layout.alignment: Qt.AlignVCenter
                Behavior on color { ColorAnimation { duration: Design.motion.slow } }
            }
        }

        RowLayout {
            spacing: Design.space.tight
            Layout.alignment: Qt.AlignVCenter
            UI.Icon {
                size: Design.icon.md
                icon: shellConfig.getSwapIcon()
                color: sysStatsRoot.pressureColor(sysStatsRoot.sysStats.swapUsage || 0)
                Layout.alignment: Qt.AlignVCenter
                Behavior on color { ColorAnimation { duration: Design.motion.slow } }
            }
            UI.Typography {
                theme: sysStatsRoot.theme
                text: Math.round(sysStatsRoot.sysStats.swapUsage || 0) + "%"
                variant: "labelMedium"
                font.weight: Font.Bold
                font.letterSpacing: 0.5
                Layout.preferredWidth: 28
                Layout.minimumWidth: 28
                Layout.maximumWidth: 28
                horizontalAlignment: Text.AlignLeft
                color: sysStatsRoot.pressureColor(sysStatsRoot.sysStats.swapUsage || 0)
                Layout.alignment: Qt.AlignVCenter
                Behavior on color { ColorAnimation { duration: Design.motion.slow } }
            }
        }

        RowLayout {
            spacing: Design.space.tight
            Layout.alignment: Qt.AlignVCenter
            UI.Icon {
                size: Design.icon.md
                icon: shellConfig.getMemoryIcon()
                color: sysStatsRoot.pressureColor(sysStatsRoot.sysStats.memUsage)
                Layout.alignment: Qt.AlignVCenter
                Behavior on color { ColorAnimation { duration: Design.motion.slow } }
            }
            UI.Typography {
                theme: sysStatsRoot.theme
                text: Math.round(sysStatsRoot.sysStats.memUsage) + "%"
                variant: "labelMedium"
                font.weight: Font.Bold
                font.letterSpacing: 0.5
                Layout.preferredWidth: 28
                Layout.minimumWidth: 28
                Layout.maximumWidth: 28
                horizontalAlignment: Text.AlignLeft
                color: sysStatsRoot.pressureColor(sysStatsRoot.sysStats.memUsage)
                Layout.alignment: Qt.AlignVCenter
                Behavior on color { ColorAnimation { duration: Design.motion.slow } }
            }
        }

        RowLayout {
            spacing: Design.space.tight
            Layout.alignment: Qt.AlignVCenter

            UI.Icon {
                size: Design.icon.xl
                icon: shellConfig.getBatteryIcon(
                    sysStatsRoot.sysStats.batteryPercentage,
                    sysStatsRoot.sysStats.batteryIsCharging
                )
                color: sysStatsRoot.sysStats.batteryPercentage < 20
                    ? sysStatsRoot.theme.getColor("error")
                    : sysStatsRoot.theme.getColor("onSurface")
                Layout.alignment: Qt.AlignVCenter
            }

            UI.Typography {
                theme: sysStatsRoot.theme
                text: sysStatsRoot.sysStats.batteryPercentage + "%"
                variant: "labelMedium"
                font.weight: Font.Bold
                Layout.preferredWidth: 28
                Layout.minimumWidth: 28
                Layout.maximumWidth: 28
                horizontalAlignment: Text.AlignLeft
                color: sysStatsRoot.sysStats.batteryPercentage < 20
                    ? sysStatsRoot.theme.getColor("error")
                    : sysStatsRoot.theme.getColor("onSurface")
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
