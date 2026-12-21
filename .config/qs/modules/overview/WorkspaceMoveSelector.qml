import QtQuick
import QtQuick.Layouts
import "../../components/ui" as UI
import "../../design"

Item {
    id: selectorRoot

    required property var theme
    required property int currentWorkspace
    required property bool expanded
    required property real maxExpandedWidth
    signal expandRequested()
    signal collapseRequested()
    signal workspaceSelected(int workspaceId)

    readonly property bool narrow: maxExpandedWidth < 290
    readonly property int btnSize: 26
    readonly property int collapsedSize: Design.targetSize
    readonly property real overlayWidth: narrow ? Math.min(maxExpandedWidth, 168) : Math.min(maxExpandedWidth, 266)
    readonly property real overlayHeight: narrow ? 72 : Design.targetSize + Design.space.xs

    implicitWidth: collapsedSize
    implicitHeight: collapsedSize

    Timer {
        id: collapseDelay
        interval: 180
        repeat: false
        onTriggered: {
            if (!triggerMouse.containsMouse && !pillHover.hovered) {
                selectorRoot.collapseRequested();
            }
        }
    }

    onExpandedChanged: {
        if (expanded) collapseDelay.stop();
    }

    Rectangle {
        id: triggerButton
        anchors.fill: parent
        radius: Design.radius.control
        color: triggerMouse.pressed
            ? Qt.alpha(selectorRoot.theme.getColor("primary"), 0.22)
            : (triggerMouse.containsMouse || selectorRoot.expanded
                ? Qt.alpha(selectorRoot.theme.getColor("primary"), 0.14)
                : "transparent")
        border.width: triggerMouse.activeFocus ? Design.focusWidth : 0
        border.color: selectorRoot.theme.getColor("primary")

        Behavior on color { ColorAnimation { duration: Design.motion.instant } }

        UI.Icon {
            anchors.centerIn: parent
            size: Design.icon.sm
            icon: "system/layout.svg"
            color: (triggerMouse.containsMouse || selectorRoot.expanded)
                ? selectorRoot.theme.getColor("primary")
                : selectorRoot.theme.getColor("onSurfaceVariant")
        }

        MouseArea {
            id: triggerMouse
            anchors.fill: parent
            hoverEnabled: true
            activeFocusOnTab: true
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: "Move window to workspace"
            Accessible.onPressAction: selectorRoot.expanded ? selectorRoot.collapseRequested() : selectorRoot.expandRequested()

            onEntered: {
                collapseDelay.stop();
                selectorRoot.expandRequested();
            }
            onExited: {
                if (selectorRoot.expanded) collapseDelay.restart();
            }
            onClicked: mouse => {
                mouse.accepted = true;
                if (selectorRoot.expanded) selectorRoot.collapseRequested();
                else selectorRoot.expandRequested();
            }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                    event.accepted = true;
                    if (selectorRoot.expanded) selectorRoot.collapseRequested();
                    else selectorRoot.expandRequested();
                } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9 && selectorRoot.expanded) {
                    const ws = event.key - Qt.Key_0;
                    if (ws !== selectorRoot.currentWorkspace) {
                        event.accepted = true;
                        selectorRoot.workspaceSelected(ws);
                    }
                }
            }
        }
    }

    // Floating overlay expands leftward without resizing the parent card or reflowing the grid.
    Rectangle {
        id: expandedPill
        z: 20
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: -Design.space.micro
        width: selectorRoot.expanded ? selectorRoot.overlayWidth : selectorRoot.collapsedSize
        height: selectorRoot.expanded ? selectorRoot.overlayHeight : selectorRoot.collapsedSize
        radius: selectorRoot.narrow ? Design.radius.card : height / 2
        color: selectorRoot.theme.getColor("surfaceVariant")
        border.width: 1
        border.color: Qt.alpha(selectorRoot.theme.getColor("primary"), 0.45)
        opacity: selectorRoot.expanded ? 1 : 0
        visible: selectorRoot.expanded || opacity > 0.01
        clip: true

        Behavior on width { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
        Behavior on height { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
        Behavior on opacity { NumberAnimation { duration: Design.motion.instant; easing.type: Design.motion.standard } }

        HoverHandler {
            id: pillHover
            onHoveredChanged: {
                if (hovered) collapseDelay.stop();
                else if (selectorRoot.expanded) collapseDelay.restart();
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
            spacing: Design.space.xs

            Repeater {
                model: 9

                delegate: Rectangle {
                    id: wsChip
                    readonly property int wsNum: index + 1
                    readonly property bool isCurrent: wsNum === selectorRoot.currentWorkspace
                    width: selectorRoot.btnSize
                    height: selectorRoot.btnSize
                    radius: width / 2
                    opacity: isCurrent ? Design.disabledOpacity : 1.0
                    color: isCurrent
                        ? selectorRoot.theme.getColor("primaryContainer")
                        : (wsMouse.pressed
                            ? selectorRoot.theme.getColor("primary")
                            : (wsMouse.containsMouse
                                ? Qt.alpha(selectorRoot.theme.getColor("primary"), 0.24)
                                : Qt.alpha(selectorRoot.theme.getColor("surface"), 0.72)))
                    border.width: isCurrent || wsMouse.activeFocus ? Design.focusWidth : 0
                    border.color: selectorRoot.theme.getColor("primary")

                    Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                    UI.Typography {
                        anchors.centerIn: parent
                        theme: selectorRoot.theme
                        variant: "labelSmall"
                        font.bold: true
                        text: String(wsChip.wsNum)
                        color: wsChip.isCurrent
                            ? selectorRoot.theme.getColor("onPrimaryContainer")
                            : (wsMouse.pressed
                                ? selectorRoot.theme.getColor("onPrimary")
                                : selectorRoot.theme.getColor("onSurface"))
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
                        Accessible.onPressAction: if (enabled) selectorRoot.workspaceSelected(wsChip.wsNum)

                        onClicked: mouse => {
                            mouse.accepted = true;
                            selectorRoot.workspaceSelected(wsChip.wsNum);
                        }
                        Keys.onPressed: event => {
                            if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) && enabled) {
                                event.accepted = true;
                                selectorRoot.workspaceSelected(wsChip.wsNum);
                            }
                        }
                    }
                }
            }
        }
    }
}
