import QtQuick
import QtQuick.Layouts
import "../../../utils"
import "../../../design"

Row {
    id: workspacesRoot
    spacing: Tokens.space.tight

    property var theme: UiDefaults.theme
    property var workspaces: []
    property int focusedId: 1
    signal workspaceRequested(int workspaceId, var workspace)

    AppIconUtils {
        id: iconUtils
    }

    readonly property int highestUsedWs: {
        let highest = Math.max(3, focusedId);
        for (const ws of workspaces) {
            if (ws?.toplevels?.values?.length) highest = Math.max(highest, ws.id);
        }
        return highest;
    }

    Repeater {
        model: 10

        Rectangle {
            id: dot
            property int wsId: index + 1
            visible: wsId <= workspacesRoot.highestUsedWs

            readonly property var wsData: workspacesRoot.workspaces.find(ws => ws?.id === wsId) ?? null
            readonly property bool isActive: workspacesRoot.focusedId === wsId

            property var windowIcons: {
                if (!wsData || !wsData.toplevels || !wsData.toplevels.values) return [];
                var list = wsData.toplevels.values;
                var icons = [];
                for (var j = 0; j < list.length; j++) {
                    var top = list[j];
                    if (!top) continue;

                    var cls = "";
                    if (top.lastIpcObject && top.lastIpcObject.class) {
                        cls = top.lastIpcObject.class;
                    } else if (top.wayland && top.wayland.appId) {
                        cls = top.wayland.appId;
                    } else if (top.appId) {
                        cls = top.appId;
                    }

                    var title = top.title || (top.wayland ? top.wayland.title : "") || (top.lastIpcObject ? top.lastIpcObject.title : "") || "";
                    var icon = iconUtils.mapClassToIcon(cls, title);

                    if (icon) {
                        icons.push(icon);
                        if (icons.length >= 4) break;
                    }
                }
                return icons.slice(0, 4);
            }

            height: Tokens.control.small

            width: isActive
                   ? Math.max(Tokens.bar.workspaceActive, iconsRow.implicitWidth + Tokens.space.xxl)
                   : (windowIcons.length > 0 ? Math.max(Tokens.bar.compactChip, iconsRow.implicitWidth + Tokens.bar.workspaceInset) : Tokens.control.small)

            radius: height / 2

            color: isActive
                   ? workspacesRoot.theme.getColor("primary")
                   : workspacesRoot.theme.getColor("surfaceVariant")

            Behavior on width {
                NumberAnimation {
                    duration: Tokens.motion.slow
                    easing.type: Tokens.motion.spring
                    easing.overshoot: 1.5
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.slow
                    easing.type: Tokens.motion.standard
                }
            }

            Rectangle {
                anchors.centerIn: parent
                visible: dot.windowIcons.length === 0
                width: dot.isActive ? Tokens.bar.indicator : Tokens.space.tight
                height: dot.isActive ? Tokens.bar.indicator : Tokens.space.tight
                radius: width / 2
                color: dot.isActive
                    ? workspacesRoot.theme.getColor("onPrimary")
                    : workspacesRoot.theme.getColor("onSurface")
                opacity: dot.isActive ? 1.0 : 0.4
            }

            RowLayout {
                id: iconsRow
                anchors.centerIn: parent
                spacing: Tokens.space.tight
                visible: dot.windowIcons.length > 0

                Repeater {
                    model: dot.windowIcons
                    Text {
                        text: modelData
                        font.family: workspacesRoot.theme.fontMono
                        font.pixelSize: Tokens.typeScale.bodyMedium
                        Layout.alignment: Qt.AlignVCenter
                        color: dot.isActive
                            ? workspacesRoot.theme.getColor("onPrimary")
                            : workspacesRoot.theme.getColor("onSurface")

                        Behavior on color {
                            ColorAnimation { duration: Tokens.motion.slow }
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: workspacesRoot.workspaceRequested(dot.wsId, dot.wsData)
            }
        }
    }
}
