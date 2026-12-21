import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../design"

Item {
    id: sliderRoot
    Layout.fillWidth: true
    implicitHeight: 38
    height: 38

    property var theme: rootTheme
    property string title: ""
    property string accessibleName: title
    activeFocusOnTab: enabled && visible
    opacity: enabled ? 1 : Design.disabledOpacity
    Accessible.role: Accessible.Slider
    Accessible.name: accessibleName
    Accessible.description: value + suffix
    Accessible.onIncreaseAction: adjust(value + 1)
    Accessible.onDecreaseAction: adjust(value - 1)
    Keys.onRightPressed: adjust(value + 1)
    Keys.onUpPressed: adjust(value + 1)
    Keys.onLeftPressed: adjust(value - 1)
    Keys.onDownPressed: adjust(value - 1)
    Keys.onPressed: event => {
        if (event.key !== Qt.Key_Home && event.key !== Qt.Key_End) return;
        adjust(event.key === Qt.Key_Home ? min : max);
        event.accepted = true;
    }

    function adjust(target) {
        const next = Math.max(min, Math.min(max, target));
        if (!enabled || next === value) return;
        moved(next);
        released(next);
    }
    property string icon: ""
    property string trailingIcon: ""
    property string suffix: "%"
    property int value: 50
    property int min: 0
    property int max: 100
    property bool showValueTooltip: true

    signal moved(int val)
    signal released(int val)

    readonly property real ratio: max > min
        ? Math.max(0.0, Math.min(1.0, (value - min) / (max - min)))
        : 0.0
    readonly property int handleWidth: sliderMouse.pressed ? 5 : 4
    readonly property int handleGap: 5
    readonly property real trackHeight: 34
    readonly property real handleCenterX: Math.max(handleWidth / 2, Math.min(trackArea.width - handleWidth / 2, ratio * trackArea.width))
    readonly property color activeColor: theme.getColor("primary")
    readonly property color onActiveColor: theme.getColor("onPrimary")
    readonly property color inactiveColor: Qt.alpha(theme.getColor("surfaceVariant"), 0.85)
    readonly property color onInactiveColor: theme.getColor("onSurfaceVariant")

    Item {
        id: trackArea
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: sliderRoot.trackHeight

        // Left active segment (outer-left pill 12px, inner-right tight 4px)
        Item {
            id: activeSegment
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Math.max(0, sliderRoot.handleCenterX - sliderRoot.handleWidth / 2 - sliderRoot.handleGap)
            clip: true

            Behavior on width {
                enabled: !sliderMouse.pressed
                NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter }
            }

            Rectangle {
                anchors.fill: parent
                radius: Design.radius.xs
                gradient: sliderRoot.value > 100 && sliderRoot.max > 100 ? alertGradient : null
                color: (sliderRoot.value > 100 && sliderRoot.max > 100) ? "transparent" : sliderRoot.activeColor
                opacity: sliderMouse.containsMouse ? 1.0 : 0.92

                // Round outer-left corners more prominently (12px)
                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: Math.min(parent.width, 24)
                    radius: Design.radius.md
                    color: parent.color
                    visible: !(sliderRoot.value > 100 && sliderRoot.max > 100)
                }

                Gradient {
                    id: alertGradient
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0.0
                        color: sliderRoot.activeColor
                    }
                    GradientStop {
                        position: Math.max(0.2, Math.min(0.75, (100.0 - sliderRoot.min) / Math.max(1, sliderRoot.value - sliderRoot.min)))
                        color: sliderRoot.theme.getColor("tertiary")
                    }
                    GradientStop {
                        position: 1.0
                        color: sliderRoot.theme.getColor("error")
                    }
                }
            }
        }

        // Right inactive segment (inner-left tight 4px, outer-right pill 12px)
        Item {
            id: inactiveSegment
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Math.max(0, parent.width - (sliderRoot.handleCenterX + sliderRoot.handleWidth / 2 + sliderRoot.handleGap))
            clip: true

            Behavior on width {
                enabled: !sliderMouse.pressed
                NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter }
            }

            Rectangle {
                anchors.fill: parent
                radius: Design.radius.xs
                color: sliderRoot.inactiveColor

                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: Math.min(parent.width, 24)
                    radius: Design.radius.md
                    color: parent.color
                }
            }
        }

        // Vertical Material 3 Expressive handle bar
        Rectangle {
            id: handleBar
            width: sliderRoot.handleWidth
            height: trackArea.height + 6
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            x: sliderRoot.handleCenterX - width / 2
            color: (sliderRoot.value > 100 && sliderRoot.max > 100) ? sliderRoot.theme.getColor("error") : sliderRoot.activeColor
            z: 2

            Behavior on x {
                enabled: !sliderMouse.pressed
                NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter }
            }
            Behavior on width { NumberAnimation { duration: Design.motion.instant } }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Design.space.md
            anchors.rightMargin: Design.space.md
            spacing: Design.space.sm
            z: 1

            IconImage {
                width: 17
                height: 17
                source: sliderRoot.icon.length > 2 ? sliderRoot.icon : ""
                visible: sliderRoot.icon !== "" && sliderRoot.icon.length > 2
                Layout.alignment: Qt.AlignVCenter
                layer.enabled: visible
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: activeSegment.width > 30 ? sliderRoot.onActiveColor : sliderRoot.onInactiveColor
                }
            }

            Typography {
                theme: sliderRoot.theme
                text: sliderRoot.icon
                mono: true
                font.pixelSize: Design.typeScale.titleMedium
                color: activeSegment.width > 30 ? sliderRoot.onActiveColor : sliderRoot.onInactiveColor
                visible: sliderRoot.icon !== "" && sliderRoot.icon.length <= 2
                Layout.alignment: Qt.AlignVCenter
            }

            Typography {
                theme: sliderRoot.theme
                text: sliderRoot.title
                variant: "labelMedium"
                font.bold: true
                color: activeSegment.width > 95 ? sliderRoot.onActiveColor : sliderRoot.theme.getColor("onSurface")
                visible: sliderRoot.title !== ""
                Layout.alignment: Qt.AlignVCenter
            }

            Item { Layout.fillWidth: true }

            IconImage {
                width: 17
                height: 17
                source: sliderRoot.trailingIcon.length > 2 ? sliderRoot.trailingIcon : ""
                visible: sliderRoot.trailingIcon !== "" && sliderRoot.trailingIcon.length > 2
                Layout.alignment: Qt.AlignVCenter
                layer.enabled: visible
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: inactiveSegment.width > 30 ? sliderRoot.onInactiveColor : sliderRoot.onActiveColor
                }
            }

            Typography {
                theme: sliderRoot.theme
                text: sliderRoot.value + sliderRoot.suffix
                variant: "labelSmall"
                font.bold: true
                visible: sliderRoot.trailingIcon === "" && !(sliderRoot.showValueTooltip && (sliderMouse.pressed || sliderMouse.containsMouse))
                color: inactiveSegment.width > 42
                    ? (sliderRoot.value > 100 && sliderRoot.max > 100 ? sliderRoot.theme.getColor("error") : sliderRoot.onInactiveColor)
                    : sliderRoot.onActiveColor
                Layout.alignment: Qt.AlignVCenter
            }
        }

        // Floating Material 3 value pill above the handle while dragging / hovering
        Rectangle {
            id: valuePill
            visible: sliderRoot.showValueTooltip && (opacity > 0.01)
            opacity: (sliderMouse.pressed || sliderMouse.containsMouse) ? 1.0 : 0.0
            scale: (sliderMouse.pressed || sliderMouse.containsMouse) ? 1.0 : 0.85
            height: 24
            width: Math.max(40, pillText.implicitWidth + 16)
            radius: height / 2
            color: sliderRoot.theme.getColor("onSurface")
            x: Math.max(0, Math.min(trackArea.width - width, sliderRoot.handleCenterX - width / 2))
            y: -height - 6
            z: 10

            Behavior on opacity { NumberAnimation { duration: Design.motion.instant; easing.type: Design.motion.standard } }
            Behavior on scale { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.spring } }

            Typography {
                id: pillText
                anchors.centerIn: parent
                theme: sliderRoot.theme
                text: sliderRoot.value + sliderRoot.suffix
                variant: "labelSmall"
                font.bold: true
                color: sliderRoot.theme.getColor("surface")
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            radius: Design.radius.md
            border.width: Design.focusWidth
            border.color: sliderRoot.activeColor
            visible: sliderRoot.activeFocus
            z: 4
        }

        MouseArea {
            id: sliderMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            z: 5

            function updateValue(mouseX) {
                var r = Math.max(0.0, Math.min(1.0, mouseX / Math.max(1, trackArea.width)));
                var newVal = Math.round(sliderRoot.min + r * (sliderRoot.max - sliderRoot.min));
                if (newVal !== sliderRoot.value) {
                    sliderRoot.moved(newVal);
                }
            }

            onPressed: mouse => updateValue(mouse.x)
            onPositionChanged: mouse => { if (pressed) updateValue(mouse.x); }
            onReleased: mouse => {
                var r = Math.max(0.0, Math.min(1.0, mouse.x / Math.max(1, trackArea.width)));
                var newVal = Math.round(sliderRoot.min + r * (sliderRoot.max - sliderRoot.min));
                if (newVal !== sliderRoot.value) sliderRoot.moved(newVal);
                sliderRoot.released(newVal);
            }
        }
    }
}
