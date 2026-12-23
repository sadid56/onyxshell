import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../components/containers"
import "../../components/ui" as UI
import "../../design"

LayerWindow {
    id: powerWindow

    focusPolicy: active ? "exclusive" : "none"

    property bool active: false
    visible: active || modalBackdrop.opacity > 0.01

    property var theme: UiDefaults.theme
    property real targetX: -1
    signal actionRequested(string action)
    property int selectedIndex: 0
    property bool suspendSupported: true

    readonly property var powerActions: [
        {
            action: "lock",
            label: "Lock",
            subLabel: "Secure session",
            icon: "system/lock-closed.svg",
            key: "L",
            role: "primary",
            enabled: true
        },
        {
            action: "suspend",
            label: "Suspend",
            subLabel: suspendSupported ? "Sleep & lock" : "Unavailable",
            icon: "system/moon.svg",
            key: "S",
            role: "secondary",
            enabled: suspendSupported
        },
        {
            action: "logout",
            label: "Log Out",
            subLabel: "End current session",
            icon: "system/logout.svg",
            key: "E",
            role: "secondary",
            enabled: true
        },
        {
            action: "reboot",
            label: "Restart",
            subLabel: "Reboot device",
            icon: "system/arrow-clockwise-filled.svg",
            key: "R",
            role: "tertiary",
            enabled: true
        },
        {
            action: "shutdown",
            label: "Power Off",
            subLabel: "Shut down PC",
            icon: "system/power.svg",
            key: "P",
            role: "error",
            enabled: true
        }
    ]

    function stepSelection(delta) {
        const count = powerActions.length
        for (let i = 0; i < count; i++) {
            const next = (selectedIndex + delta * (i + 1) + count * count) % count
            if (powerActions[next].enabled !== false) {
                selectedIndex = next
                return
            }
        }
    }

    function executePowerAction(action) {
        const entry = powerActions.find(item => item.action === action)
        if (!entry || entry.enabled === false)
            return
        powerWindow.active = false
        powerWindow.actionRequested(action)
    }

    onActiveChanged: {
        if (active) {
            selectedIndex = 0
            keyFocusItem.forceActiveFocus()
        }
    }

    Item {
        id: keyFocusItem
        anchors.fill: parent
        focus: powerWindow.active

        Keys.onEscapePressed: powerWindow.active = false
        Keys.onReturnPressed: {
            if (selectedIndex >= 0 && selectedIndex < powerActions.length) {
                executePowerAction(powerActions[selectedIndex].action)
            }
        }
        Keys.onEnterPressed: {
            if (selectedIndex >= 0 && selectedIndex < powerActions.length) {
                executePowerAction(powerActions[selectedIndex].action)
            }
        }
        Keys.onRightPressed: powerWindow.stepSelection(1)
        Keys.onLeftPressed: powerWindow.stepSelection(-1)
        Keys.onTabPressed: powerWindow.stepSelection(1)
        Keys.onBacktabPressed: powerWindow.stepSelection(-1)
    }

    Shortcut {
        sequence: "Escape"
        enabled: powerWindow.active
        onActivated: powerWindow.active = false
    }
    Shortcut {
        sequence: "l"
        enabled: powerWindow.active
        onActivated: executePowerAction("lock")
    }
    Shortcut {
        sequence: "s"
        enabled: powerWindow.active && powerWindow.suspendSupported
        onActivated: executePowerAction("suspend")
    }
    Shortcut {
        sequence: "e"
        enabled: powerWindow.active
        onActivated: executePowerAction("logout")
    }
    Shortcut {
        sequence: "r"
        enabled: powerWindow.active
        onActivated: executePowerAction("reboot")
    }
    Shortcut {
        sequence: "p"
        enabled: powerWindow.active
        onActivated: executePowerAction("shutdown")
    }

    Rectangle {
        id: modalBackdrop
        anchors.fill: parent
        color: Tokens.fallback.black
        opacity: powerWindow.active ? 0.72 : 0.0

        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.enter
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: powerWindow.active = false
        }
    }

    ColumnLayout {
        id: centerGroup
        anchors.centerIn: parent
        width: Math.min(parent.width - 2 * Tokens.space.xxl, Tokens.power.width)
        spacing: Tokens.space.section

        scale: powerWindow.active ? 1.0 : 0.95
        opacity: powerWindow.active ? 1.0 : 0.0

        Behavior on scale {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.enter
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.enter
            }
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.space.xs

            UI.Typography {
                Layout.alignment: Qt.AlignHCenter
                theme: powerWindow.theme
                text: Qt.formatDateTime(new Date(), "hh:mm AP")
                variant: "headlineLarge"
                font.bold: true
                font.pixelSize: Tokens.typeScale.hero
                colorRole: "onSurface"
            }

            UI.Typography {
                Layout.alignment: Qt.AlignHCenter
                theme: powerWindow.theme
                text: Qt.formatDateTime(new Date(), "dddd, dd MMMM yyyy")
                variant: "titleMedium"
                font.pixelSize: Tokens.typeScale.titleSmall
                colorRole: "outline"
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: Tokens.panel.powerHeight
            Layout.minimumHeight: Tokens.panel.powerHeight
            Layout.maximumHeight: Tokens.panel.powerHeight
            spacing: powerWindow.width < Tokens.power.wideAt ? Tokens.space.sm : Tokens.space.md

            Repeater {
                model: powerWindow.powerActions
                PowerMenuTile {
                    theme: powerWindow.theme
                    itemData: modelData
                    enabled: modelData.enabled !== false
                    opacity: enabled ? 1.0 : Tokens.disabledOpacity
                    isSelected: (powerWindow.selectedIndex === index)
                    onHoverEntered: if (enabled)
                        powerWindow.selectedIndex = index
                    onTileClicked: if (enabled)
                        powerWindow.executePowerAction(modelData.action)
                }
            }
        }
    }
}
