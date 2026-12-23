import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../components/containers"
import "../../components/ui" as UI
import "../../design"

LayerWindow {
    id: kbPopup

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || modalCard.opacity > 0.01

    property var theme: rootTheme
    property var shortcuts: []
    property bool loaded: false

    readonly property var groupedShortcuts: {
        var order = [];
        var map = {};
        for (var i = 0; i < shortcuts.length; i++) {
            var entry = shortcuts[i];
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
            listFlick.contentY = 0;
            Qt.callLater(() => modalCard.forceActiveFocus());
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
        focus: true
        Keys.onEscapePressed: kbPopup.active = false

        opacity: kbPopup.active ? 1.0 : 0.0
        scale: kbPopup.active ? 1.0 : 0.95
        Behavior on opacity { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.standard } }
        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }

        layer.enabled: kbPopup.visible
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

            UI.EmptyState {
                visible: kbPopup.loaded && kbPopup.groupedShortcuts.length === 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                theme: kbPopup.theme
                icon: "system/keyboard.svg"
                title: "No shortcuts found"
                subtitle: "Check ~/.config/hypr/lua/keybinds.lua"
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
