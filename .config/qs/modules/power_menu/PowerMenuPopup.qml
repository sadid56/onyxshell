import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../../components/containers"
import "../../components/ui" as UI
import "../../design"

LayerWindow {
    id: powerWindow

    focusPolicy: active ? "exclusive" : "none"

    property bool active: false
    visible: active || modalBackdrop.opacity > 0.01

    property var theme: root.theme ?? null
    property real targetX: -1
    property var statusBar: null
    property int selectedIndex: 0
    property bool suspendSupported: true

    FileView {
        id: powerStateFile
        path: "/sys/power/state"
        onLoaded: {
            const states = text().trim().split(/\s+/);
            powerWindow.suspendSupported = states.indexOf("mem") !== -1;
        }
    }

    readonly property var powerActions: [
        { action: "lock", label: "Lock", subLabel: "Secure session", icon: "system/lock-closed.svg", key: "L", role: "primary", enabled: true },
        { action: "suspend", label: "Suspend", subLabel: suspendSupported ? "Sleep & lock" : "Unavailable", icon: "system/moon.svg", key: "S", role: "secondary", enabled: suspendSupported },
        { action: "logout", label: "Log Out", subLabel: "End current session", icon: "system/logout.svg", key: "E", role: "secondary", enabled: true },
        { action: "reboot", label: "Restart", subLabel: "Reboot device", icon: "system/arrow-clockwise-filled.svg", key: "R", role: "tertiary", enabled: true },
        { action: "shutdown", label: "Power Off", subLabel: "Shut down PC", icon: "system/power.svg", key: "P", role: "error", enabled: true }
    ]

    function stepSelection(delta) {
        const count = powerActions.length;
        for (let i = 0; i < count; i++) {
            const next = (selectedIndex + delta * (i + 1) + count * count) % count;
            if (powerActions[next].enabled !== false) {
                selectedIndex = next;
                return;
            }
        }
    }

    function executePowerAction(action) {
        const entry = powerActions.find(item => item.action === action);
        if (entry && entry.enabled === false) return;

        powerWindow.active = false;
        if (typeof root !== "undefined" && typeof root.closeAllPopups === "function") {
            root.closeAllPopups();
        }

        const home = shellConfig.homeDir;
        if (action === "lock") {
            Quickshell.execDetached(["hyprlock", "-c", home + "/.config/hypr/config/hyprlock.conf"]);
        } else if (action === "suspend") {
            Quickshell.execDetached([home + "/.config/hypr/scripts/suspend.sh"]);
        } else if (action === "logout") {
            Quickshell.execDetached(["hyprctl", "eval", "hl.dispatch(hl.dsp.exit())"]);
        } else if (action === "reboot") {
            Quickshell.execDetached(["systemctl", "reboot"]);
        } else if (action === "shutdown") {
            Quickshell.execDetached(["systemctl", "poweroff"]);
        }
    }

    onActiveChanged: {
        if (active) {
            selectedIndex = 0;
            keyFocusItem.forceActiveFocus();
        }
    }

    Item {
        id: keyFocusItem
        anchors.fill: parent
        focus: powerWindow.active

        Keys.onEscapePressed: powerWindow.active = false
        Keys.onReturnPressed: {
            if (selectedIndex >= 0 && selectedIndex < powerActions.length) {
                executePowerAction(powerActions[selectedIndex].action);
            }
        }
        Keys.onEnterPressed: {
            if (selectedIndex >= 0 && selectedIndex < powerActions.length) {
                executePowerAction(powerActions[selectedIndex].action);
            }
        }
        Keys.onRightPressed: powerWindow.stepSelection(1)
        Keys.onLeftPressed: powerWindow.stepSelection(-1)
        Keys.onTabPressed: powerWindow.stepSelection(1)
        Keys.onBacktabPressed: powerWindow.stepSelection(-1)
    }

    Shortcut { sequence: "Escape"; enabled: powerWindow.active; onActivated: powerWindow.active = false }
    Shortcut { sequence: "l"; enabled: powerWindow.active; onActivated: executePowerAction("lock") }
    Shortcut { sequence: "s"; enabled: powerWindow.active && powerWindow.suspendSupported; onActivated: executePowerAction("suspend") }
    Shortcut { sequence: "e"; enabled: powerWindow.active; onActivated: executePowerAction("logout") }
    Shortcut { sequence: "r"; enabled: powerWindow.active; onActivated: executePowerAction("reboot") }
    Shortcut { sequence: "p"; enabled: powerWindow.active; onActivated: executePowerAction("shutdown") }

    Rectangle {
        id: modalBackdrop
        anchors.fill: parent
        color: "#000000"
        opacity: powerWindow.active ? 0.72 : 0.0

        Behavior on opacity { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }

        MouseArea {
            anchors.fill: parent
            onClicked: powerWindow.active = false
        }
    }

    ColumnLayout {
        id: centerGroup
        anchors.centerIn: parent
        width: Math.min(parent.width - 2 * Design.space.xxl, 920)
        spacing: Design.space.section

        scale: powerWindow.active ? 1.0 : 0.95
        opacity: powerWindow.active ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
        Behavior on opacity { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }

        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Design.space.xs

            UI.Typography {
                Layout.alignment: Qt.AlignHCenter
                theme: powerWindow.theme
                text: Qt.formatDateTime(new Date(), "hh:mm AP")
                variant: "headlineLarge"
                font.bold: true
                font.pixelSize: Design.typeScale.hero
                colorRole: "onSurface"
            }

            UI.Typography {
                Layout.alignment: Qt.AlignHCenter
                theme: powerWindow.theme
                text: Qt.formatDateTime(new Date(), "dddd, dd MMMM yyyy")
                variant: "titleMedium"
                font.pixelSize: Design.typeScale.titleSmall
                colorRole: "outline"
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: 185
            Layout.minimumHeight: 185
            Layout.maximumHeight: 185
            spacing: powerWindow.width < 1100 ? Design.space.sm : Design.space.md

            Repeater {
                model: powerWindow.powerActions
                PowerMenuTile {
                    theme: powerWindow.theme
                    itemData: modelData
                    enabled: modelData.enabled !== false
                    opacity: enabled ? 1.0 : Design.disabledOpacity
                    isSelected: (powerWindow.selectedIndex === index)
                    onHoverEntered: if (enabled) powerWindow.selectedIndex = index
                    onTileClicked: if (enabled) powerWindow.executePowerAction(modelData.action)
                }
            }
        }
    }
}
