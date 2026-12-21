import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../../components/ui" as UI

ColumnLayout {
    id: kbRoot
    Layout.fillWidth: true
    spacing: 12

    property var theme
    property string searchQuery: ""
    property var shortcuts: []
    property bool loaded: false

    readonly property var filtered: {
        var q = searchQuery.trim().toLowerCase();
        if (!q) return shortcuts;
        return shortcuts.filter(item =>
            (item.keys || "").toLowerCase().indexOf(q) !== -1 ||
            (item.desc || "").toLowerCase().indexOf(q) !== -1 ||
            (item.group || "").toLowerCase().indexOf(q) !== -1
        );
    }

    Process {
        id: keybindsLoader
        command: [Quickshell.env("HOME") + "/.config/qs/scripts/keybinds.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var parsed = JSON.parse(text.trim());
                    if (Array.isArray(parsed)) kbRoot.shortcuts = parsed;
                } catch (e) {}
                kbRoot.loaded = true;
            }
        }
    }

    onVisibleChanged: {
        if (visible && !loaded && !keybindsLoader.running) {
            keybindsLoader.running = true;
        }
    }

    Component.onCompleted: {
        if (visible && !loaded) keybindsLoader.running = true;
    }

    // Search bar
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 36
        radius: 18
        color: kbRoot.theme ? Qt.alpha(kbRoot.theme.getColor("surfaceVariant"), 0.65) : "#2a272b"

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 8

            UI.Icon {
                size: 15
                icon: "actions/search.svg"
                color: kbRoot.theme ? kbRoot.theme.getColor("onSurfaceVariant") : "#c8c5cc"
            }

            TextInput {
                id: filterInput
                Layout.fillWidth: true
                color: kbRoot.theme ? kbRoot.theme.getColor("onSurface") : "#e5e1e3"
                font.family: kbRoot.theme ? kbRoot.theme.getFont() : "Noto Sans"
                font.pixelSize: 13
                selectByMouse: true
                onTextChanged: kbRoot.searchQuery = text

                UI.Typography {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !filterInput.text
                    theme: kbRoot.theme
                    text: "Filter shortcuts (e.g. float, lock, tab)..."
                    variant: "bodySmall"
                    colorRole: "onSurfaceVariant"
                }
            }
        }
    }

    UI.Typography {
        visible: kbRoot.loaded && kbRoot.filtered.length === 0
        theme: kbRoot.theme
        text: "No matching keybindings found."
        variant: "bodySmall"
        colorRole: "onSurfaceVariant"
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        Repeater {
            model: kbRoot.filtered

            delegate: RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                spacing: 10

                UI.Typography {
                    Layout.fillWidth: true
                    theme: kbRoot.theme
                    text: modelData.desc
                    variant: "bodyMedium"
                    colorRole: "onSurface"
                    elide: Text.ElideRight
                }

                Rectangle {
                    Layout.preferredHeight: 24
                    implicitWidth: keyText.implicitWidth + 14
                    radius: 8
                    color: kbRoot.theme ? Qt.alpha(kbRoot.theme.getColor("surfaceVariant"), 0.85) : "#343238"

                    UI.Typography {
                        id: keyText
                        anchors.centerIn: parent
                        theme: kbRoot.theme
                        text: modelData.keys
                        mono: true
                        variant: "labelSmall"
                        font.bold: true
                        color: kbRoot.theme ? kbRoot.theme.getColor("primary") : "#ffb3b4"
                    }
                }
            }
        }
    }
}
