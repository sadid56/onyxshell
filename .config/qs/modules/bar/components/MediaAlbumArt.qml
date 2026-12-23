import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import "../../../design"

ClippingRectangle {
    id: albumArtRect
    width: Tokens.artwork.album
    height: Tokens.artwork.album
    radius: Tokens.radius.card
    color: theme.getColor("surface")

    property var theme: UiDefaults.theme
    property string mediaArtUrl: ""
    property bool hasMedia: false

    Image {
        id: albumArtImage
        anchors.fill: parent
        source: albumArtRect.mediaArtUrl
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(156, 156)
        visible: albumArtRect.hasMedia && albumArtRect.mediaArtUrl !== "" && status === Image.Ready
        asynchronous: true
    }

    IconImage {
        anchors.centerIn: parent
        width: Tokens.icon.display
        height: Tokens.icon.display
        source: UiIcons.getIcon("media/music.svg")
        visible: !albumArtImage.visible
        layer.enabled: true
        layer.effect: MultiEffect {
            colorization: 1.0
            colorizationColor: albumArtRect.theme.getColor("primary")
        }
    }
}
