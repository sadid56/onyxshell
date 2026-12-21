import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import "../../components/containers"
import "../../components/ui" as UI
import "../bar/widgets"
import "./components"
import "../../design"

LayerWindow {
    id: notifWindow

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || morphContainer.opacity > 0.01

    property var theme: rootTheme
    property real targetX: -1
    property var statusBar: null

    readonly property int safeWidth: notifWindow.width > 0 ? notifWindow.width : 1920
    readonly property int expandedWidth: Math.max(1, Math.min(440, safeWidth - 2 * hyprGap))
    readonly property int collapsedWidth: (statusBar && statusBar.rightIslandBaseWidth > 0) ? statusBar.rightIslandBaseWidth : 230
    readonly property int expandedHeight: Math.max(1, Math.min(630, height - currentBarHeight - 2 * hyprGap))

    readonly property var activeNotifs: (root?.activeNotifs) ? root.activeNotifs : ((typeof popupManager !== "undefined" && popupManager.activeNotifs) ? popupManager.activeNotifs : [])
    property int notifCount: activeNotifs.length
    property bool powerProfileExpanded: false
    property bool soundExpanded: false
    property bool bluetoothExpanded: false
    property bool micExpanded: false
    property bool nightLightExpanded: false

    NotifStatsFetcher {
        id: stats
        active: notifWindow.active
    }

    property alias closeTimer: closeTimer

    Timer {
        id: closeTimer
        interval: 220
        running: false
        repeat: false
        onTriggered: {
            notifWindow.active = false;
        }
    }

    Timer {
        id: openGuard
        interval: 150
        running: false
        repeat: false
    }

    onActiveChanged: {
        if (active) {
            openGuard.running = true;
            closeTimer.stop();
        } else {
            notifWindow.powerProfileExpanded = false;
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: notifWindow.active = false
    }

    readonly property int currentBarHeight: (root?.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 36
    readonly property int hyprGap: 8
    readonly property int popupTopY: root?.settingsService?.barPosition === "bottom"
        ? Math.max(hyprGap, height - currentBarHeight - hyprGap - expandedHeight)
        : currentBarHeight + hyprGap

    Rectangle {
        id: morphContainer
        Keys.onEscapePressed: notifWindow.active = false
        x: safeWidth - notifWindow.expandedWidth - hyprGap
        y: notifWindow.active ? popupTopY : (popupTopY - 10)
        width: notifWindow.expandedWidth
        height: notifWindow.expandedHeight
        radius: Design.radius.panel
        color: notifWindow.theme.getColor("surface")
        border.width: 1
        border.color: Qt.alpha(notifWindow.theme.getColor("outlineVariant"), 0.3)
        clip: true
        opacity: notifWindow.active ? 1.0 : 0.0
        scale: notifWindow.active ? 1.0 : 0.96
        transformOrigin: Item.TopRight

        Behavior on y { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }
        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }
        Behavior on opacity { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.standard } }

        layer.enabled: notifWindow.visible
        layer.effect: MultiEffect {
            shadowEnabled: notifWindow.active
            shadowColor: "#60000000"
            shadowBlur: 1.0
            shadowVerticalOffset: 8
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: closeTimer.stop()
            onPositionChanged: closeTimer.stop()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Design.space.inset
            spacing: Design.space.md
            opacity: notifWindow.active ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.standard } }

            PanelHeader {
                theme: notifWindow.theme
                uptimeStr: stats.uptime
                currentProfile: stats.profile
                powerProfileExpanded: notifWindow.powerProfileExpanded
                onTogglePowerProfile: {
                    notifWindow.powerProfileExpanded = !notifWindow.powerProfileExpanded;
                }
                onOpenSettings: {
                    notifWindow.active = false;
                    if (root?.settingsLoader) {
                        root.toggleLoaderActive(root.settingsLoader);
                    }
                }
                onCloseRequested: notifWindow.active = false
            }

            PowerProfileMenu {
                theme: notifWindow.theme
                expanded: notifWindow.powerProfileExpanded
                currentProfile: stats.profile
                onProfileSelected: profileId => stats.setProfile(profileId)
            }

            QuickActions {
                theme: notifWindow.theme
                isMuted: stats.speaker?.muted ?? true
                isMicMuted: stats.mic?.muted ?? true
                soundExpanded: notifWindow.soundExpanded
                bluetoothExpanded: notifWindow.bluetoothExpanded
                micExpanded: notifWindow.micExpanded
                nightLightEnabled: stats.nightLightEnabled
                nightLightExpanded: notifWindow.nightLightExpanded
                onToggleMute: stats.toggleMute(stats.speaker)
                onToggleSoundExpanded: {
                    notifWindow.soundExpanded = !notifWindow.soundExpanded;
                    if (notifWindow.soundExpanded) notifWindow.bluetoothExpanded = false;
                }
                onToggleBluetoothExpanded: {
                    notifWindow.bluetoothExpanded = !notifWindow.bluetoothExpanded;
                    if (notifWindow.bluetoothExpanded) notifWindow.soundExpanded = false;
                }
                onToggleMicMute: stats.toggleMute(stats.mic)
                onToggleNightLight: stats.setNightLight(!stats.nightLightEnabled, stats.nightLightValue)
                onToggleMicExpanded: notifWindow.micExpanded = !notifWindow.micExpanded
                onToggleNightLightExpanded: notifWindow.nightLightExpanded = !notifWindow.nightLightExpanded
            }

            AudioOutputMenu {
                theme: notifWindow.theme
                expanded: notifWindow.soundExpanded
            }

            BluetoothMenu {
                theme: notifWindow.theme
                expanded: notifWindow.bluetoothExpanded
            }

            UI.Slider {
                id: bottomNightLightSlider
                accessibleName: "Night light strength"
                Layout.fillWidth: true
                Layout.preferredHeight: notifWindow.nightLightExpanded ? 38 : 0
                implicitHeight: notifWindow.nightLightExpanded ? 38 : 0
                visible: notifWindow.nightLightExpanded || opacity > 0.0
                opacity: notifWindow.nightLightExpanded ? 1.0 : 0.0
                clip: !notifWindow.nightLightExpanded || opacity < 0.99
                theme: notifWindow.theme
                icon: shellConfig.getIcon("system/moon.svg")
                trailingIcon: shellConfig.getIcon("system/temperature.svg")
                value: stats.nightLightValue
                onMoved: val => stats.setNightLight(true, val)
                Behavior on Layout.preferredHeight { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
                Behavior on opacity { NumberAnimation { duration: Design.motion.normal } }
            }

            UI.Slider {
                id: bottomMicSlider
                accessibleName: "Microphone volume"
                Layout.fillWidth: true
                Layout.preferredHeight: notifWindow.micExpanded ? 38 : 0
                implicitHeight: notifWindow.micExpanded ? 38 : 0
                visible: notifWindow.micExpanded || opacity > 0.0
                opacity: notifWindow.micExpanded ? 1.0 : 0.0
                clip: !notifWindow.micExpanded || opacity < 0.99
                theme: notifWindow.theme
                icon: shellConfig.getMicIcon(stats.micVolume === 0)
                value: stats.micVolume
                onMoved: val => stats.setMic(val)
                Behavior on Layout.preferredHeight { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
                Behavior on opacity { NumberAnimation { duration: Design.motion.normal } }
            }

            QuickSliders {
                theme: notifWindow.theme
                volumeValue: stats.volume
                brightnessValue: stats.brightness
                onVolumeMoved: val => stats.setVolume(val)
                onBrightnessMoved: val => stats.setBrightness(val)
            }

            UI.Divider {
                theme: notifWindow.theme
                horizontal: true
                Layout.fillWidth: true
                Layout.topMargin: Design.space.xs
                Layout.bottomMargin: Design.space.micro
            }

            NotifSection {
                theme: notifWindow.theme
            }
        }
    }
}
