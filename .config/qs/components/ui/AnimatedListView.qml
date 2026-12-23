import QtQuick
import QtQuick.Layouts
import "../../design"

ListView {
    id: listViewRoot

    property var theme: UiDefaults.theme
    property color pillColor: listViewRoot.theme.getColor("surfaceVariant")
    property real pillRadius: Tokens.radius.md
    property real pillMargin: Tokens.space.tight
    property real defaultItemHeight: Tokens.list.row
    property int hoveredIndex: -1
    property int activeTargetIndex: currentIndex >= 0 ? currentIndex : hoveredIndex
    property bool showBottomFade: true
    property bool showPillOnlyOnHover: false

    currentIndex: -1
    clip: true
    spacing: Tokens.space.xs
    boundsBehavior: Flickable.StopAtBounds

    Timer {
        id: unhoverTimer
        interval: 60
        repeat: false
        onTriggered: {
            hoveredIndex = -1
            updateSelectionPill()
        }
    }

    function hoverItem(idx, targetY, targetHeight) {
        unhoverTimer.stop()
        hoveredIndex = idx
        selectionPill.animateMovement = true
        if (targetY !== undefined) {
            selectionPill.targetY = targetY
        } else {
            selectionPill.targetY = idx * (defaultItemHeight + spacing)
        }
        if (targetHeight !== undefined && targetHeight > 0) {
            selectionPill.targetHeight = targetHeight
        } else {
            selectionPill.targetHeight = defaultItemHeight
        }
    }

    function unhoverItem(idx) {
        if (hoveredIndex === idx) {
            unhoverTimer.restart()
        }
    }

    function isItemHighlighted(idx) {
        return (hoveredIndex !== -1) ? (hoveredIndex === idx) : (currentIndex === idx)
    }

    function updateSelectionPill(instant) {
        if (instant)
            selectionPill.animateMovement = false
        var targetIdx = (hoveredIndex >= 0 && hoveredIndex < count) ? hoveredIndex : currentIndex
        if (targetIdx >= 0 && targetIdx < count) {
            selectionPill.targetY = targetIdx * (defaultItemHeight + spacing)
            selectionPill.targetHeight = defaultItemHeight
        }
        if (instant) {
            Qt.callLater(() => {
                selectionPill.animateMovement = true
            })
        }
    }

    onCountChanged: {
        if (hoveredIndex >= count) {
            hoveredIndex = -1
        }
        if (count > 0) {
            if (currentIndex < 0 || currentIndex >= count) {
                currentIndex = 0
            }
        } else {
            currentIndex = -1
        }
        updateSelectionPill(true)
    }

    onCurrentIndexChanged: {
        hoveredIndex = -1
        selectionPill.animateMovement = true
        updateSelectionPill(false)
    }

    Rectangle {
        id: selectionPill
        parent: listViewRoot.contentItem
        z: 0
        x: listViewRoot.pillMargin
        width: Math.max(0, listViewRoot.width - (listViewRoot.pillMargin * 2))
        radius: listViewRoot.pillRadius
        color: listViewRoot.pillColor

        property real targetY: 0
        property real targetHeight: defaultItemHeight
        property bool animateMovement: true

        y: targetY
        height: targetHeight
        opacity: listViewRoot.showPillOnlyOnHover ? (listViewRoot.hoveredIndex >= 0 ? 1.0 : 0.0) : ((listViewRoot.hoveredIndex >= 0 || (listViewRoot.currentIndex >= 0 && listViewRoot.count > 0)) ? 1.0 : 0.0)

        Behavior on y {
            enabled: selectionPill.animateMovement
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.emphasized
            }
        }
        Behavior on height {
            enabled: selectionPill.animateMovement
            NumberAnimation {
                duration: Tokens.motion.fast
                easing.type: Tokens.motion.emphasized
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.fast
                easing.type: Tokens.motion.standard
            }
        }
    }

    Behavior on Layout.preferredHeight {
        NumberAnimation {
            duration: Tokens.motion.normal
            easing.type: Tokens.motion.enter
        }
    }

    add: Transition {
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: Tokens.motion.slow
                easing.type: Tokens.motion.standard
            }
            NumberAnimation {
                property: "scale"
                from: 0.96
                to: 1.0
                duration: Tokens.motion.slow
                easing.type: Tokens.motion.enter
            }
        }
    }

    remove: Transition {
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                to: 0.0
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.standard
            }
            NumberAnimation {
                property: "scale"
                to: 0.96
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.enter
            }
        }
    }

    move: Transition {
        NumberAnimation {
            properties: "x,y"
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.enter
        }
    }
    moveDisplaced: Transition {
        NumberAnimation {
            properties: "x,y"
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.enter
        }
    }
    displaced: Transition {
        NumberAnimation {
            properties: "x,y"
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.enter
        }
    }
    removeDisplaced: Transition {
        NumberAnimation {
            properties: "x,y"
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.enter
        }
    }
    addDisplaced: Transition {
        NumberAnimation {
            properties: "x,y"
            duration: Tokens.motion.slow
            easing.type: Tokens.motion.enter
        }
    }

    WheelHandler {
        id: wheelHandler
        target: listViewRoot
        orientation: Qt.Vertical
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            var step = (event.angleDelta.y / 120) * 80
            var maxScroll = Math.max(0, listViewRoot.contentHeight - listViewRoot.height)
            var newContentY = Math.max(0, Math.min(maxScroll, listViewRoot.contentY - step))
            smoothScrollAnim.to = newContentY
            smoothScrollAnim.restart()
        }
    }

    NumberAnimation {
        id: smoothScrollAnim
        target: listViewRoot
        property: "contentY"
        duration: Tokens.motion.normal
        easing.type: Tokens.motion.enter
    }

    Rectangle {
        id: bottomScrollFadeRect
        anchors.left: listViewRoot.left
        anchors.right: listViewRoot.right
        anchors.bottom: listViewRoot.bottom
        height: Tokens.list.largePlaceholder
        z: 10
        enabled: false
        visible: listViewRoot.showBottomFade && listViewRoot.count > 3 && (listViewRoot.contentHeight > listViewRoot.height + 8)

        readonly property color surfaceColor: listViewRoot.theme.getColor("surface")

        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: Qt.rgba(bottomScrollFadeRect.surfaceColor.r, bottomScrollFadeRect.surfaceColor.g, bottomScrollFadeRect.surfaceColor.b, 0.0)
            }
            GradientStop {
                position: 1.0
                color: bottomScrollFadeRect.surfaceColor
            }
        }
    }
}
