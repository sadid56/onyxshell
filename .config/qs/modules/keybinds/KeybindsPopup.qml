import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../components/containers"
import "../../components/ui" as UI
import "../../core/SearchUtils.js" as SearchUtils
import "../../design"

LayerWindow {
    id: kbPopup

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || modalCard.opacity > 0.01

    property var theme: rootTheme
    property string searchQuery: ""
    property var shortcuts: []
    property bool loaded: false

    readonly property var groupedShortcuts: {
        var filtered = SearchUtils.filterByFields(shortcuts, searchQuery, ["keys", "desc", "group"]);

        var order = [];
        var map = {};
        for (var i = 0; i < filtered.length; i++) {
            var entry = filtered[i];
            var grp = entry.group || "General";
            if (!map[grp]) {
                map[grp] = { group: grp, items: [] };
                order.push(map[grp]);
            }
            map[grp].items.push(entry);
        }
        return order;
    }

    Process {
        id: keybindsFetcher
        command: [Quickshell.env("HOME") + "/.config/qs/scripts/keybinds.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var parsed = JSON.parse(text.trim());
                    if (Array.isArray(parsed)) kbPopup.shortcuts = parsed;
                } catch (e) {}
                kbPopup.loaded = true;
            }
        }
    }

    onActiveChanged: {
        if (active) {
            if (!keybindsFetcher.running) keybindsFetcher.running = true;
            searchInput.text = "";
            kbPopup.searchQuery = "";
            listFlick.contentY = 0;
            Qt.callLater(() => searchInput.forceActiveFocus());
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(kbPopup.theme.getColor("shadow"), 0.35)
        opacity: kbPopup.active ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.standard } }

        MouseArea {
            anchors.fill: parent
            onClicked: kbPopup.active = false
        }
    }

    Rectangle {
        id: modalCard
        anchors.centerIn: parent
        width: Math.max(1, Math.min(parent.width - 2 * Design.space.xxl, 700))
        height: Math.max(1, Math.min(parent.height - 2 * Design.space.section, 560))
        radius: Design.radius.dialog
        color: kbPopup.theme.getColor("surface")
        border.width: 1
        border.color: Qt.alpha(kbPopup.theme.getColor("outlineVariant"), 0.35)
        clip: true

        opacity: kbPopup.active ? 1.0 : 0.0
        scale: kbPopup.active ? 1.0 : 0.95
        Behavior on opacity { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.standard } }
        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }

        layer.enabled: Design.shadowsEnabled && kbPopup.visible
        layer.effect: MultiEffect {
            shadowEnabled: kbPopup.active
            shadowColor: "#75000000"
            shadowBlur: 1.0
            shadowVerticalOffset: 10
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Design.space.inset
            spacing: Design.space.md

            RowLayout {
                Layout.fillWidth: true
                spacing: Design.space.sm

                UI.Icon {
                    size: Design.icon.lg
                    icon: "system/keyboard.svg"
                    color: kbPopup.theme.getColor("primary")
                }

                UI.Typography {
                    Layout.fillWidth: true
                    theme: kbPopup.theme
                    text: "Keyboard Shortcuts"
                    variant: "titleMedium"
                    font.bold: true
                    colorRole: "onSurface"
                }

                Rectangle {
                    implicitHeight: 24
                    implicitWidth: hintLabel.implicitWidth + 14
                    radius: Design.radius.sm
                    color: Qt.alpha(kbPopup.theme.getColor("surfaceVariant"), 0.65)

                    UI.Typography {
                        id: hintLabel
                        anchors.centerIn: parent
                        theme: kbPopup.theme
                        text: "SUPER + /"
                        mono: true
                        variant: "labelSmall"
                        colorRole: "onSurfaceVariant"
                    }
                }

                UI.IconButton {
                    theme: kbPopup.theme
                    icon: "actions/dismiss.svg"
                    accessibleName: "Close shortcuts"
                    buttonSize: 32
                    iconSize: Design.icon.md
                    onClicked: kbPopup.active = false
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                radius: height / 2
                color: Qt.alpha(kbPopup.theme.getColor("surfaceVariant"), 0.65)
                border.width: searchInput.activeFocus ? 1 : 0
                border.color: kbPopup.theme.getColor("primary")

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Design.space.md
                    anchors.rightMargin: Design.space.md
                    spacing: Design.space.sm

                    UI.Icon {
                        size: Design.icon.md
                        icon: "actions/search.svg"
                        color: kbPopup.theme.getColor("onSurfaceVariant")
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        color: kbPopup.theme.getColor("onSurface")
                        font.family: kbPopup.theme.getFont()
                        font.pixelSize: Design.typeScale.bodyMedium
                        selectByMouse: true
                        onTextChanged: kbPopup.searchQuery = text
                        Keys.onEscapePressed: {
                            if (text.length > 0) {
                                text = "";
                            } else {
                                kbPopup.active = false;
                            }
                        }

                        UI.Typography {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !searchInput.text
                            theme: kbPopup.theme
                            text: "Search shortcuts (e.g. overview, workspace, screenshot, lock)..."
                            variant: "bodySmall"
                            colorRole: "onSurfaceVariant"
                        }
                    }

                    UI.IconButton {
                        visible: searchInput.text.length > 0
                        theme: kbPopup.theme
                        icon: "actions/dismiss.svg"
                        accessibleName: "Clear search"
                        buttonSize: 24
                        iconSize: Design.icon.sm
                        onClicked: searchInput.text = ""
                    }
                }
            }

            UI.EmptyState {
                visible: kbPopup.loaded && kbPopup.groupedShortcuts.length === 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                theme: kbPopup.theme
                icon: "system/keyboard.svg"
                title: "No matching shortcuts"
                subtitle: "Try a different keyword or key name"
            }

            Flickable {
                id: listFlick
                visible: kbPopup.groupedShortcuts.length > 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: groupsCol.implicitHeight + Design.space.md
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: groupsCol
                    width: listFlick.width
                    spacing: Design.space.lg

                    Repeater {
                        model: kbPopup.groupedShortcuts

                        delegate: ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Design.space.xs

                            UI.Typography {
                                Layout.fillWidth: true
                                Layout.bottomMargin: Design.space.micro
                                theme: kbPopup.theme
                                text: modelData.group
                                variant: "labelLarge"
                                font.bold: true
                                color: kbPopup.theme.getColor("primary")
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: itemsCol.implicitHeight + Design.space.sm * 2
                                radius: Design.radius.card
                                color: Qt.alpha(kbPopup.theme.getColor("surfaceVariant"), 0.32)

                                ColumnLayout {
                                    id: itemsCol
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: Design.space.sm
                                    spacing: Design.space.xs

                                    Repeater {
                                        model: modelData.items

                                        delegate: RowLayout {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 32
                                            spacing: Design.space.compact

                                            UI.Typography {
                                                Layout.fillWidth: true
                                                theme: kbPopup.theme
                                                text: modelData.desc
                                                variant: "bodyMedium"
                                                colorRole: "onSurface"
                                                elide: Text.ElideRight
                                            }

                                            Rectangle {
                                                Layout.preferredHeight: 24
                                                implicitWidth: keyLabel.implicitWidth + 14
                                                radius: Design.radius.sm
                                                color: Qt.alpha(kbPopup.theme.getColor("surfaceVariant"), 0.85)
                                                border.width: 1
                                                border.color: Qt.alpha(kbPopup.theme.getColor("outlineVariant"), 0.3)

                                                UI.Typography {
                                                    id: keyLabel
                                                    anchors.centerIn: parent
                                                    theme: kbPopup.theme
                                                    text: modelData.keys
                                                    mono: true
                                                    variant: "labelSmall"
                                                    font.bold: true
                                                    color: kbPopup.theme.getColor("primary")
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
