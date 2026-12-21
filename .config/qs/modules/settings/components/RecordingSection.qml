import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: recordingRoot
    Layout.fillWidth: true
    spacing: Design.space.inset

    property var theme: rootTheme
    property var settingsService
    readonly property var recordingService: root?.recordingService ?? null

    readonly property var qualityOptions: [
        { label: "Standard", value: "standard" },
        { label: "High", value: "high" }
    ]

    RowLayout {
        spacing: Design.space.sm
        UI.Icon {
            size: Design.icon.md
            icon: "actions/crop.svg"
            color: recordingRoot.theme.getColor("primary")
        }
        UI.Typography {
            theme: recordingRoot.theme
            text: "Screen Recording"
            variant: "titleSmall"
            font.bold: true
            colorRole: "onSurface"
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: backendText.implicitHeight + Design.space.md * 2
        radius: Design.radius.card
        color: Qt.alpha(recordingRoot.theme.getColor("surfaceVariant"), 0.45)

        UI.Typography {
            id: backendText
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Design.space.md
            theme: recordingRoot.theme
            text: (recordingRoot.recordingService && recordingRoot.recordingService.available)
                ? ("Detected backend: " + recordingRoot.recordingService.backend + (recordingRoot.recordingService.regionSupported ? " (monitor & region capture supported)" : " (monitor capture supported; install slurp for region capture)"))
                : "No recording backend detected. Install 'wf-recorder' or 'gpu-screen-recorder' to enable recording."
            variant: "bodySmall"
            colorRole: "onSurfaceVariant"
            wrapMode: Text.WordWrap
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Design.space.xs

        UI.Typography {
            theme: recordingRoot.theme
            text: "Output Directory"
            variant: "labelMedium"
            colorRole: "onSurface"
        }

        UI.Input {
            Layout.fillWidth: true
            theme: recordingRoot.theme
            placeholderText: "~/Videos (default)"
            text: recordingRoot.settingsService ? recordingRoot.settingsService.recordingDir : ""
            onEditingFinished: {
                if (!recordingRoot.settingsService) return;
                recordingRoot.settingsService.recordingDir = text.trim();
                recordingRoot.settingsService.saveSettings(false);
            }
        }
    }

    SettingSegmentRow {
        theme: recordingRoot.theme
        icon: "system/gpu.svg"
        title: "Encoding Quality"
        options: recordingRoot.qualityOptions
        currentValue: recordingRoot.settingsService ? recordingRoot.settingsService.recordingQuality : "standard"
        onSelected: val => {
            if (!recordingRoot.settingsService) return;
            recordingRoot.settingsService.recordingQuality = val;
            recordingRoot.settingsService.saveSettings(false);
        }
    }

    SettingSwitchRow {
        theme: recordingRoot.theme
        icon: "audio/speaker.svg"
        title: "Include System Audio by Default"
        checked: recordingRoot.settingsService ? recordingRoot.settingsService.recordingSystemAudio : true
        onToggled: val => {
            if (!recordingRoot.settingsService) return;
            recordingRoot.settingsService.recordingSystemAudio = val;
            recordingRoot.settingsService.saveSettings(false);
        }
    }

    SettingSwitchRow {
        theme: recordingRoot.theme
        icon: "audio/mic.svg"
        title: "Allow Microphone Recording (Explicit Opt-In)"
        subtitle: "Disabled by default so microphone audio is never captured silently"
        checked: recordingRoot.settingsService ? recordingRoot.settingsService.recordingMicAudio : false
        onToggled: val => {
            if (!recordingRoot.settingsService) return;
            recordingRoot.settingsService.recordingMicAudio = val;
            recordingRoot.settingsService.saveSettings(false);
        }
    }
}
