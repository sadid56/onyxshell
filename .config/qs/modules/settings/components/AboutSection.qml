import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: aboutRoot
    Layout.fillWidth: true
    spacing: Design.space.xl

    property var theme: rootTheme
    property var sysStats

    property string osName: "Arch Linux"
    property string kernelVersion: ""
    property string hostName: ""
    property string cpuModel: ""
    property string uptimeText: ""

    FileView {
        id: osReleaseFile
        path: "/etc/os-release"
        onLoaded: {
            var m = text().match(/^PRETTY_NAME="?([^"\n]+)"?/m);
            if (m) aboutRoot.osName = m[1];
        }
    }

    FileView {
        id: kernelFile
        path: "/proc/sys/kernel/osrelease"
        onLoaded: aboutRoot.kernelVersion = text().trim()
    }

    FileView {
        id: hostnameFile
        path: "/proc/sys/kernel/hostname"
        onLoaded: aboutRoot.hostName = text().trim()
    }

    FileView {
        id: cpuinfoFile
        path: "/proc/cpuinfo"
        onLoaded: {
            var m = text().match(/^model name\s*:\s*(.+)$/m);
            if (m) aboutRoot.cpuModel = m[1].trim();
        }
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: {
            var mins = Math.floor(parseFloat(text()) / 60);
            var days = Math.floor(mins / 1440);
            var hrs = Math.floor(mins / 60) % 24;
            aboutRoot.uptimeText = (days ? days + "d " : "") + (hrs ? hrs + "h " : "") + (mins % 60) + "m";
        }
    }

    // Branding header
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 78
        radius: Design.radius.panel
        color: Qt.alpha(aboutRoot.theme.getColor("primaryContainer"), 0.45)

        RowLayout {
            anchors.fill: parent
            anchors.margins: Design.space.lg
            spacing: Design.space.inset

            Rectangle {
                width: 46
                height: 46
                radius: Design.radius.panel
                color: aboutRoot.theme.getColor("primary")

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.xl
                    source: shellConfig.getDistroIcon(shellConfig.currentDistro)
                    color: aboutRoot.theme.getColor("onPrimary")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Design.space.micro

                UI.Typography {
                    theme: aboutRoot.theme
                    text: "Onyxshell"
                    variant: "titleMedium"
                    font.bold: true
                    colorRole: "onSurface"
                }

                UI.Typography {
                    theme: aboutRoot.theme
                    text: "Hyprland (Lua) • Quickshell • Material You"
                    variant: "bodySmall"
                    colorRole: "onSurfaceVariant"
                }
            }
        }
    }

    // System Info Rows
    ColumnLayout {
        Layout.fillWidth: true
        spacing: Design.space.tight

        RowLayout {
            Layout.bottomMargin: Design.space.xs
            spacing: Design.space.sm
            UI.Icon {
                size: Design.icon.md
                icon: "system/info.svg"
                color: aboutRoot.theme.getColor("primary")
            }
            UI.Typography {
                theme: aboutRoot.theme
                text: "System Information"
                variant: "titleSmall"
                font.bold: true
                colorRole: "onSurface"
            }
        }

        Repeater {
            model: [
                { icon: "system/monitor.svg", label: "OS", value: aboutRoot.osName },
                { icon: "system/terminal.svg", label: "Kernel", value: aboutRoot.kernelVersion || "—" },
                { icon: "system/globe.svg", label: "Host", value: aboutRoot.hostName || "—" },
                { icon: "system/cpu.svg", label: "CPU", value: aboutRoot.cpuModel || "—" },
                { icon: "system/memory.svg", label: "Memory", value: (aboutRoot.sysStats && aboutRoot.sysStats.memTotalMb > 0) ? (aboutRoot.sysStats.memTotalMb / 1024).toFixed(1) + " GiB" : "—" },
                { icon: "system/clock.svg", label: "Uptime", value: aboutRoot.uptimeText || "—" },
                { icon: "system/layout.svg", label: "Compositor", value: "Hyprland (Wayland)" }
            ]

            delegate: RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                spacing: Design.space.compact

                UI.Icon {
                    size: Design.icon.md
                    icon: modelData.icon
                    color: aboutRoot.theme.getColor("onSurfaceVariant")
                }

                UI.Typography {
                    Layout.preferredWidth: 96
                    theme: aboutRoot.theme
                    text: modelData.label
                    variant: "bodyMedium"
                    colorRole: "onSurfaceVariant"
                }

                UI.Typography {
                    Layout.fillWidth: true
                    theme: aboutRoot.theme
                    text: modelData.value
                    variant: "bodyMedium"
                    font.bold: true
                    colorRole: "onSurface"
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignRight
                }
            }
        }
    }
}
