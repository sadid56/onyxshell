import QtQuick
import Quickshell.Services.Pipewire
import "../core/PrivacyLogic.js" as PrivacyLogic

QtObject {
    id: privacyService

    property var recordingService: null

    readonly property var allNodes: Pipewire.ready && Pipewire.nodes ? Pipewire.nodes.values : []
    readonly property bool ownRecordingActive: Boolean(recordingService && recordingService.isRecording)
    readonly property string ownRecordingBackend: recordingService ? String(recordingService.backend || "") : ""

    readonly property var micApps: PrivacyLogic.collectMicCaptureApps(allNodes)
    readonly property bool micActive: micApps.length > 0
    readonly property string micTooltip: micActive
        ? ("Microphone in use: " + micApps.join(", "))
        : "Microphone idle"

    readonly property var screenShareApps: PrivacyLogic.collectScreenCaptureApps(
        allNodes,
        ownRecordingActive,
        ownRecordingBackend
    )
    readonly property bool externalScreenShareActive: screenShareApps.length > 0
    readonly property bool screenCaptureActive: externalScreenShareActive || ownRecordingActive
    readonly property string screenShareTooltip: externalScreenShareActive
        ? ("Screen capture active: " + screenShareApps.join(", "))
        : (ownRecordingActive ? "Screen recording active" : "No screen capture")
}
