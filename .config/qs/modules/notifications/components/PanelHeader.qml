import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../../components/ui" as UI

RowLayout {
    id: headerRoot
    Layout.fillWidth: true
    Layout.preferredHeight: 38
    spacing: 10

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
        radius: 17
        color: Qt.alpha(headerRoot.theme.getColor("surfaceVariant"), 0.55)
        border.width: 1
        border.color: Qt.alpha(headerRoot.theme.getColor("outlineVariant"), 0.3)

        Row {
            id: uptimeRow
            anchors.centerIn: parent
            spacing: 7

            UI.Icon {
                size: 14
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
        radius: 17
        color: Qt.alpha(headerRoot.theme.getColor("surfaceVariant"), 0.55)
        border.width: 1
        border.color: Qt.alpha(headerRoot.theme.getColor("outlineVariant"), 0.3)

        Row {
            id: toolsRow
            anchors.centerIn: parent
            spacing: 4

            Rectangle {
                width: 28
                height: 28
                radius: 14
                color: eyedropperMouse.containsMouse
                    ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: 120 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 15
                    icon: "actions/eyedropper-filled.svg"
                    color: eyedropperMouse.containsMouse
                        ? headerRoot.theme.getColor("primary")
                        : headerRoot.theme.getColor("onSurfaceVariant")
                }

                MouseArea {
                    id: eyedropperMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        headerRoot.closeRequested();
                        Quickshell.execDetached(["hyprpicker", "-a"]);
                    }
                }
            }

            Rectangle {
                width: 28
                height: 28
                radius: 14
                color: cropMouse.containsMouse
                    ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: 120 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 15
                    icon: "actions/crop.svg"
                    color: cropMouse.containsMouse
                        ? headerRoot.theme.getColor("primary")
                        : headerRoot.theme.getColor("onSurfaceVariant")
                }

                MouseArea {
                    id: cropMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        headerRoot.closeRequested();
                        Quickshell.execDetached(["hyprshot", "-m", "region", "-o", (Quickshell.env("HOME") || "") + "/Pictures/Screenshots"]);
                    }
                }
            }

            Rectangle {
                width: 28
                height: 28
                radius: 14
                visible: headerRoot.currentProfile !== ""
                color: headerRoot.powerProfileExpanded
                    ? headerRoot.theme.getColor("primary")
                    : (perfMouse.containsMouse
                        ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                        : "transparent")

                Behavior on color { ColorAnimation { duration: 120 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 15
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

                MouseArea {
                    id: perfMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: headerRoot.togglePowerProfile()
                }
            }

            Rectangle {
                width: 28
                height: 28
                radius: 14
                color: settingsBtnMouse.containsMouse
                    ? Qt.alpha(headerRoot.theme.getColor("primary"), 0.18)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: 120 } }

                UI.Icon {
                    anchors.centerIn: parent
                    size: 15
                    icon: "categories/category-settings.svg"
                    color: settingsBtnMouse.containsMouse
                        ? headerRoot.theme.getColor("primary")
                        : headerRoot.theme.getColor("onSurfaceVariant")
                }

                MouseArea {
                    id: settingsBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: headerRoot.openSettings()
                }
            }
        }
    }
}
