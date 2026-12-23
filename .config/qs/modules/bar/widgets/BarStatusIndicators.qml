import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../../components/ui" as UI
import "../../../design"

RowLayout {
    id: indicatorsRoot
    spacing: Tokens.space.xs
    Layout.alignment: Qt.AlignVCenter

    property var theme: UiDefaults.theme
    property bool showMic: false
    property bool showScreenShare: false
    property bool showRecording: false
    property bool showCaffeine: false
    property bool showGaming: false
    property int driveCount: 0
    property string recordingDuration: "00:00"
    property string caffeineDuration: "00:00"
    property string screenShareTooltip: "Screen capture active"
    property string micTooltip: "Microphone active"

    signal stopRecordingRequested
    signal micControlsRequested
    signal gamingToggleRequested
    signal caffeineToggleRequested
    signal storageRequested(real centerX)

    readonly property bool hasIndicators: showMic || showScreenShare || showRecording || showCaffeine || showGaming || driveCount > 0
    visible: hasIndicators

    Rectangle {
        id: recordPill
        visible: indicatorsRoot.showRecording
        implicitHeight: Tokens.bar.chip
        implicitWidth: recRow.implicitWidth + Tokens.space.md
        radius: Tokens.radius.md
        color: recArea.containsMouse ? Qt.alpha(indicatorsRoot.theme.getColor("surfaceVariant"), 0.7) : "transparent"
        Layout.alignment: Qt.AlignVCenter

        RowLayout {
            id: recRow
            anchors.centerIn: parent
            spacing: Tokens.space.tight

            Rectangle {
                width: Tokens.bar.indicator
                height: Tokens.bar.indicator
                radius: width / 2
                color: indicatorsRoot.theme.getColor("error")

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    running: indicatorsRoot.showRecording && Tokens.animated
                    NumberAnimation {
                        to: 0.35
                        duration: Tokens.motion.pulse
                        easing.type: Tokens.motion.oscillate
                    }
                    NumberAnimation {
                        to: 1.0
                        duration: Tokens.motion.pulse
                        easing.type: Tokens.motion.oscillate
                    }
                }
            }

            UI.Typography {
                theme: indicatorsRoot.theme
                text: indicatorsRoot.recordingDuration
                variant: "labelMedium"
                font.weight: Font.Bold
                font.letterSpacing: 0.5
                color: indicatorsRoot.theme.getColor("onSurface")
            }
        }

        UI.ActionArea {
            id: recArea
            anchors.fill: parent
            label: "Stop screen recording"
            onActivated: indicatorsRoot.stopRecordingRequested()
        }

        ToolTip.visible: recArea.containsMouse
        ToolTip.delay: 300
        ToolTip.text: "Recording active — click to stop"
    }

    Rectangle {
        id: screenSharePill
        visible: indicatorsRoot.showScreenShare
        implicitHeight: Tokens.bar.chip
        implicitWidth: Tokens.bar.chip
        radius: Tokens.radius.md
        color: shareHover.hovered ? Qt.alpha(indicatorsRoot.theme.getColor("surfaceVariant"), 0.7) : "transparent"
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            anchors.centerIn: parent
            size: Tokens.icon.md
            icon: "system/monitor.svg"
            color: indicatorsRoot.theme.getColor("error")
        }

        HoverHandler {
            id: shareHover
        }
        ToolTip.visible: shareHover.hovered
        ToolTip.delay: 250
        ToolTip.text: indicatorsRoot.screenShareTooltip
    }

    Rectangle {
        id: micPill
        visible: indicatorsRoot.showMic
        implicitHeight: Tokens.bar.chip
        implicitWidth: Tokens.bar.chip
        radius: Tokens.radius.md
        color: micArea.containsMouse ? Qt.alpha(indicatorsRoot.theme.getColor("surfaceVariant"), 0.7) : "transparent"
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            anchors.centerIn: parent
            size: Tokens.icon.md
            icon: "audio/mic.svg"
            color: indicatorsRoot.theme.getColor("tertiary")
        }

        UI.ActionArea {
            id: micArea
            anchors.fill: parent
            label: "Open microphone controls"
            onActivated: indicatorsRoot.micControlsRequested()
        }

        ToolTip.visible: micArea.containsMouse
        ToolTip.delay: 250
        ToolTip.text: indicatorsRoot.micTooltip
    }

    Rectangle {
        id: gamingPill
        visible: indicatorsRoot.showGaming
        implicitHeight: Tokens.control.compact
        implicitWidth: Tokens.control.compact
        radius: height / 2
        color: gamingArea.containsMouse ? indicatorsRoot.theme.getColor("primary") : indicatorsRoot.theme.getColor("primaryContainer")
        Layout.alignment: Qt.AlignVCenter

        UI.Icon {
            anchors.centerIn: parent
            size: Tokens.icon.sm
            icon: "system/zap.svg"
            color: gamingArea.containsMouse ? indicatorsRoot.theme.getColor("onPrimary") : indicatorsRoot.theme.getColor("onPrimaryContainer")
        }

        UI.ActionArea {
            id: gamingArea
            anchors.fill: parent
            label: "Toggle gaming mode"
            onActivated: indicatorsRoot.gamingToggleRequested()
        }

        ToolTip.visible: gamingArea.containsMouse
        ToolTip.delay: 250
        ToolTip.text: "Gaming Mode active — click to disable"
    }

    Rectangle {
        id: caffeinePill
        visible: indicatorsRoot.showCaffeine
        implicitHeight: Tokens.bar.chip
        implicitWidth: caffRow.implicitWidth + Tokens.space.md
        radius: Tokens.radius.md
        color: caffArea.containsMouse ? Qt.alpha(indicatorsRoot.theme.getColor("surfaceVariant"), 0.7) : "transparent"
        Layout.alignment: Qt.AlignVCenter

        RowLayout {
            id: caffRow
            anchors.centerIn: parent
            spacing: Tokens.space.tight

            UI.Icon {
                size: Tokens.icon.md
                icon: "system/coffee.svg"
                color: indicatorsRoot.theme.getColor("primary")
            }

            UI.Typography {
                theme: indicatorsRoot.theme
                text: indicatorsRoot.caffeineDuration
                variant: "labelMedium"
                font.weight: Font.Bold
                font.letterSpacing: 0.5
                color: indicatorsRoot.theme.getColor("onSurface")
            }
        }

        UI.ActionArea {
            id: caffArea
            anchors.fill: parent
            label: "Disable Caffeine"
            onActivated: indicatorsRoot.caffeineToggleRequested()
        }

        ToolTip.visible: caffArea.containsMouse
        ToolTip.delay: 250
        ToolTip.text: "Caffeine active (keep awake) — click to disable"
    }

    Rectangle {
        id: usbPill
        visible: indicatorsRoot.driveCount > 0
        implicitHeight: Tokens.bar.chip
        implicitWidth: usbRow.implicitWidth + Tokens.space.md
        radius: Tokens.radius.md
        color: usbArea.containsMouse ? Qt.alpha(indicatorsRoot.theme.getColor("surfaceVariant"), 0.7) : "transparent"
        Layout.alignment: Qt.AlignVCenter

        RowLayout {
            id: usbRow
            anchors.centerIn: parent
            spacing: Tokens.space.tight

            UI.Icon {
                size: Tokens.icon.md
                icon: "system/swap.svg"
                color: indicatorsRoot.theme.getColor("primary")
            }

            UI.Typography {
                visible: indicatorsRoot.driveCount > 1
                theme: indicatorsRoot.theme
                text: String(indicatorsRoot.driveCount)
                variant: "labelMedium"
                font.weight: Font.Bold
                colorRole: "onSurface"
            }
        }

        UI.ActionArea {
            id: usbArea
            anchors.fill: parent
            label: "Manage removable storage"
            onActivated: indicatorsRoot.storageRequested(usbPill.mapToItem(null, usbPill.width / 2, 0).x)
        }

        ToolTip.visible: usbArea.containsMouse
        ToolTip.delay: 250
        ToolTip.text: "Removable storage connected — click to manage"
    }
}
