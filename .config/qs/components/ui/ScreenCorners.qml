import QtQuick
import "../../design"
import "../containers"

Item {
    id: corners

    property int radius: Tokens.radius.base
    property color color: Tokens.fallback.black
    property bool showTop: true
    property bool showBottom: true
    property bool isFullscreen: false

    visible: !isFullscreen

    component CornerWindow: LayerWindow {
        id: panel
        required property bool atRight
        required property bool atBottom
        required property int size
        required property color tint

        fillScreen: false
        implicitWidth: size
        implicitHeight: size
        anchors {
            top: !panel.atBottom
            bottom: panel.atBottom
            left: !panel.atRight
            right: panel.atRight
        }
        CornerShape {
            anchors.fill: parent
            alignRight: panel.atRight
            alignBottom: panel.atBottom
            color: panel.tint
        }
    }

    Instantiator {
        model: 4
        delegate: CornerWindow {
            required property int index
            atRight: index % 2 === 1
            atBottom: index >= 2
            size: corners.radius
            tint: corners.color
            visible: corners.visible && size > 0 && (atBottom ? corners.showBottom : corners.showTop)
        }
    }
}
