import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "./components"

PanelWindow {
    id: altTabWindow

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: 0

    property bool active: false
    visible: active

    property var theme
    property int selectedIndex: 0
    property var clientsList: []

    property var recent: []

    Connections {
        target: ToplevelManager

        function onActiveToplevelChanged() {
            const top = ToplevelManager.activeToplevel;
            if (!top) return;
            altTabWindow.recent = [top, ...altTabWindow.recent.filter(item => item && item !== top)];
        }
    }

    function refreshClients() {
        const workspace = Hyprland.focusedWorkspace;
        const active = ToplevelManager.activeToplevel;
        const windows = [];
        for (const top of ToplevelManager.toplevels.values) {
            const client = top.HyprlandToplevel;
            if (!workspace || !client || client.workspace?.id !== workspace.id) continue;
            const info = client.lastIpcObject;
            if (info?.hidden || top.minimized) continue;

            const rank = recent.indexOf(top);
            windows.push({
                top: top,
                address: client.address,
                rank: top === active ? -1 : rank >= 0 ? rank : recent.length + (info?.focusHistoryID ?? 999)
            });
        }
        clientsList = windows.sort((a, b) => a.rank - b.rank);
    }

    function nextWindow() {
        if (clientsList.length === 0) return;
        selectedIndex = (selectedIndex + 1) % clientsList.length;
    }

    function previousWindow() {
        if (clientsList.length === 0) return;
        selectedIndex = (selectedIndex - 1 + clientsList.length) % clientsList.length;
    }

    function quickSwitch() {
        altTabWindow.active = false;
        refreshClients();
        if (clientsList.length > 1) clientsList[1].top?.activate();
    }

    function selectAndClose() {
        if (!active) return;
        const target = clientsList[selectedIndex]?.top;
        active = false;
        target?.activate();
    }

    function cancelAndClose() {
        altTabWindow.active = false;
    }

    onSelectedIndexChanged: {
        if (cardsRepeater.count > 0 && selectedIndex >= 0 && selectedIndex < cardsRepeater.count) {
            var cardItem = cardsRepeater.itemAt(selectedIndex);
            if (cardItem && flickableArea.contentWidth > flickableArea.width) {
                var targetX = cardItem.x - (flickableArea.width - cardItem.width) / 2;
                flickableArea.contentX = Math.max(0, Math.min(targetX, flickableArea.contentWidth - flickableArea.width));
            }
        }
    }

    onActiveChanged: {
        if (active) {
            refreshClients();
            selectedIndex = (clientsList.length > 1) ? 1 : 0;
        }
    }

    Item {
        id: rootContentItem
        anchors.fill: parent

        MouseArea {
            anchors.fill: parent
            onClicked: altTabWindow.cancelAndClose()
        }

        Rectangle {
            id: switcherCard
            anchors.centerIn: parent
            width: Math.min(altTabWindow.width * 0.85, Math.max(cardsRow.implicitWidth + 32, 280))
            height: 250
            radius: 20
            color: altTabWindow.theme ? altTabWindow.theme.getColor("surface") : "#1b1111"
            border.width: 1
            border.color: altTabWindow.theme ? altTabWindow.theme.getColor("outline") : "#574142"

            layer.enabled: altTabWindow.active
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#80000000"
                shadowBlur: 1.0
                shadowVerticalOffset: 12
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {}
            }

            Item {
                anchors.fill: parent
                anchors.margins: 16
                clip: true

                Flickable {
                    id: flickableArea
                    anchors.fill: parent
                    contentWidth: cardsRow.implicitWidth
                    contentHeight: parent.height
                    interactive: true
                    boundsBehavior: Flickable.StopAtBounds

                    Behavior on contentX {
                        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                    }

                    Row {
                        id: cardsRow
                        spacing: 16
                        anchors.verticalCenter: parent.verticalCenter
                        Repeater {
                            id: cardsRepeater
                            model: altTabWindow.clientsList
                            AltTabCard {}
                        }
                    }
                }
            }
        }
    }
}
