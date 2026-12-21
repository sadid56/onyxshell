import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: mediaBarRoot

    property var theme: rootTheme
    property var mediaService
    property var toggleMedia
    property bool showDivider: false
    readonly property alias containsMouse: mainMouseArea.containsMouse

    readonly property bool isPlaying: mediaBarRoot.mediaService ? Boolean(mediaBarRoot.mediaService.isPlaying) : false
    readonly property bool hasMedia: mediaBarRoot.mediaService ? Boolean(mediaBarRoot.mediaService.hasMedia) : false

    implicitHeight: 28
    implicitWidth: hasMedia ? Math.min(240, contentRow.implicitWidth + 12) : 0
    visible: opacity > 0.001
    opacity: hasMedia ? 1.0 : 0.0
    clip: true

    Behavior on implicitWidth { NumberAnimation { duration: Design.motion.slow; easing.type: Design.motion.enter } }
    Behavior on opacity { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.standard } }

    Layout.alignment: Qt.AlignVCenter

    MouseArea {
        id: mainMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (mediaBarRoot.toggleMedia) {
                mediaBarRoot.toggleMedia();
            } else if (root?.toggleLoaderActive && typeof mediaLoader !== "undefined" && typeof statusBar !== "undefined") {
                root.toggleLoaderActive(mediaLoader, statusBar.getMediaX());
            }
        }
    }

    RowLayout {
        id: contentRow
        anchors.fill: parent
        anchors.leftMargin: Design.space.micro
        anchors.rightMargin: Design.space.xs
        spacing: Design.space.sm

        Rectangle {
            visible: mediaBarRoot.showDivider
            width: 1
            height: 16
            radius: Math.min(width, height) / 2
            color: mediaBarRoot.theme.getColor("outline")
            opacity: 0.45
            Layout.alignment: Qt.AlignVCenter
            Layout.rightMargin: Design.space.micro
        }

        UI.Icon {
            size: Design.icon.md
            icon: "media/music.svg"
            color: mediaBarRoot.theme
                ? (mediaBarRoot.isPlaying ? mediaBarRoot.theme.getColor("primary") : mediaBarRoot.theme.getColor("outline"))
                : "#adc6ff"
            opacity: mediaBarRoot.isPlaying ? 1.0 : 0.65
            Layout.alignment: Qt.AlignVCenter

            Behavior on color { ColorAnimation { duration: Design.motion.normal } }
            Behavior on opacity { NumberAnimation { duration: Design.motion.normal } }
        }

        UI.Typography {
            theme: mediaBarRoot.theme
            Layout.fillWidth: true
            Layout.maximumWidth: 170
            Layout.alignment: Qt.AlignVCenter
            text: {
                if (!mediaBarRoot.mediaService) return "";
                var t = mediaBarRoot.mediaService.mediaTitle || "";
                var a = mediaBarRoot.mediaService.mediaArtist || "";
                if (t === "No media playing" || t === "") {
                    return mediaBarRoot.mediaService.isPlaying ? "Playing Media" : "";
                }
                return a ? (t + " • " + a) : t;
            }
            variant: "bodyMedium"
            font.bold: true
            colorRole: mediaBarRoot.isPlaying ? "onSurface" : "outline"
            opacity: mediaBarRoot.isPlaying ? 1.0 : 0.65
            elide: Text.ElideRight
            Behavior on opacity { NumberAnimation { duration: Design.motion.normal } }
        }
    }
}
