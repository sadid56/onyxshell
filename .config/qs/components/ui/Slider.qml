import QtQuick
import QtQuick.Layouts
import "../../design"

Item {
    id: sliderRoot
    Layout.fillWidth: true
    implicitHeight: sliderRoot.title !== "" ? Tokens.control.sliderWithTitle : Tokens.control.sliderHeight
    height: implicitHeight

    property var theme: UiDefaults.theme
    property string title: ""
    property string accessibleName: title
    activeFocusOnTab: enabled && visible
    opacity: enabled ? 1 : Tokens.disabledOpacity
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
        
        if (event.key !== Qt.Key_Home && event.key !== Qt.Key_End)
            return
        adjust(event.key === Qt.Key_Home ? min : max)
        event.accepted = true
    }

    function adjust(target) {
        const next = Math.max(min, Math.min(max, target))
        if (!enabled || next === value)
            return
        moved(next)
        released(next)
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

    readonly property real ratio: max > min ? Math.max(0.0, Math.min(1.0, (value - min) / (max - min))) : 0.0
    readonly property int handleWidth: sliderMouse.pressed ? Tokens.control.sliderGap : Tokens.space.xs
    readonly property int handleGap: Tokens.control.sliderGap
    readonly property real trackHeight: Tokens.control.standard
    readonly property real outerRadius: Math.min(trackHeight / 2, Tokens.radius.base)
    readonly property real innerRadius: Tokens.radius.xs
    readonly property real handleCenterX: Math.max(handleWidth / 2, Math.min(trackArea.width - handleWidth / 2, ratio * trackArea.width))
    readonly property color activeColor: theme.getColor("primary")
    readonly property color onActiveColor: theme.getColor("onPrimary")
    readonly property color inactiveColor: Qt.alpha(theme.getColor("surfaceVariant"), 0.85)
    readonly property color onInactiveColor: theme.getColor("onSurfaceVariant")

    RowLayout {
        id: titleRow
        visible: sliderRoot.title !== ""
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Tokens.space.sm

        Icon {
            size: Tokens.icon.compact
            source: sliderRoot.icon.length > 2 ? sliderRoot.icon : ""
            visible: sliderRoot.icon !== "" && sliderRoot.icon.length > 2
            Layout.alignment: Qt.AlignVCenter
            color: sliderRoot.value > sliderRoot.min ? sliderRoot.theme.getColor("primary") : sliderRoot.theme.getColor("onSurfaceVariant")
        }

        Typography {
            Layout.fillWidth: true
            theme: sliderRoot.theme
            text: sliderRoot.title
            variant: "labelMedium"
            font.bold: true
            color: sliderRoot.value > sliderRoot.min ? sliderRoot.theme.getColor("primary") : sliderRoot.theme.getColor("onSurfaceVariant")
            elide: Text.ElideRight
        }
    }

    Item {
        id: trackArea
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.verticalCenter: sliderRoot.title !== "" ? undefined : parent.verticalCenter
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
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.enter
                }
            }

            Rectangle {
                anchors.fill: parent
                topLeftRadius: sliderRoot.outerRadius
                bottomLeftRadius: sliderRoot.outerRadius
                topRightRadius: sliderRoot.innerRadius
                bottomRightRadius: sliderRoot.innerRadius
                gradient: sliderRoot.value > 100 && sliderRoot.max > 100 ? alertGradient : null
                color: (sliderRoot.value > 100 && sliderRoot.max > 100) ? "transparent" : sliderRoot.activeColor
                opacity: sliderMouse.containsMouse ? 1.0 : 0.92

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
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.enter
                }
            }

            Rectangle {
                anchors.fill: parent
                topLeftRadius: sliderRoot.innerRadius
                bottomLeftRadius: sliderRoot.innerRadius
                topRightRadius: sliderRoot.outerRadius
                bottomRightRadius: sliderRoot.outerRadius
                color: sliderRoot.inactiveColor
            }
        }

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
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.enter
                }
            }
            Behavior on width {
                NumberAnimation {
                    duration: Tokens.motion.instant
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.space.md
            anchors.rightMargin: Tokens.space.md
            spacing: Tokens.space.sm
            z: 1

            Icon {
                size: Tokens.icon.mediumPlus
                source: sliderRoot.icon.length > 2 ? sliderRoot.icon : ""
                visible: sliderRoot.title === "" && sliderRoot.icon !== "" && sliderRoot.icon.length > 2
                Layout.alignment: Qt.AlignVCenter
                color: activeSegment.width > 30 ? sliderRoot.onActiveColor : sliderRoot.theme.getColor("primary")
            }

            Typography {
                theme: sliderRoot.theme
                text: sliderRoot.icon
                mono: true
                font.pixelSize: Tokens.typeScale.titleMedium
                color: activeSegment.width > 30 ? sliderRoot.onActiveColor : sliderRoot.onInactiveColor
                visible: sliderRoot.title === "" && sliderRoot.icon !== "" && sliderRoot.icon.length <= 2
                Layout.alignment: Qt.AlignVCenter
            }

            Item {
                Layout.fillWidth: true
            }

            Icon {
                size: Tokens.icon.mediumPlus
                source: sliderRoot.trailingIcon.length > 2 ? sliderRoot.trailingIcon : ""
                visible: sliderRoot.trailingIcon !== "" && sliderRoot.trailingIcon.length > 2
                Layout.alignment: Qt.AlignVCenter
                color: inactiveSegment.width > 30 ? sliderRoot.theme.getColor("primary") : sliderRoot.onActiveColor
            }

            Typography {
                theme: sliderRoot.theme
                text: sliderRoot.value + sliderRoot.suffix
                variant: "labelSmall"
                font.bold: true
                visible: sliderRoot.trailingIcon === ""
                color: inactiveSegment.width > 42 ? (sliderRoot.value > 100 && sliderRoot.max > 100 ? sliderRoot.theme.getColor("error") : sliderRoot.theme.getColor("primary")) : sliderRoot.theme.getColor("onPrimary")
                Layout.alignment: Qt.AlignVCenter
            }
        }

        // Floating Material 3 value pill above the handle while dragging / hovering
        Rectangle {
            id: valuePill
            visible: sliderRoot.showValueTooltip && (opacity > 0.01)
            opacity: (sliderMouse.pressed || sliderMouse.containsMouse) ? 1.0 : 0.0
            scale: (sliderMouse.pressed || sliderMouse.containsMouse) ? 1.0 : 0.85
            height: Tokens.control.small
            width: Math.max(Tokens.control.sliderLabel, pillText.implicitWidth + Tokens.space.lg)
            radius: height / 2
            color: sliderRoot.theme.getColor("onSurface")
            x: Math.max(0, Math.min(trackArea.width - width, sliderRoot.handleCenterX - width / 2))
            y: -height - 6
            z: 10

            Behavior on opacity {
                NumberAnimation {
                    duration: Tokens.motion.instant
                    easing.type: Tokens.motion.standard
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: Tokens.motion.fast
                    easing.type: Tokens.motion.spring
                }
            }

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
            radius: sliderRoot.outerRadius
            border.width: Tokens.focusWidth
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
                var r = Math.max(0.0, Math.min(1.0, mouseX / Math.max(1, trackArea.width)))
                var newVal = Math.round(sliderRoot.min + r * (sliderRoot.max - sliderRoot.min))
                if (newVal !== sliderRoot.value) {
                    sliderRoot.moved(newVal)
                }
            }

            onPressed: mouse => updateValue(mouse.x)
            onPositionChanged: mouse => {
                if (pressed)
                    updateValue(mouse.x)
            }
            onReleased: mouse => {
                var r = Math.max(0.0, Math.min(1.0, mouse.x / Math.max(1, trackArea.width)))
                var newVal = Math.round(sliderRoot.min + r * (sliderRoot.max - sliderRoot.min))
                if (newVal !== sliderRoot.value)
                    sliderRoot.moved(newVal)
                sliderRoot.released(newVal)
            }
        }
    }
}
