import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../components/containers"
import "../../components/ui" as UI
import "../../design"

LayerWindow {
    id: emojiWindow

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || pickerCard.opacity > 0.01

    property var theme: rootTheme
    readonly property int popupWidth: Math.max(1, Math.min(420, width - 2 * Design.space.lg))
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
        height: Math.max(1, Math.min(400, emojiWindow.height - 2 * Design.space.lg))
        radius: Design.radius.dialog
        color: emojiWindow.theme.getColor("surface")
        border.width: 1
        border.color: Qt.alpha(emojiWindow.theme.getColor("outlineVariant"), 0.4)
        clip: true

        opacity: emojiWindow.active ? 1.0 : 0.0
        scale: emojiWindow.active ? 1.0 : 0.94
        Behavior on opacity { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.standard } }
        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }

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
            anchors.margins: Design.space.inset
            spacing: Design.space.compact

            // M3 pill search input
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                radius: height / 2
                color: Qt.alpha(emojiWindow.theme.getColor("surfaceVariant"), 0.65)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Design.space.inset
                    anchors.rightMargin: Design.space.inset
                    spacing: Design.space.sm

                    UI.Icon {
                        size: Design.icon.md
                        icon: "actions/search.svg"
                        color: emojiWindow.theme.getColor("onSurfaceVariant")
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        color: emojiWindow.theme.getColor("onSurface")
                        font.family: emojiWindow.theme ? emojiWindow.theme.getFont() : "Noto Sans"
                        font.pixelSize: Design.typeScale.bodyMedium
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
                cellWidth: Math.max(1, Math.floor(width / Math.max(1, Math.min(8, Math.floor(width / 44)))))
                cellHeight: 46
                model: emojiWindow.filteredEmojis

                delegate: Item {
                    width: emojiGrid.cellWidth
                    height: emojiGrid.cellHeight

                    Rectangle {
                        anchors.centerIn: parent
                        width: 40
                        height: 40
                        radius: Design.radius.md
                        color: cellMouse.containsMouse
                            ? Qt.alpha(emojiWindow.theme.getColor("primary"), 0.22)
                            : "transparent"

                        Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                        Text {
                            anchors.centerIn: parent
                            text: modelData.e || ""
                            font.pixelSize: Design.typeScale.titleLarge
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
