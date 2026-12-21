import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: indicatorsRoot
    spacing: Design.space.xs
    Layout.alignment: Qt.AlignVCenter

    property var barWindow: null
    readonly property var theme: barWindow ? barWindow.theme : rootTheme
    readonly property var shellState: root?.shellState ?? null
    readonly property var privacyService: root?.privacyService ?? null
    readonly property var recordingService: root?.recordingService ?? null
    readonly property var usbStorageService: root?.usbStorageService ?? null
    readonly property var clipboardService: root?.clipboardService ?? null
    readonly property var settingsService: root?.settingsService ?? null

    readonly property bool showMic: Boolean(privacyService && privacyService.micActive && (!settingsService || settingsService.showMicIndicator))
    readonly property bool showScreenShare: Boolean(privacyService && privacyService.externalScreenShareActive && (!settingsService || settingsService.showScreenCaptureIndicator))
    readonly property bool showRecording: Boolean(recordingService && recordingService.isRecording)
    readonly property bool showCaffeine: Boolean(shellState && shellState.caffeineEnabled)
    readonly property bool showGaming: Boolean(shellState && shellState.gamingModeEnabled)
    readonly property bool showClipPrivate: Boolean(clipboardService && clipboardService.sensitiveMode)
    readonly property bool showUsb: Boolean(usbStorageService && usbStorageService.hasDrives)

    visible: showMic || showScreenShare || showRecording || showCaffeine || showGaming || showClipPrivate || showUsb

    Rectangle {
        id: recordPill
        visible: indicatorsRoot.showRecording
        implicitHeight: 26
        implicitWidth: recRow.implicitWidth + 14
        radius: height / 2
        color: recArea.containsMouse
            ? indicatorsRoot.theme.getColor("error")
            : Qt.alpha(indicatorsRoot.theme.getColor("error"), 0.85)
        Layout.alignment: Qt.AlignVCenter

        RowLayout {
            id: recRow
            anchors.centerIn: parent
            spacing: Design.space.xs

            Rectangle {
                width: 7
                height: 7
                radius: 4
                color: indicatorsRoot.theme.getColor("onError")
            }

            UI.Typography {
                theme: indicatorsRoot.theme
                text: indicatorsRoot.recordingService ? indicatorsRoot.recordingService.durationText : "00:00"
                variant: "labelSmall"
                font.bold: true
                color: indicatorsRoot.theme.getColor("onError")
            }

            UI.Icon {
                size: Design.icon.tiny
                icon: "actions/dismiss.svg"
                color: indicatorsRoot.theme.getColor("onError")
            }
        }

        UI.ActionArea {
            id: recArea
            anchors.fill: parent
            label: "Stop screen recording"
            onActivated: if (indicatorsRoot.recordingService) indicatorsRoot.recordingService.stopRecording()
        }

        ToolTip.visible: recArea.containsMouse
        ToolTip.delay: 300
        ToolTip.text: "Recording active — click to stop"
    }

    Rectangle {
        id: screenSharePill
        visible: indicatorsRoot.showScreenShare
        implicitHeight: 26
        implicitWidth: 26
        radius: height / 2
        color: Qt.alpha(indicatorsRoot.theme.getColor("error"), 0.22)
        border.width: 1
        border.color: Qt.alpha(indicatorsRoot.theme.getColor("error"), 0.55)
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            anchors.centerIn: parent
            size: Design.icon.sm
            icon: "system/monitor.svg"
            color: indicatorsRoot.theme.getColor("error")
        }

        HoverHandler { id: shareHover }
        ToolTip.visible: shareHover.hovered
        ToolTip.delay: 250
        ToolTip.text: indicatorsRoot.privacyService ? indicatorsRoot.privacyService.screenShareTooltip : "Screen capture active"
    }

    Rectangle {
        id: micPill
        visible: indicatorsRoot.showMic
        implicitHeight: 26
        implicitWidth: 26
        radius: height / 2
        color: micArea.containsMouse
            ? Qt.alpha(indicatorsRoot.theme.getColor("tertiary"), 0.35)
            : Qt.alpha(indicatorsRoot.theme.getColor("tertiary"), 0.2)
        border.width: 1
        border.color: Qt.alpha(indicatorsRoot.theme.getColor("tertiary"), 0.55)
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            anchors.centerIn: parent
            size: Design.icon.sm
            icon: "audio/mic.svg"
            color: indicatorsRoot.theme.getColor("tertiary")
        }

        UI.ActionArea {
            id: micArea
            anchors.fill: parent
            label: "Open microphone controls"
            onActivated: {
                if (root?.popupManager) {
                    root.popupManager.openMicControls(indicatorsRoot.barWindow ? indicatorsRoot.barWindow.getNotifX() : undefined);
                }
            }
        }

        ToolTip.visible: micArea.containsMouse
        ToolTip.delay: 250
        ToolTip.text: indicatorsRoot.privacyService ? indicatorsRoot.privacyService.micTooltip : "Microphone active"
    }

    Rectangle {
        id: clipPrivatePill
        visible: indicatorsRoot.showClipPrivate
        implicitHeight: 26
        implicitWidth: 26
        radius: height / 2
        color: clipArea.containsMouse
            ? Qt.alpha(indicatorsRoot.theme.getColor("primary"), 0.3)
            : Qt.alpha(indicatorsRoot.theme.getColor("surfaceVariant"), 0.75)
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            anchors.centerIn: parent
            size: Design.icon.sm
            icon: "system/lock-closed.svg"
            color: indicatorsRoot.theme.getColor("primary")
        }

        UI.ActionArea {
            id: clipArea
            anchors.fill: parent
            label: "Disable clipboard sensitive mode"
            onActivated: if (indicatorsRoot.clipboardService) indicatorsRoot.clipboardService.toggleSensitiveMode()
        }

        ToolTip.visible: clipArea.containsMouse
        ToolTip.delay: 250
        ToolTip.text: "Clipboard sensitive mode active (history paused) — click to resume"
    }

    Rectangle {
        id: gamingPill
        visible: indicatorsRoot.showGaming
        implicitHeight: 26
        implicitWidth: 26
        radius: height / 2
        color: gamingArea.containsMouse
            ? indicatorsRoot.theme.getColor("primary")
            : indicatorsRoot.theme.getColor("primaryContainer")
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            anchors.centerIn: parent
            size: Design.icon.sm
            icon: "system/zap.svg"
            color: gamingArea.containsMouse
                ? indicatorsRoot.theme.getColor("onPrimary")
                : indicatorsRoot.theme.getColor("onPrimaryContainer")
        }

        UI.ActionArea {
            id: gamingArea
            anchors.fill: parent
            label: "Toggle gaming mode"
            onActivated: if (indicatorsRoot.shellState) indicatorsRoot.shellState.toggleGamingMode()
        }

        ToolTip.visible: gamingArea.containsMouse
        ToolTip.delay: 250
        ToolTip.text: "Gaming Mode active — click to disable"
    }

    Rectangle {
        id: caffeinePill
        visible: indicatorsRoot.showCaffeine
        implicitHeight: 26
        implicitWidth: 26
        radius: height / 2
        color: caffArea.containsMouse
            ? Qt.alpha(indicatorsRoot.theme.getColor("tertiary"), 0.35)
            : Qt.alpha(indicatorsRoot.theme.getColor("surfaceVariant"), 0.75)
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            anchors.centerIn: parent
            size: Design.icon.sm
            icon: "system/sun.svg"
            color: indicatorsRoot.theme.getColor("tertiary")
        }

        UI.ActionArea {
            id: caffArea
            anchors.fill: parent
            label: "Disable Caffeine"
            onActivated: if (indicatorsRoot.shellState) indicatorsRoot.shellState.toggleCaffeine()
        }

        ToolTip.visible: caffArea.containsMouse
        ToolTip.delay: 250
        ToolTip.text: "Caffeine active (automatic idle dimming, lock and suspend inhibited) — click to disable"
    }

    Rectangle {
        id: usbPill
        visible: indicatorsRoot.showUsb
        implicitHeight: 26
        implicitWidth: usbRow.implicitWidth + 12
        radius: height / 2
        color: usbArea.containsMouse
            ? Qt.alpha(indicatorsRoot.theme.getColor("primary"), 0.25)
            : Qt.alpha(indicatorsRoot.theme.getColor("surfaceVariant"), 0.75)
        Layout.alignment: Qt.AlignVCenter

        RowLayout {
            id: usbRow
            anchors.centerIn: parent
            spacing: Design.space.micro

            UI.Icon {
                size: Design.icon.sm
                icon: "system/swap.svg"
                color: indicatorsRoot.theme.getColor("primary")
            }

            UI.Typography {
                visible: (indicatorsRoot.usbStorageService?.driveCount ?? 0) > 1
                theme: indicatorsRoot.theme
                text: String(indicatorsRoot.usbStorageService?.driveCount ?? "")
                variant: "labelSmall"
                colorRole: "onSurface"
            }
        }

        UI.ActionArea {
            id: usbArea
            anchors.fill: parent
            label: "Manage removable storage"
            onActivated: {
                if (root?.popupManager) {
                    var pos = usbPill.mapToItem(null, 0, 0);
                    root.popupManager.toggleLoaderActive(root.popupManager.usbStorageLoader, pos.x + usbPill.width / 2);
                }
            }
        }

        ToolTip.visible: usbArea.containsMouse
        ToolTip.delay: 250
        ToolTip.text: "Removable storage connected — click to manage"
    }
}
