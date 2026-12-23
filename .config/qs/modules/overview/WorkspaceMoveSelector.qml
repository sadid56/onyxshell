import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../components/ui" as UI
import "../../design"

Item {
    id: selectorRoot

    property string accessibleName: "Move window to workspace"
    required property var theme
    required property int currentWorkspace
    required property bool expanded
    required property real maxExpandedWidth
    signal expandRequested
    signal collapseRequested
    signal workspaceSelected(int workspaceId)

    readonly property bool narrow: maxExpandedWidth < Tokens.overview.narrowAt
    readonly property int btnSize: Tokens.control.button
    readonly property int collapsedSize: Tokens.targetSize
    readonly property real overlayWidth: narrow ? Math.min(maxExpandedWidth, Tokens.overview.narrowWidth) : Math.min(maxExpandedWidth, Tokens.overview.selectorWidth)
    readonly property real overlayHeight: narrow ? Tokens.overview.narrowHeight : (btnSize + Tokens.space.sm)

    implicitWidth: collapsedSize
    implicitHeight: collapsedSize

    Timer {
        id: collapseDelay
        interval: 180
        repeat: false
        onTriggered: {
            if (!triggerMouse.containsMouse && !pillHover.hovered) {
                selectorRoot.collapseRequested()
            }
        }
    }

    onExpandedChanged: {
        if (expanded)
            collapseDelay.stop()
    }

    Rectangle {
        id: triggerButton
        anchors.fill: parent
        radius: height / 2
        color: {
            if (triggerMouse.pressed)
                return selectorRoot.theme.getColor("primaryContainer")
            if (triggerMouse.containsMouse || selectorRoot.expanded)
                return selectorRoot.theme.getColor("surfaceVariant")
            return "transparent"
        }
        border.width: triggerMouse.activeFocus ? Tokens.focusWidth : 0
        border.color: selectorRoot.theme.getColor("primary")

        UI.Icon {
            anchors.centerIn: parent
            size: Tokens.icon.sm
            icon: "system/layout.svg"
            color: (triggerMouse.containsMouse || selectorRoot.expanded) ? selectorRoot.theme.getColor("primary") : selectorRoot.theme.getColor("onSurfaceVariant")
        }

        MouseArea {
            id: triggerMouse
            anchors.fill: parent
            hoverEnabled: true
            activeFocusOnTab: true
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: selectorRoot.accessibleName
            Accessible.onPressAction: selectorRoot.expanded ? selectorRoot.collapseRequested() : selectorRoot.expandRequested()

            onEntered: {
                collapseDelay.stop()
                selectorRoot.expandRequested()
            }
            onExited: {
                if (selectorRoot.expanded)
                    collapseDelay.restart()
            }
            onClicked: mouse => {
                mouse.accepted = true
                if (selectorRoot.expanded)
                    selectorRoot.collapseRequested()
                else
                    selectorRoot.expandRequested()
            }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                    event.accepted = true
                    if (selectorRoot.expanded)
                        selectorRoot.collapseRequested()
                    else
                        selectorRoot.expandRequested()
                } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9 && selectorRoot.expanded) {
                    const ws = event.key - Qt.Key_0
                    if (ws !== selectorRoot.currentWorkspace) {
                        event.accepted = true
                        selectorRoot.workspaceSelected(ws)
                    }
                }
            }
        }
    }

    // Solid Material 3 floating pill overlay (zero low opacity)
    Rectangle {
        id: expandedPill
        z: 20
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: selectorRoot.expanded ? selectorRoot.overlayWidth : selectorRoot.collapsedSize
        height: selectorRoot.expanded ? selectorRoot.overlayHeight : selectorRoot.collapsedSize
        radius: selectorRoot.narrow ? Tokens.radius.card : height / 2
        color: selectorRoot.theme.getColor("surface")
        border.width: Tokens.space.hairline
        border.color: selectorRoot.theme.getColor("outlineVariant")
        visible: selectorRoot.expanded
        clip: true

        layer.enabled: Tokens.shadowsEnabled && expandedPill.visible
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.alpha(selectorRoot.theme.getColor("shadow"), 0.45)
            shadowBlur: 0.75
            shadowVerticalOffset: Tokens.space.xs
        }

        Behavior on width {
            NumberAnimation {
                duration: Tokens.motion.fast
                easing.type: Tokens.motion.enter
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: Tokens.motion.fast
                easing.type: Tokens.motion.enter
            }
        }

        HoverHandler {
            id: pillHover
            onHoveredChanged: {
                if (hovered)
                    collapseDelay.stop()
                else if (selectorRoot.expanded)
                    collapseDelay.restart()
            }
        }

        // Prevent clicks inside the floating selector from activating the underlying card.
        MouseArea {
            anchors.fill: parent
            onClicked: mouse => mouse.accepted = true
        }

        Grid {
            anchors.centerIn: parent
            columns: selectorRoot.narrow ? 5 : 9
            spacing: Tokens.space.xs

            Repeater {
                model: 9

                delegate: Rectangle {
                    id: wsChip
                    readonly property int wsNum: index + 1
                    readonly property bool isCurrent: wsNum === selectorRoot.currentWorkspace
                    width: selectorRoot.btnSize
                    height: selectorRoot.btnSize
                    radius: width / 2
                    color: {
                        if (isCurrent || wsMouse.pressed)
                            return selectorRoot.theme.getColor("primary")
                        if (wsMouse.containsMouse)
                            return selectorRoot.theme.getColor("primaryContainer")
                        return selectorRoot.theme.getColor("surfaceVariant")
                    }
                    border.width: wsMouse.activeFocus ? Tokens.focusWidth : 0
                    border.color: selectorRoot.theme.getColor("primary")

                    UI.Typography {
                        anchors.centerIn: parent
                        theme: selectorRoot.theme
                        variant: "labelSmall"
                        font.bold: true
                        text: String(wsChip.wsNum)
                        color: {
                            if (wsChip.isCurrent || wsMouse.pressed)
                                return selectorRoot.theme.getColor("onPrimary")
                            if (wsMouse.containsMouse)
                                return selectorRoot.theme.getColor("onPrimaryContainer")
                            return selectorRoot.theme.getColor("onSurface")
                        }
                    }

                    MouseArea {
                        id: wsMouse
                        anchors.fill: parent
                        enabled: !wsChip.isCurrent
                        hoverEnabled: true
                        activeFocusOnTab: selectorRoot.expanded && !wsChip.isCurrent
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        Accessible.role: Accessible.Button
                        Accessible.name: "Move to workspace " + wsChip.wsNum
                        Accessible.onPressAction: if (enabled)
                            selectorRoot.workspaceSelected(wsChip.wsNum)

                        onClicked: mouse => {
                            mouse.accepted = true
                            selectorRoot.workspaceSelected(wsChip.wsNum)
                        }
                        Keys.onPressed: event => {
                            if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) && enabled) {
                                event.accepted = true
                                selectorRoot.workspaceSelected(wsChip.wsNum)
                            }
                        }
                    }
                }
            }
        }
    }
}
