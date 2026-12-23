import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: headerRoot
    Layout.fillWidth: true
    Layout.preferredHeight: Tokens.notification.header
    spacing: Tokens.space.compact

    property var theme: UiDefaults.theme
    property string uptimeStr: "Up 0m"
    property string currentProfile: "performance"
    property bool powerProfileExpanded: false

    signal togglePowerProfile()
    signal openSettings()
    signal closeRequested()

    Rectangle {
        Layout.preferredHeight: Tokens.control.standard
        implicitWidth: uptimeRow.implicitWidth + Tokens.space.xxl
        radius: height / 2
        color: Qt.alpha(headerRoot.theme.getColor("surfaceVariant"), 0.55)
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(headerRoot.theme.getColor("outlineVariant"), 0.3)

        Row {
            id: uptimeRow
            anchors.centerIn: parent
            spacing: Tokens.space.sm

            UI.Icon {
                size: Tokens.icon.sm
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
        Layout.preferredHeight: Tokens.control.standard
        implicitWidth: toolsRow.width + Tokens.space.md
        radius: height / 2
        color: Qt.alpha(headerRoot.theme.getColor("surfaceVariant"), 0.55)
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(headerRoot.theme.getColor("outlineVariant"), 0.3)

        Row {
            id: toolsRow
            anchors.centerIn: parent
            spacing: Tokens.space.xs

            Rectangle {
                width: Tokens.control.button
                height: Tokens.control.button
                radius: height / 2
                color: eyedropperMouse.containsMouse
                    ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: Tokens.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.md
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
                width: Tokens.control.button
                height: Tokens.control.button
                radius: height / 2
                color: cropMouse.containsMouse
                    ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: Tokens.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.md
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
                width: Tokens.control.button
                height: Tokens.control.button
                radius: height / 2
                visible: headerRoot.currentProfile !== ""
                color: headerRoot.powerProfileExpanded
                    ? headerRoot.theme.getColor("primary")
                    : (perfMouse.containsMouse
                        ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                        : "transparent")

                Behavior on color { ColorAnimation { duration: Tokens.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.md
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
                width: Tokens.control.button
                height: Tokens.control.button
                radius: height / 2
                color: settingsBtnMouse.containsMouse
                    ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: Tokens.motion.instant } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.md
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
