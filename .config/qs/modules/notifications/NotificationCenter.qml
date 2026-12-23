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

    readonly property int safeWidth: notifWindow.width > 0 ? notifWindow.width : (notifWindow.screen ? notifWindow.screen.width : 1920)
    readonly property int safeHeight: notifWindow.height > 0 ? notifWindow.height : (notifWindow.screen ? notifWindow.screen.height : 1080)
    readonly property int expandedWidth: Math.max(1, Math.min(440, safeWidth - 2 * hyprGap))
    readonly property int collapsedWidth: (statusBar && statusBar.rightIslandBaseWidth > 0) ? statusBar.rightIslandBaseWidth : 230
    readonly property int expandedHeight: Math.max(1, Math.min(670, safeHeight - currentBarHeight - 2 * hyprGap))

    readonly property var activeNotifs: (root?.activeNotifs) ? root.activeNotifs : ((typeof popupManager !== "undefined" && popupManager.activeNotifs) ? popupManager.activeNotifs : [])
    property int notifCount: activeNotifs.length
    property bool powerProfileExpanded: false
    property bool soundExpanded: false
    property bool mixerExpanded: false
    property bool bluetoothExpanded: false
    property bool micExpanded: false
    property bool nightLightExpanded: false
    property bool recordExpanded: false
    property bool recordSystemAudio: root?.settingsService ? root.settingsService.recordingSystemAudio : true
    property bool recordMicConsent: false

    readonly property bool anyExpanded: powerProfileExpanded || soundExpanded || bluetoothExpanded || micExpanded || nightLightExpanded || recordExpanded

    function toggleExpanded(section) {
        const nextPower = section === "powerProfile" ? !powerProfileExpanded : false;
        const nextSound = section === "sound" ? !soundExpanded : false;
        const nextBt = section === "bluetooth" ? !bluetoothExpanded : false;
        const nextMic = section === "mic" ? !micExpanded : false;
        const nextNight = section === "nightLight" ? !nightLightExpanded : false;
        const nextRecord = section === "record" ? !recordExpanded : false;

        powerProfileExpanded = nextPower;
        soundExpanded = nextSound;
        if (!nextSound) mixerExpanded = false;
        bluetoothExpanded = nextBt;
        micExpanded = nextMic;
        nightLightExpanded = nextNight;
        recordExpanded = nextRecord;
    }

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
            notifWindow.mixerExpanded = false;
            notifWindow.recordExpanded = false;
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: notifWindow.active = false
    }

    readonly property int currentBarHeight: (root?.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 36
    readonly property int hyprGap: 8
    readonly property bool isBottomBar: root?.settingsService?.barPosition === "bottom"
    readonly property int popupTopY: isBottomBar
        ? Math.max(hyprGap, safeHeight - currentBarHeight - hyprGap - expandedHeight)
        : currentBarHeight + hyprGap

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
        radius: Design.radius.panel
        color: notifWindow.theme.getColor("surface")
        border.width: 1
        border.color: Qt.alpha(notifWindow.theme.getColor("outlineVariant"), 0.3)
        clip: true
        opacity: notifWindow.active ? 1.0 : 0.0
        scale: notifWindow.active ? 1.0 : 0.96
        transformOrigin: notifWindow.isBottomBar ? Item.BottomRight : Item.TopRight

        transform: Translate {
            y: notifWindow.active ? 0 : (notifWindow.isBottomBar ? 12 : -12)
            Behavior on y { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }
        }

        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }
        Behavior on opacity { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.standard } }

        layer.enabled: Design.shadowsEnabled && notifWindow.visible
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
                onTogglePowerProfile: notifWindow.toggleExpanded("powerProfile")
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
                caffeineActive: Boolean(root?.shellState && root.shellState.caffeineEnabled)
                caffeineDuration: root?.shellState ? root.shellState.caffeineDurationText : "00:00"
                gamingActive: Boolean(root?.shellState && root.shellState.gamingModeEnabled)
                recordingActive: Boolean(root?.recordingService && root.recordingService.isRecording)
                recordingDuration: root?.recordingService ? root.recordingService.durationText : ""
                recordExpanded: notifWindow.recordExpanded
                onToggleMute: stats.toggleMute(stats.speaker)
                onToggleSoundExpanded: notifWindow.toggleExpanded("sound")
                onToggleBluetoothExpanded: notifWindow.toggleExpanded("bluetooth")
                onToggleMicMute: stats.toggleMute(stats.mic)
                onToggleNightLight: stats.setNightLight(!stats.nightLightEnabled, stats.nightLightValue)
                onToggleMicExpanded: notifWindow.toggleExpanded("mic")
                onToggleNightLightExpanded: notifWindow.toggleExpanded("nightLight")
                onToggleCaffeine: if (root?.shellState) root.shellState.toggleCaffeine()
                onToggleGaming: if (root?.shellState) root.shellState.toggleGamingMode()
                onToggleRecordExpanded: {
                    if (root?.recordingService && root.recordingService.isRecording) {
                        root.recordingService.stopRecording();
                        notifWindow.recordExpanded = false;
                    } else {
                        notifWindow.toggleExpanded("record");
                    }
                }
            }

            Flickable {
                id: expandedScroll
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.preferredHeight: Math.min(Math.max(0, expandedCol.implicitHeight), Math.max(160, Math.round(notifWindow.expandedHeight * 0.36)))
                Layout.maximumHeight: Math.max(160, Math.round(notifWindow.expandedHeight * 0.36))
                visible: notifWindow.anyExpanded || height > 1
                contentHeight: expandedCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                interactive: contentHeight > height

                ColumnLayout {
                    id: expandedCol
                    width: expandedScroll.width
                    spacing: Design.space.sm

            Rectangle {
                id: recordPanel
                Layout.fillWidth: true
                implicitHeight: notifWindow.recordExpanded ? (recordPanelCol.implicitHeight + 16) : 0
                Layout.preferredHeight: implicitHeight
                visible: notifWindow.recordExpanded || opacity > 0.01
                opacity: notifWindow.recordExpanded ? 1.0 : 0.0
                clip: true
                radius: Design.radius.card
                color: Qt.alpha(notifWindow.theme.getColor("surfaceVariant"), 0.45)

                Behavior on implicitHeight { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter } }
                Behavior on opacity { NumberAnimation { duration: Design.motion.fast } }

                ColumnLayout {
                    id: recordPanelCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Design.space.sm
                    spacing: Design.space.sm

                    UI.Typography {
                        visible: !root?.recordingService || !root.recordingService.available
                        Layout.fillWidth: true
                        theme: notifWindow.theme
                        text: "Install wf-recorder or gpu-screen-recorder to enable screen recording."
                        variant: "bodySmall"
                        colorRole: "onSurfaceVariant"
                        wrapMode: Text.WordWrap
                    }

                    UI.Typography {
                        visible: Boolean(root?.recordingService && root.recordingService.lastError !== "")
                        Layout.fillWidth: true
                        theme: notifWindow.theme
                        text: root?.recordingService ? root.recordingService.lastError : ""
                        variant: "bodySmall"
                        color: notifWindow.theme.getColor("error")
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        visible: Boolean(root?.recordingService && root.recordingService.available)
                        Layout.fillWidth: true
                        spacing: Design.space.xs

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
                        visible: Boolean(root?.recordingService && root.recordingService.available)
                        Layout.fillWidth: true
                        spacing: Design.space.xs

                        UI.Button {
                            Layout.fillWidth: true
                            radius: height / 2
                            theme: notifWindow.theme
                            icon: "system/monitor.svg"
                            active: true
                            text: "Monitor"
                            onClicked: {
                                notifWindow.recordExpanded = false;
                                notifWindow.active = false;
                                root.recordingService.startRecording("monitor", notifWindow.recordSystemAudio, notifWindow.recordMicConsent);
                            }
                        }

                        UI.Button {
                            visible: Boolean(root?.recordingService && root.recordingService.regionSupported)
                            Layout.fillWidth: true
                            radius: height / 2
                            theme: notifWindow.theme
                            icon: "actions/crop.svg"
                            text: "Region"
                            onClicked: {
                                notifWindow.recordExpanded = false;
                                notifWindow.active = false;
                                root.recordingService.startRecording("region", notifWindow.recordSystemAudio, notifWindow.recordMicConsent);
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
                Layout.preferredHeight: 38
                visible: notifWindow.soundExpanded
                radius: height / 2
                color: notifWindow.mixerExpanded
                    ? Qt.alpha(notifWindow.theme.getColor("primaryContainer"), 0.55)
                    : (mixerBtnArea.containsMouse
                        ? Qt.alpha(notifWindow.theme.getColor("surfaceVariant"), 0.85)
                        : Qt.alpha(notifWindow.theme.getColor("surfaceVariant"), 0.42))
                border.width: 1
                border.color: notifWindow.mixerExpanded
                    ? Qt.alpha(notifWindow.theme.getColor("primary"), 0.4)
                    : Qt.alpha(notifWindow.theme.getColor("outlineVariant"), 0.22)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Design.space.md
                    anchors.rightMargin: Design.space.md
                    spacing: Design.space.sm

                    UI.Icon {
                        size: Design.icon.sm
                        icon: "audio/speaker.svg"
                        color: notifWindow.mixerExpanded
                            ? notifWindow.theme.getColor("primary")
                            : notifWindow.theme.getColor("onSurfaceVariant")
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
                        size: Design.icon.sm
                        icon: "actions/chevron-down.svg"
                        color: notifWindow.mixerExpanded
                            ? notifWindow.theme.getColor("primary")
                            : notifWindow.theme.getColor("onSurfaceVariant")
                        rotation: notifWindow.mixerExpanded ? 180 : 0
                        Behavior on rotation { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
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
                Layout.topMargin: Design.space.xs
                Layout.bottomMargin: Design.space.micro
            }

            NotifSection {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 0
                theme: notifWindow.theme
            }
        }
    }
}
