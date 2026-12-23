import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: mediaBarRoot

    property var theme: UiDefaults.theme
    property var mediaService
    signal mediaRequested
    property bool showDivider: false
    readonly property alias containsMouse: mainMouseArea.containsMouse

    readonly property bool isPlaying: mediaBarRoot.mediaService ? Boolean(mediaBarRoot.mediaService.isPlaying) : false
    readonly property bool hasMedia: mediaBarRoot.mediaService ? Boolean(mediaBarRoot.mediaService.hasMedia) : false

    implicitHeight: Tokens.bar.compactChip
    implicitWidth: hasMedia ? Math.min(Tokens.bar.mediaWidth, contentRow.implicitWidth + Tokens.space.md) : 0
    visible: opacity > 0.001
    opacity: hasMedia ? 1.0 : 0.0
    clip: true

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.enter
        }
    }
    Behavior on opacity {
        NumberAnimation {
            duration: Tokens.motion.normal
            easing.type: Tokens.motion.standard
        }
    }

    Layout.alignment: Qt.AlignVCenter

    MouseArea {
        id: mainMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: mediaBarRoot.mediaRequested()
    }

    RowLayout {
        id: contentRow
        anchors.fill: parent
        anchors.leftMargin: Tokens.space.micro
        anchors.rightMargin: Tokens.space.xs
        spacing: Tokens.space.sm

        Rectangle {
            visible: mediaBarRoot.showDivider
            width: Tokens.space.hairline
            height: Tokens.icon.md
            radius: Math.min(width, height) / 2
            color: mediaBarRoot.theme.getColor("outline")
            opacity: 0.45
            Layout.alignment: Qt.AlignVCenter
            Layout.rightMargin: Tokens.space.micro
        }

        UI.Icon {
            size: Tokens.icon.md
            icon: "media/music.svg"
            color: mediaBarRoot.isPlaying ? mediaBarRoot.theme.getColor("primary") : mediaBarRoot.theme.getColor("outline")
            opacity: mediaBarRoot.isPlaying ? 1.0 : 0.65
            Layout.alignment: Qt.AlignVCenter

            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.normal
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: Tokens.motion.normal
                }
            }
        }

        UI.Typography {
            theme: mediaBarRoot.theme
            Layout.fillWidth: true
            Layout.maximumWidth: Tokens.bar.mediaLimit
            Layout.alignment: Qt.AlignVCenter
            text: {
                if (!mediaBarRoot.mediaService)
                    return ""
                var t = mediaBarRoot.mediaService.mediaTitle || ""
                var a = mediaBarRoot.mediaService.mediaArtist || ""
                if (t === "No media playing" || t === "") {
                    return mediaBarRoot.mediaService.isPlaying ? "Playing Media" : ""
                }
                return a ? (t + " • " + a) : t
            }
            variant: "bodyMedium"
            font.bold: true
            colorRole: mediaBarRoot.isPlaying ? "onSurface" : "outline"
            opacity: mediaBarRoot.isPlaying ? 1.0 : 0.65
            elide: Text.ElideRight
            Behavior on opacity {
                NumberAnimation {
                    duration: Tokens.motion.normal
                }
            }
        }
    }
}
