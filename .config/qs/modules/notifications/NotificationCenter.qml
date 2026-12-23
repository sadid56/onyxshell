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

    property var theme: UiDefaults.theme
    property real targetX: -1
    property var statusBar: null

    readonly property int safeWidth: notifWindow.width > 0 ? notifWindow.width : (notifWindow.screen ? notifWindow.screen.width : 1920)
    readonly property int safeHeight: notifWindow.height > 0 ? notifWindow.height : (notifWindow.screen ? notifWindow.screen.height : 1080)
    readonly property int expandedWidth: Math.max(1, Math.min(Tokens.notification.width, safeWidth - 2 * hyprGap))
    readonly property int collapsedWidth: (statusBar && statusBar.rightIslandBaseWidth > 0) ? statusBar.rightIslandBaseWidth : Tokens.bar.rightIsland
    readonly property int expandedHeight: Math.max(1, Math.min(Tokens.notification.height, safeHeight - currentBarHeight - 2 * hyprGap))

    property var activeNotifs: []
    property var settingsService: null
    property var recordingService: null
    property var shellState: null
    signal settingsRequested
    signal clearRequested
    signal brightnessRequested(int value)
    signal nightLightRequested(int value, bool enabled)
    property int notifCount: activeNotifs.length
    property bool powerProfileExpanded: false
    property bool soundExpanded: false
    property bool mixerExpanded: false
    property bool bluetoothExpanded: false
    property bool micExpanded: false
    property bool nightLightExpanded: false
    property bool recordExpanded: false
    property bool recordSystemAudio: notifWindow.settingsService ? notifWindow.settingsService.recordingSystemAudio : true
    property bool recordMicConsent: false

    readonly property bool anyExpanded: powerProfileExpanded || soundExpanded || bluetoothExpanded || micExpanded || nightLightExpanded || recordExpanded

    function toggleExpanded(section) {
        const nextPower = section === "powerProfile" ? !powerProfileExpanded : false
        const nextSound = section === "sound" ? !soundExpanded : false
        const nextBt = section === "bluetooth" ? !bluetoothExpanded : false
        const nextMic = section === "mic" ? !micExpanded : false
        const nextNight = section === "nightLight" ? !nightLightExpanded : false
        const nextRecord = section === "record" ? !recordExpanded : false

        powerProfileExpanded = nextPower
        soundExpanded = nextSound
        if (!nextSound)
            mixerExpanded = false
        bluetoothExpanded = nextBt
        micExpanded = nextMic
        nightLightExpanded = nextNight
        recordExpanded = nextRecord
    }

    NotifStatsFetcher {
        id: stats
        onBrightnessRequested: value => notifWindow.brightnessRequested(value)
        onNightLightRequested: (value, enabled) => notifWindow.nightLightRequested(value, enabled)
        active: notifWindow.active
    }

    property alias closeTimer: closeTimer

    Timer {
        id: closeTimer
        interval: 220
        running: false
        repeat: false
        onTriggered: {
            notifWindow.active = false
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
            openGuard.running = true
            closeTimer.stop()
        } else {
            notifWindow.powerProfileExpanded = false
            notifWindow.mixerExpanded = false
            notifWindow.recordExpanded = false
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: notifWindow.active = false
    }

    readonly property int currentBarHeight: Tokens.preferences?.barHeight ?? Tokens.bar.height
    readonly property int hyprGap: Tokens.space.sm
    readonly property bool isBottomBar: Tokens.preferences?.barPosition === "bottom"
    readonly property int popupTopY: isBottomBar ? Math.max(hyprGap, safeHeight - currentBarHeight - hyprGap - expandedHeight) : currentBarHeight + hyprGap

    Rectangle {
        id: morphContainer
        Keys.onEscapePressed: notifWindow.active = false
        x: safeWidth - notifWindow.expandedWidth - hyprGap
        anchors.top: notifWindow.isBottomBar ? undefined : parent.top
        anchors.topMargin: notifWindow.isBottomBar ? 0 : (notifWindow.currentBarHeight + notifWindow.hyprGap)
        anchors.bottom: notifWindow.isBottomBar ? parent.bottom : undefined
        anchors.bottomMargin: notifWindow.isBottomBar ? (notifWindow.currentBarHeight + notifWindow.hyprGap) : 0
        width: notifWindow.expandedWidth
        height: notifWindow.expandedHeight
        radius: Tokens.radius.panel
        color: notifWindow.theme.getColor("surface")
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(notifWindow.theme.getColor("outlineVariant"), 0.3)
        clip: true
        opacity: notifWindow.active ? 1.0 : 0.0
        scale: notifWindow.active ? 1.0 : 0.96
        transformOrigin: notifWindow.isBottomBar ? Item.BottomRight : Item.TopRight

        transform: Translate {
            y: notifWindow.active ? 0 : (notifWindow.isBottomBar ? 12 : -12)
            Behavior on y {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.emphasized
                }
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.emphasized
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.fast
                easing.type: Tokens.motion.standard
            }
        }

        layer.enabled: Tokens.shadowsEnabled && notifWindow.visible
        layer.effect: MultiEffect {
            shadowEnabled: notifWindow.active
            shadowColor: Tokens.popupShadow
            shadowBlur: 1.0
            shadowVerticalOffset: Tokens.space.sm
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: closeTimer.stop()
            onPositionChanged: closeTimer.stop()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space.inset
            spacing: Tokens.space.md
            opacity: notifWindow.active ? 1.0 : 0.0
            Behavior on opacity {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.standard
                }
            }

            PanelHeader {
                theme: notifWindow.theme
                uptimeStr: stats.uptime
                currentProfile: stats.profile
                powerProfileExpanded: notifWindow.powerProfileExpanded
                onTogglePowerProfile: notifWindow.toggleExpanded("powerProfile")
                onOpenSettings: {
                    notifWindow.active = false
                    notifWindow.settingsRequested()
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
                caffeineActive: Boolean(notifWindow.shellState && notifWindow.shellState.caffeineEnabled)
                caffeineDuration: notifWindow.shellState ? notifWindow.shellState.caffeineDurationText : "00:00"
                gamingActive: Boolean(notifWindow.shellState && notifWindow.shellState.gamingModeEnabled)
                recordingActive: Boolean(notifWindow.recordingService && notifWindow.recordingService.isRecording)
                recordingDuration: notifWindow.recordingService ? notifWindow.recordingService.durationText : ""
                recordExpanded: notifWindow.recordExpanded
                onToggleMute: stats.toggleMute(stats.speaker)
                onToggleSoundExpanded: notifWindow.toggleExpanded("sound")
                onToggleBluetoothExpanded: notifWindow.toggleExpanded("bluetooth")
                onToggleMicMute: stats.toggleMute(stats.mic)
                onToggleNightLight: stats.setNightLight(!stats.nightLightEnabled, stats.nightLightValue)
                onToggleMicExpanded: notifWindow.toggleExpanded("mic")
                onToggleNightLightExpanded: notifWindow.toggleExpanded("nightLight")
                onToggleCaffeine: if (notifWindow.shellState)
                    notifWindow.shellState.toggleCaffeine()
                onToggleGaming: if (notifWindow.shellState)
                    notifWindow.shellState.toggleGamingMode()
                onToggleRecordExpanded: {
                    if (notifWindow.recordingService && notifWindow.recordingService.isRecording) {
                        notifWindow.recordingService.stopRecording()
                        notifWindow.recordExpanded = false
                    } else {
                        notifWindow.toggleExpanded("record")
                    }
                }
            }

            Flickable {
                id: expandedScroll
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.preferredHeight: Math.min(Math.max(0, expandedCol.implicitHeight), Math.max(Tokens.notification.expandedMin, Math.round(notifWindow.expandedHeight * 0.36)))
                Layout.maximumHeight: Math.max(Tokens.notification.expandedMin, Math.round(notifWindow.expandedHeight * 0.36))
                visible: notifWindow.anyExpanded || height > 1
                contentHeight: expandedCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                interactive: contentHeight > height

                ColumnLayout {
                    id: expandedCol
                    width: expandedScroll.width
                    spacing: Tokens.space.sm

                    Rectangle {
                        id: recordPanel
                        Layout.fillWidth: true
                        implicitHeight: notifWindow.recordExpanded ? (recordPanelCol.implicitHeight + Tokens.space.lg) : 0
                        Layout.preferredHeight: implicitHeight
                        visible: notifWindow.recordExpanded || opacity > 0.01
                        opacity: notifWindow.recordExpanded ? 1.0 : 0.0
                        clip: true
                        radius: Tokens.radius.card
                        color: Qt.alpha(notifWindow.theme.getColor("surfaceVariant"), 0.45)

                        Behavior on implicitHeight {
                            NumberAnimation {
                                duration: Tokens.motion.normal
                                easing.type: Tokens.motion.enter
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: Tokens.motion.fast
                            }
                        }

                        ColumnLayout {
                            id: recordPanelCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: Tokens.space.sm
                            spacing: Tokens.space.sm

                            UI.Typography {
                                visible: !notifWindow.recordingService || !notifWindow.recordingService.available
                                Layout.fillWidth: true
                                theme: notifWindow.theme
                                text: "Install wf-recorder or gpu-screen-recorder to enable screen recording."
                                variant: "bodySmall"
                                colorRole: "onSurfaceVariant"
                                wrapMode: Text.WordWrap
                            }

                            UI.Typography {
                                visible: Boolean(notifWindow.recordingService && notifWindow.recordingService.lastError !== "")
                                Layout.fillWidth: true
                                theme: notifWindow.theme
                                text: notifWindow.recordingService ? notifWindow.recordingService.lastError : ""
                                variant: "bodySmall"
                                color: notifWindow.theme.getColor("error")
                                wrapMode: Text.WordWrap
                            }

                            RowLayout {
                                visible: Boolean(notifWindow.recordingService && notifWindow.recordingService.available)
                                Layout.fillWidth: true
                                spacing: Tokens.space.xs

                                UI.Button {
                                    Layout.fillWidth: true
                                    radius: height / 2
                                    theme: notifWindow.theme
                                    icon: notifWindow.recordSystemAudio ? "audio/speaker.svg" : "audio/speaker-off.svg"
                                    active: notifWindow.recordSystemAudio
                                    text: notifWindow.recordSystemAudio ? "System Audio" : "Audio Off"
                                    onClicked: notifWindow.recordSystemAudio = !notifWindow.recordSystemAudio
                                }

                                UI.Button {
                                    Layout.fillWidth: true
                                    radius: height / 2
                                    theme: notifWindow.theme
                                    icon: notifWindow.recordMicConsent ? "audio/mic.svg" : "audio/mic-off.svg"
                                    active: notifWindow.recordMicConsent
                                    text: notifWindow.recordMicConsent ? "Mic On" : "Mic Off"
                                    onClicked: notifWindow.recordMicConsent = !notifWindow.recordMicConsent
                                }
                            }

                            RowLayout {
                                visible: Boolean(notifWindow.recordingService && notifWindow.recordingService.available)
                                Layout.fillWidth: true
                                spacing: Tokens.space.xs

                                UI.Button {
                                    Layout.fillWidth: true
                                    radius: height / 2
                                    theme: notifWindow.theme
                                    icon: "system/monitor.svg"
                                    active: true
                                    text: "Monitor"
                                    onClicked: {
                                        if (notifWindow.recordingService)
                                            notifWindow.recordingService.startRecording("monitor", notifWindow.recordSystemAudio, notifWindow.recordMicConsent)
                                        notifWindow.recordExpanded = false
                                        notifWindow.active = false
                                    }
                                }

                                UI.Button {
                                    visible: Boolean(notifWindow.recordingService && notifWindow.recordingService.regionSupported)
                                    Layout.fillWidth: true
                                    radius: height / 2
                                    theme: notifWindow.theme
                                    icon: "actions/crop.svg"
                                    text: "Region"
                                    onClicked: {
                                        if (notifWindow.recordingService)
                                            notifWindow.recordingService.startRecording("region", notifWindow.recordSystemAudio, notifWindow.recordMicConsent)
                                        notifWindow.recordExpanded = false
                                        notifWindow.active = false
                                    }
                                }
                            }
                        }
                    }

                    AudioDeviceList {
                        theme: notifWindow.theme
                        mode: "output"
                        expanded: notifWindow.soundExpanded
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Tokens.notification.header
                        visible: notifWindow.soundExpanded
                        radius: height / 2
                        color: notifWindow.mixerExpanded ? Qt.alpha(notifWindow.theme.getColor("primaryContainer"), 0.55) : (mixerBtnArea.containsMouse ? Qt.alpha(notifWindow.theme.getColor("surfaceVariant"), 0.85) : Qt.alpha(notifWindow.theme.getColor("surfaceVariant"), 0.42))
                        border.width: Tokens.space.hairline
                        border.color: notifWindow.mixerExpanded ? Qt.alpha(notifWindow.theme.getColor("primary"), 0.4) : Qt.alpha(notifWindow.theme.getColor("outlineVariant"), 0.22)

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Tokens.space.md
                            anchors.rightMargin: Tokens.space.md
                            spacing: Tokens.space.sm

                            UI.Icon {
                                size: Tokens.icon.sm
                                icon: "audio/speaker.svg"
                                color: notifWindow.mixerExpanded ? notifWindow.theme.getColor("primary") : notifWindow.theme.getColor("onSurfaceVariant")
                            }

                            UI.Typography {
                                Layout.fillWidth: true
                                theme: notifWindow.theme
                                text: "App Volume Mixer"
                                variant: "labelMedium"
                                font.bold: notifWindow.mixerExpanded
                                colorRole: "onSurface"
                            }

                            UI.Icon {
                                size: Tokens.icon.sm
                                icon: "actions/chevron-down.svg"
                                color: notifWindow.mixerExpanded ? notifWindow.theme.getColor("primary") : notifWindow.theme.getColor("onSurfaceVariant")
                                rotation: notifWindow.mixerExpanded ? 180 : 0
                                Behavior on rotation {
                                    NumberAnimation {
                                        duration: Tokens.motion.fast
                                        easing.type: Tokens.motion.enter
                                    }
                                }
                            }
                        }

                        UI.ActionArea {
                            id: mixerBtnArea
                            anchors.fill: parent
                            label: "Toggle per-app volume mixer"
                            onActivated: notifWindow.mixerExpanded = !notifWindow.mixerExpanded
                        }
                    }

                    AppVolumeMixer {
                        theme: notifWindow.theme
                        expanded: notifWindow.soundExpanded && notifWindow.mixerExpanded
                    }

                    BluetoothMenu {
                        theme: notifWindow.theme
                        expanded: notifWindow.bluetoothExpanded
                    }

                    UI.Slider {
                        id: bottomNightLightSlider
                        accessibleName: "Night light strength"
                        Layout.fillWidth: true
                        Layout.preferredHeight: notifWindow.nightLightExpanded ? Tokens.notification.header : 0
                        implicitHeight: notifWindow.nightLightExpanded ? Tokens.notification.header : 0
                        visible: notifWindow.nightLightExpanded || opacity > 0.0
                        opacity: notifWindow.nightLightExpanded ? 1.0 : 0.0
                        clip: !notifWindow.nightLightExpanded || opacity < 0.99
                        theme: notifWindow.theme
                        icon: UiIcons.getIcon("system/moon.svg")
                        trailingIcon: UiIcons.getIcon("system/temperature.svg")
                        value: stats.nightLightValue
                        onMoved: val => stats.setNightLight(true, val)
                        Behavior on Layout.preferredHeight {
                            NumberAnimation {
                                duration: Tokens.motion.normal
                                easing.type: Tokens.motion.enter
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: Tokens.motion.normal
                            }
                        }
                    }

                    UI.Slider {
                        id: bottomMicSlider
                        accessibleName: "Microphone volume"
                        Layout.fillWidth: true
                        Layout.preferredHeight: notifWindow.micExpanded ? Tokens.notification.header : 0
                        implicitHeight: notifWindow.micExpanded ? Tokens.notification.header : 0
                        visible: notifWindow.micExpanded || opacity > 0.0
                        opacity: notifWindow.micExpanded ? 1.0 : 0.0
                        clip: !notifWindow.micExpanded || opacity < 0.99
                        theme: notifWindow.theme
                        icon: UiIcons.getMicIcon(stats.micVolume === 0)
                        value: stats.micVolume
                        onMoved: val => stats.setMic(val)
                        Behavior on Layout.preferredHeight {
                            NumberAnimation {
                                duration: Tokens.motion.normal
                                easing.type: Tokens.motion.enter
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: Tokens.motion.normal
                            }
                        }
                    }

                    AudioDeviceList {
                        theme: notifWindow.theme
                        mode: "input"
                        expanded: notifWindow.micExpanded
                    }
                }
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
                Layout.topMargin: Tokens.space.xs
                Layout.bottomMargin: Tokens.space.micro
            }

            NotifSection {
                activeNotifs: notifWindow.activeNotifs
                dndActive: notifWindow.settingsService?.dndEnabled ?? false
                onClearRequested: notifWindow.clearRequested()
                onDndRequested: enabled => {
                    if (!notifWindow.settingsService)
                        return
                    notifWindow.settingsService.dndEnabled = enabled
                    notifWindow.settingsService.saveSettings(false)
                }
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 0
                theme: notifWindow.theme
            }
        }
    }
}
