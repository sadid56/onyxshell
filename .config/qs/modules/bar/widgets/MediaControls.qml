import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

ClippingRectangle {
    id: mediaRoot
    Layout.fillWidth: true
    height: 120
    radius: Design.radius.lg
    color: mediaRoot.theme.getColor("surfaceVariant")
    property var theme: rootTheme
    property var mediaService: null
    property string mediaStatus: mediaService ? mediaService.mediaStatus : "Stopped"
    property bool optimisticPlaying: mediaStatus === "Playing"
    onMediaStatusChanged: {
        optimisticSyncTimer.stop();
        optimisticPlaying = (mediaStatus === "Playing");
    }
    Timer {
        id: optimisticSyncTimer
        interval: 450
        repeat: false
        onTriggered: mediaRoot.optimisticPlaying = (mediaRoot.mediaStatus === "Playing")
    }
    property string mediaTitle: mediaService ? mediaService.mediaTitle : "No media playing"
    property string mediaArtist: mediaService ? mediaService.mediaArtist : ""
    property string mediaArtUrl: mediaService ? mediaService.mediaArtUrl : ""
    property int mediaPosition: mediaService ? mediaService.mediaPosition : 0
    property int mediaLength: mediaService ? mediaService.mediaLength : 0
    readonly property bool isPlaying: optimisticPlaying
    readonly property bool hasMedia: mediaStatus !== "Stopped" && mediaTitle !== "" && mediaTitle !== "No media playing"
    signal controlAction(string action)

    function formatTime(secs) {
        if (isNaN(secs) || secs < 0) return "0:00";
        var m = Math.floor(secs / 60);
        var s = secs % 60;
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    Image {
        id: bgCoverArt
        anchors.fill: parent
        source: mediaRoot.mediaArtUrl
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(360, 120)
        opacity: 0.18
        visible: mediaRoot.hasMedia && mediaRoot.mediaArtUrl !== ""
        asynchronous: true
    }
    Rectangle {
        anchors.fill: parent
        color: mediaRoot.theme.getColor("surfaceVariant")
        opacity: (mediaRoot.hasMedia && mediaRoot.mediaArtUrl !== "") ? 0.65 : 0.0
    }
    RowLayout {
        anchors.fill: parent
        anchors.margins: Design.space.inset
        spacing: Design.space.inset
        MediaAlbumArt {
            theme: mediaRoot.theme
            mediaArtUrl: mediaRoot.mediaArtUrl
            hasMedia: mediaRoot.hasMedia
            Layout.alignment: Qt.AlignVCenter
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Design.space.tight
            Layout.alignment: Qt.AlignVCenter
            RowLayout {
                Layout.fillWidth: true
                spacing: Design.space.sm
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Design.space.micro
                    Layout.alignment: Qt.AlignVCenter
                    UI.Typography {
                        theme: mediaRoot.theme
                        text: mediaRoot.mediaTitle
                        variant: "titleSmall"
                        colorRole: "onSurface"
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    UI.Typography {
                        theme: mediaRoot.theme
                        text: mediaRoot.mediaArtist !== "" ? mediaRoot.mediaArtist : (mediaRoot.hasMedia ? "Unknown Artist" : "")
                        variant: "bodySmall"
                        colorRole: "outline"
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    UI.Typography {
                        theme: mediaRoot.theme
                        text: mediaRoot.mediaLength > 0 ? (mediaRoot.formatTime(mediaRoot.mediaPosition) + " / " + mediaRoot.formatTime(mediaRoot.mediaLength)) : (mediaRoot.hasMedia ? "0:00 / 0:00" : "")
                        variant: "bodySmall"
                        font.bold: true
                        colorRole: "outline"
                        Layout.topMargin: Design.space.micro
                    }
                }

                Rectangle {
                    width: 46
                    height: 46
                    radius: Design.radius.panel
                    color: mediaRoot.theme.getColor("primary")
                    Layout.alignment: Qt.AlignVCenter
                    IconImage {
                        anchors.centerIn: parent
                        width: 18
                        height: 18
                        source: shellConfig.getIcon(mediaRoot.isPlaying ? "media/pause.svg" : "media/play.svg")
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            colorization: 1.0
                            colorizationColor: mediaRoot.theme.getColor("onPrimary")
                        }
                    }
                    UI.ActionArea {
                        label: "Play or pause"
                        anchors.fill: parent
                        onEntered: parent.scale = Design.animated ? 1.08 : 1
                        onExited: parent.scale = 1.0
                        onActivated: {
                            mediaRoot.optimisticPlaying = !mediaRoot.optimisticPlaying;
                            optimisticSyncTimer.restart();
                            if (mediaRoot.mediaService) mediaRoot.mediaService.playPause();
                            mediaRoot.controlAction("play-pause");
                        }
                    }
                    Behavior on scale { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.spring } }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Design.space.sm
                Layout.alignment: Qt.AlignVCenter
                IconImage {
                    width: 16
                    height: 16
                    source: shellConfig.getIcon("media/skip-back.svg")
                    opacity: 0.85
                    Layout.alignment: Qt.AlignVCenter
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: mediaRoot.theme.getColor("onSurface")
                    }
                    UI.ActionArea {
                        label: "Previous track"
                        anchors.fill: parent
                        onEntered: { parent.scale = Design.animated ? 1.1 : 1; parent.opacity = 1.0; }
                        onExited: { parent.scale = 1.0; parent.opacity = 0.85; }
                        onActivated: {
                            if (mediaRoot.mediaService) mediaRoot.mediaService.previous();
                            mediaRoot.controlAction("previous");
                        }
                    }
                    Behavior on scale { NumberAnimation { duration: Design.motion.instant } }
                }
                MediaWaveProgressBar {
                    id: waveCanvas
                    Layout.fillWidth: true
                    height: 14
                    Layout.alignment: Qt.AlignVCenter
                    theme: mediaRoot.theme
                    mediaService: mediaRoot.mediaService
                    isPlaying: mediaRoot.isPlaying
                    isWindowActive: (typeof mediaWindow !== "undefined" && mediaWindow) ? Boolean(mediaWindow.active || (mediaWindow.visible && mediaWindow.opacity > 0.01)) : true
                    mediaLength: mediaRoot.mediaLength
                    mediaPosition: mediaRoot.mediaPosition
                }
                IconImage {
                    width: 16
                    height: 16
                    source: shellConfig.getIcon("media/skip-forward.svg")
                    opacity: 0.85
                    Layout.alignment: Qt.AlignVCenter
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: mediaRoot.theme.getColor("onSurface")
                    }
                    UI.ActionArea {
                        label: "Next track"
                        anchors.fill: parent
                        onEntered: { parent.scale = Design.animated ? 1.1 : 1; parent.opacity = 1.0; }
                        onExited: { parent.scale = 1.0; parent.opacity = 0.85; }
                        onActivated: {
                            if (mediaRoot.mediaService) mediaRoot.mediaService.next();
                            mediaRoot.controlAction("next");
                        }
                    }
                    Behavior on scale { NumberAnimation { duration: Design.motion.instant } }
                }
            }
        }
    }
}
