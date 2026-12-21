import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../components/containers"
import "./components"
import "../../design"

LayerWindow {
    id: altTabWindow

    property bool active: false
    visible: active

    property var theme: rootTheme
    property int selectedIndex: 0
    property var clientsList: []

    required property var windowService

    function refreshClients() {
        clientsList = windowService.windows(true);
    }

    function advance(offset) {
        const count = clientsList.length;
        if (count) selectedIndex = ((selectedIndex + offset) % count + count) % count;
    }

    function switchNow(offset) {
        active = false;
        refreshClients();
        selectedIndex = 0;
        advance(offset);
        clientsList[selectedIndex]?.top?.activate();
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
            radius: Design.radius.base
            color: altTabWindow.theme.getColor("surface")
            border.width: 1
            border.color: altTabWindow.theme.getColor("outline")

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
                anchors.margins: Design.space.lg
                clip: true

                Flickable {
                    id: flickableArea
                    anchors.fill: parent
                    contentWidth: cardsRow.implicitWidth
                    contentHeight: parent.height
                    interactive: true
                    boundsBehavior: Flickable.StopAtBounds

                    Behavior on contentX {
                        NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter }
                    }

                    Row {
                        id: cardsRow
                        spacing: Design.space.lg
                        anchors.verticalCenter: parent.verticalCenter
                        Repeater {
                            id: cardsRepeater
                            model: altTabWindow.active ? altTabWindow.clientsList : []
                            AltTabCard {}
                        }
                    }
                }
            }
        }
    }
}
