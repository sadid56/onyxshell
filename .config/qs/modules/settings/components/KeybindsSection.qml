import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: kbRoot
    Layout.fillWidth: true
    spacing: Design.space.md

    property var theme: rootTheme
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
        radius: height / 2
        color: Qt.alpha(kbRoot.theme.getColor("surfaceVariant"), 0.65)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Design.space.md
            anchors.rightMargin: Design.space.md
            spacing: Design.space.sm

            UI.Icon {
                size: Design.icon.md
                icon: "actions/search.svg"
                color: kbRoot.theme.getColor("onSurfaceVariant")
            }

            TextInput {
                id: filterInput
                Layout.fillWidth: true
                color: kbRoot.theme.getColor("onSurface")
                font.family: kbRoot.theme ? kbRoot.theme.getFont() : "Noto Sans"
                font.pixelSize: Design.typeScale.bodyMedium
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
        spacing: Design.space.xs

        Repeater {
            model: kbRoot.filtered

            delegate: RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                spacing: Design.space.compact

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
                    radius: Design.radius.sm
                    color: Qt.alpha(kbRoot.theme.getColor("surfaceVariant"), 0.85)

                    UI.Typography {
                        id: keyText
                        anchors.centerIn: parent
                        theme: kbRoot.theme
                        text: modelData.keys
                        mono: true
                        variant: "labelSmall"
                        font.bold: true
                        color: kbRoot.theme.getColor("primary")
                    }
                }
            }
        }
    }
}
