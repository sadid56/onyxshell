import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import "../../../design"

ClippingRectangle {
    id: albumArtRect
    width: 78
    height: 78
    radius: Design.radius.card
    color: theme.getColor("surface")

    property var theme: rootTheme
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
        width: 32
        height: 32
        source: shellConfig.getIcon("media/music.svg")
        visible: !albumArtImage.visible
        layer.enabled: true
        layer.effect: MultiEffect {
            colorization: 1.0
            colorizationColor: albumArtRect.theme.getColor("primary")
        }
    }
}
