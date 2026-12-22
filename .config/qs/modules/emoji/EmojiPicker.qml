import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../components/containers"
import "../../components/ui" as UI
import "../../core/SearchUtils.js" as SearchUtils
import "../../design"

Popup {
    id: emojiWindow

    popupWidth: 480
    popupHeight: 460
    closeOnHoverOutside: false

    property var allEmojis: []
    property string searchQuery: ""

    readonly property var filteredEmojis: SearchUtils.filterByFields(allEmojis, searchQuery, ["n", "k", "e"])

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
            emojiGrid.currentIndex = 0;
            Qt.callLater(() => searchInput.forceFocus());
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: emojiWindow.active
        onActivated: emojiWindow.active = false
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Design.space.sm

        UI.Input {
            id: searchInput
            Layout.fillWidth: true
            Layout.leftMargin: Design.space.micro
            theme: emojiWindow.theme
            placeholder: "Search emojis..."
            icon: shellConfig.getIcon("actions/search.svg")

            onTextChanged: {
                emojiWindow.searchQuery = text;
                emojiGrid.currentIndex = emojiWindow.filteredEmojis.length > 0 ? 0 : -1;
            }
            onEscapePressed: emojiWindow.active = false
            onReturnPressed: {
                var idx = (emojiGrid.currentIndex >= 0 && emojiGrid.currentIndex < emojiWindow.filteredEmojis.length) ? emojiGrid.currentIndex : 0;
                if (emojiWindow.filteredEmojis.length > 0) {
                    emojiWindow.pickEmoji(emojiWindow.filteredEmojis[idx].e);
                }
            }
            onDownPressed: {
                if (emojiGrid.count > 0) {
                    emojiGrid.currentIndex = Math.min(emojiGrid.count - 1, Math.max(0, emojiGrid.currentIndex));
                    emojiGrid.forceActiveFocus();
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: -2
            Layout.rightMargin: -2
            Layout.topMargin: Design.space.xs
            Layout.bottomMargin: Design.space.xs
            height: 1
            color: emojiWindow.theme.getColor("outlineVariant")
            opacity: 0.35
        }

        UI.EmptyState {
            Layout.fillWidth: true
            Layout.fillHeight: true
            theme: emojiWindow.theme
            searchQuery: emojiWindow.searchQuery
            defaultIcon: "actions/search.svg"
            title: "No emojis found"
            subtitle: emojiWindow.searchQuery !== "" ? "Try searching for a different keyword" : ""
            visible: emojiWindow.filteredEmojis.length === 0
        }

        GridView {
            id: emojiGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: emojiWindow.filteredEmojis.length > 0
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            readonly property int cols: Math.max(1, Math.min(8, Math.floor(width / 56)))
            cellWidth: Math.max(1, Math.floor(width / cols))
            cellHeight: 56
            model: emojiWindow.filteredEmojis

            Keys.onEscapePressed: emojiWindow.active = false
            Keys.onReturnPressed: {
                if (currentIndex >= 0 && currentIndex < emojiWindow.filteredEmojis.length) {
                    emojiWindow.pickEmoji(emojiWindow.filteredEmojis[currentIndex].e);
                }
            }
            Keys.onUpPressed: {
                if (currentIndex < cols) searchInput.forceFocus();
                else moveCurrentIndexUp();
            }

            delegate: Item {
                width: emojiGrid.cellWidth
                height: emojiGrid.cellHeight

                Rectangle {
                    anchors.centerIn: parent
                    width: 48
                    height: 48
                    radius: Design.radius.md
                    color: (cellMouse.containsMouse || emojiGrid.currentIndex === index)
                        ? emojiWindow.theme.getColor("secondaryContainer")
                        : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: modelData.e || ""
                        font.pixelSize: Design.typeScale.displayLarge
                    }

                    MouseArea {
                        id: cellMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: emojiGrid.currentIndex = index
                        onClicked: emojiWindow.pickEmoji(modelData.e)
                    }
                }
            }
        }
    }
}
