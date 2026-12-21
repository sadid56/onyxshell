import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../components/containers"
import "../../components/ui" as UI

LayerWindow {
    id: emojiWindow

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || pickerCard.opacity > 0.01

    property var theme: rootTheme
    property int popupWidth: 420
    property var allEmojis: []
    property string searchQuery: ""

    readonly property var filteredEmojis: {
        var q = searchQuery.trim().toLowerCase();
        if (!q) return allEmojis;
        var out = [];
        for (var i = 0; i < allEmojis.length; i++) {
            var item = allEmojis[i];
            if ((item.n && item.n.toLowerCase().indexOf(q) !== -1) ||
                (item.k && item.k.toLowerCase().indexOf(q) !== -1) ||
                (item.e && item.e.indexOf(q) !== -1)) {
                out.push(item);
            }
        }
        return out;
    }

    FileView {
        id: emojisFile
        path: ((root?.shellConfig)
            ? root.shellConfig.quickshellDir
            : (Quickshell.env("HOME") + "/.config/qs")) + "/assets/emojis.json"
        onLoaded: {
            try {
                var parsed = JSON.parse(text());
                if (Array.isArray(parsed)) emojiWindow.allEmojis = parsed;
            } catch (e) {}
        }
    }

    function pickEmoji(emojiChar) {
        if (!emojiChar) return;
        Quickshell.execDetached(["wl-copy", "--", emojiChar]);
        emojiWindow.active = false;
    }

    onActiveChanged: {
        if (active) {
            searchInput.text = "";
            emojiWindow.searchQuery = "";
            Qt.callLater(() => searchInput.forceActiveFocus());
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: emojiWindow.active = false
    }

    Rectangle {
        id: pickerCard
        anchors.centerIn: parent
        width: emojiWindow.popupWidth
        height: 400
        radius: 22
        color: emojiWindow.theme.getColor("surface")
        border.width: 1
        border.color: Qt.alpha(emojiWindow.theme.getColor("outlineVariant"), 0.4)
        clip: true

        opacity: emojiWindow.active ? 1.0 : 0.0
        scale: emojiWindow.active ? 1.0 : 0.94
        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutQuint } }

        layer.enabled: emojiWindow.visible
        layer.effect: MultiEffect {
            shadowEnabled: emojiWindow.active
            shadowColor: "#70000000"
            shadowBlur: 1.0
            shadowVerticalOffset: 8
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            // M3 pill search input
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                radius: 20
                color: Qt.alpha(emojiWindow.theme.getColor("surfaceVariant"), 0.65)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 8

                    UI.Icon {
                        size: 16
                        icon: "actions/search.svg"
                        color: emojiWindow.theme.getColor("onSurfaceVariant")
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        color: emojiWindow.theme.getColor("onSurface")
                        font.family: emojiWindow.theme ? emojiWindow.theme.getFont() : "Noto Sans"
                        font.pixelSize: 13
                        selectByMouse: true
                        onTextChanged: emojiWindow.searchQuery = text
                        Keys.onEscapePressed: emojiWindow.active = false
                        Keys.onReturnPressed: {
                            if (emojiWindow.filteredEmojis.length > 0) {
                                emojiWindow.pickEmoji(emojiWindow.filteredEmojis[0].e);
                            }
                        }

                        UI.Typography {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !searchInput.text
                            theme: emojiWindow.theme
                            text: "Search emojis..."
                            variant: "bodySmall"
                            colorRole: "onSurfaceVariant"
                        }
                    }

                    UI.Typography {
                        visible: emojiWindow.filteredEmojis.length > 0
                        theme: emojiWindow.theme
                        text: String(emojiWindow.filteredEmojis.length)
                        variant: "labelSmall"
                        colorRole: "onSurfaceVariant"
                    }
                }
            }

            GridView {
                id: emojiGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: Math.floor(width / 8)
                cellHeight: 46
                model: emojiWindow.filteredEmojis

                delegate: Item {
                    width: emojiGrid.cellWidth
                    height: emojiGrid.cellHeight

                    Rectangle {
                        anchors.centerIn: parent
                        width: 40
                        height: 40
                        radius: 12
                        color: cellMouse.containsMouse
                            ? Qt.alpha(emojiWindow.theme.getColor("primary"), 0.22)
                            : "transparent"

                        Behavior on color { ColorAnimation { duration: 100 } }

                        Text {
                            anchors.centerIn: parent
                            text: modelData.e || ""
                            font.pixelSize: 22
                        }

                        MouseArea {
                            id: cellMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: emojiWindow.pickEmoji(modelData.e)
                        }
                    }
                }
            }
        }
    }
}
