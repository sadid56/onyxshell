import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: headerRoot
    Layout.fillWidth: true
    Layout.preferredHeight: 38
    spacing: Design.space.compact

    property var theme: rootTheme
    property string uptimeStr: "Up 0m"
    property string currentProfile: "performance"
    property bool powerProfileExpanded: false

    signal togglePowerProfile()
    signal openSettings()
    signal closeRequested()

    Rectangle {
        Layout.preferredHeight: 34
        implicitWidth: uptimeRow.implicitWidth + 24
        radius: height / 2
        color: Qt.alpha(headerRoot.theme.getColor("surfaceVariant"), 0.55)
        border.width: 1
        border.color: Qt.alpha(headerRoot.theme.getColor("outlineVariant"), 0.3)

        Row {
            id: uptimeRow
            anchors.centerIn: parent
            spacing: Design.space.sm

            UI.Icon {
                size: Design.icon.sm
                icon: "system/power.svg"
                color: headerRoot.theme.getColor("primary")
                anchors.verticalCenter: parent.verticalCenter
            }

            UI.Typography {
                theme: headerRoot.theme
                text: headerRoot.uptimeStr
                variant: "labelMedium"
                font.bold: true
                colorRole: "onSurface"
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    Item { Layout.fillWidth: true }

    Rectangle {
        Layout.preferredHeight: 34
        implicitWidth: toolsRow.width + 12
        radius: height / 2
        color: Qt.alpha(headerRoot.theme.getColor("surfaceVariant"), 0.55)
        border.width: 1
        border.color: Qt.alpha(headerRoot.theme.getColor("outlineVariant"), 0.3)

        Row {
            id: toolsRow
            anchors.centerIn: parent
            spacing: Design.space.xs

            Rectangle {
                width: 28
                height: 28
                radius: height / 2
                color: eyedropperMouse.containsMouse
                    ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.md
                    icon: "actions/eyedropper-filled.svg"
                    color: eyedropperMouse.containsMouse
                        ? headerRoot.theme.getColor("primary")
                        : headerRoot.theme.getColor("onSurfaceVariant")
                }

                UI.ActionArea {
                    id: eyedropperMouse
                    label: "Pick color"
                    anchors.fill: parent
                    onActivated: {
                        headerRoot.closeRequested();
                        Quickshell.execDetached(["hyprpicker", "-a"]);
                    }
                }
            }

            Rectangle {
                width: 28
                height: 28
                radius: height / 2
                color: cropMouse.containsMouse
                    ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.md
                    icon: "actions/crop.svg"
                    color: cropMouse.containsMouse
                        ? headerRoot.theme.getColor("primary")
                        : headerRoot.theme.getColor("onSurfaceVariant")
                }

                UI.ActionArea {
                    id: cropMouse
                    label: "Capture region"
                    anchors.fill: parent
                    onActivated: {
                        headerRoot.closeRequested();
                        Quickshell.execDetached(["hyprshot", "-m", "region", "-o", (Quickshell.env("HOME") || "") + "/Pictures/Screenshots"]);
                    }
                }
            }

            Rectangle {
                width: 28
                height: 28
                radius: height / 2
                visible: headerRoot.currentProfile !== ""
                color: headerRoot.powerProfileExpanded
                    ? headerRoot.theme.getColor("primary")
                    : (perfMouse.containsMouse
                        ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                        : "transparent")

                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.md
                    icon: {
                        if (headerRoot.currentProfile === "performance") return "system/zap.svg";
                        if (headerRoot.currentProfile === "balanced") return "system/memory.svg";
                        return "system/leaf-two.svg";
                    }
                    visible: headerRoot.currentProfile !== ""
                color: headerRoot.powerProfileExpanded
                        ? headerRoot.theme.getColor("onPrimary")
                        : (perfMouse.containsMouse
                            ? headerRoot.theme.getColor("primary")
                            : headerRoot.theme.getColor("onSurfaceVariant"))
                }

                UI.ActionArea {
                    id: perfMouse
                    label: "Change power profile"
                    anchors.fill: parent
                    onActivated: headerRoot.togglePowerProfile()
                }
            }

            Rectangle {
                width: 28
                height: 28
                radius: height / 2
                color: settingsBtnMouse.containsMouse
                    ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Design.icon.md
                    icon: "categories/category-settings.svg"
                    color: settingsBtnMouse.containsMouse
                        ? headerRoot.theme.getColor("primary")
                        : headerRoot.theme.getColor("onSurfaceVariant")
                }

                UI.ActionArea {
                    id: settingsBtnMouse
                    label: "Open settings"
                    anchors.fill: parent
                    onActivated: headerRoot.openSettings()
                }
            }
        }
    }
}
