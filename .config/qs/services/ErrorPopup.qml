import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import "../components/containers"
import "../components/ui" as UI
import "../design"

Popup {
    id: errorWindow

    popupWidth: 420
    popupHeight: Math.min(500, mainLayout.implicitHeight + 44)
    contentRectX: 30
    closeOnHoverOutside: false
    showCorners: true
    property string errorText: ""
    property bool isCopied: false

    Connections {
        target: Quickshell

        function onReloadFailed(error) {
            Quickshell.inhibitReloadPopup();
            errorWindow.errorText = error || "Failed to load configuration.";
            errorWindow.active = true;
        }

        function onReloadCompleted() {
            Quickshell.inhibitReloadPopup();
            errorWindow.active = false;
        }
    }

    Timer {
        id: copyTimer
        interval: 1800
        running: false
        repeat: false
        onTriggered: errorWindow.isCopied = false
    }

    ColumnLayout {
        id: mainLayout
        Layout.fillWidth: true
        spacing: Design.space.lg

        RowLayout {
            Layout.fillWidth: true
            spacing: Design.space.md

            Rectangle {
                width: 32; height: 32; radius: height / 2
                color: Qt.rgba(errorWindow.theme.getColor("error").r, errorWindow.theme.getColor("error").g, errorWindow.theme.getColor("error").b, 0.15)
                Layout.alignment: Qt.AlignVCenter
                IconImage {
                    anchors.centerIn: parent; width: 16; height: 16
                    source: shellConfig.getIcon("notifications/alert.svg")
                    layer.enabled: true
                    layer.effect: MultiEffect { colorization: 1.0; colorizationColor: errorWindow.theme.getColor("error") }
                }
            }

            ColumnLayout {
                spacing: Design.space.micro; Layout.fillWidth: true; Layout.alignment: Qt.AlignVCenter
                UI.Typography { theme: errorWindow.theme; text: "Configuration Error"; variant: "bodyMedium"; font.pixelSize: Design.typeScale.bodyMedium; font.bold: true; colorRole: "onSurface" }
                UI.Typography { theme: errorWindow.theme; text: "Reload failed, system reverted to last safe config."; variant: "caption"; font.pixelSize: Design.typeScale.caption; colorRole: "outline" }
            }

            Rectangle {
                width: 24; height: 24; radius: height / 2
                color: closeHoverArea.containsMouse ? Qt.rgba(errorWindow.theme.getColor("outline").r, errorWindow.theme.getColor("outline").g, errorWindow.theme.getColor("outline").b, 0.1) : "transparent"
                Layout.alignment: Qt.AlignTop
                Behavior on color { ColorAnimation { duration: Design.motion.fast } }
                IconImage {
                    anchors.centerIn: parent; width: 12; height: 12
                    source: shellConfig.getIcon("actions/dismiss.svg")
                    layer.enabled: true
                    layer.effect: MultiEffect { colorization: 1.0; colorizationColor: errorWindow.theme.getColor("outline") }
                }
                MouseArea { id: closeHoverArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: errorWindow.active = false }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(300, errorMsgText.implicitHeight + 24)
            radius: Design.radius.control
            color: Qt.rgba(0, 0, 0, 0.25)
            border.width: 1
            border.color: Qt.rgba(errorWindow.theme.getColor("outline").r, errorWindow.theme.getColor("outline").g, errorWindow.theme.getColor("outline").b, 0.15)
            clip: true

            ScrollView {
                anchors.fill: parent; anchors.margins: Design.space.md; clip: true
                UI.Typography {
                    id: errorMsgText
                    theme: errorWindow.theme
                    width: parent.width - 24
                    text: errorWindow.errorText
                    mono: true
                    font.pixelSize: Design.typeScale.bodySmall
                    color: errorWindow.theme.getColor("onErrorContainer") || "#ffb4ab"
                    wrapMode: Text.WrapAnywhere
                    textFormat: Text.PlainText
                    lineHeight: 1.2
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Design.space.md

            Rectangle {
                id: copyBtn
                Layout.fillWidth: true; height: 34; radius: Design.radius.sm
                color: copyBtnHover.containsMouse ? Qt.rgba(errorWindow.theme.getColor("surfaceVariant").r, errorWindow.theme.getColor("surfaceVariant").g, errorWindow.theme.getColor("surfaceVariant").b, 0.8) : errorWindow.theme.getColor("surfaceVariant")
                border.width: 1; border.color: errorWindow.theme.getColor("outline")
                Behavior on color { ColorAnimation { duration: Design.motion.fast } }

                RowLayout {
                    anchors.centerIn: parent; spacing: Design.space.tight
                    IconImage {
                        width: 14; height: 14
                        source: shellConfig.getIcon(errorWindow.isCopied ? "actions/check.svg" : "actions/image-copy.svg")
                        layer.enabled: true
                        layer.effect: MultiEffect { colorization: 1.0; colorizationColor: errorWindow.isCopied ? errorWindow.theme.getColor("primary") : errorWindow.theme.getColor("onSurface") }
                    }
                    UI.Typography { theme: errorWindow.theme; text: errorWindow.isCopied ? "Copied!" : "Copy Error"; variant: "labelMedium"; font.pixelSize: Design.typeScale.bodySmall; font.bold: true; color: errorWindow.isCopied ? errorWindow.theme.getColor("primary") : errorWindow.theme.getColor("onSurface") }
                }
                MouseArea {
                    id: copyBtnHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { Quickshell.execDetached(["wl-copy", "--", errorWindow.errorText]); errorWindow.isCopied = true; copyTimer.restart(); }
                }
            }

            Rectangle {
                id: dismissBtn
                Layout.preferredWidth: 100; height: 34; radius: Design.radius.sm
                color: dismissBtnHover.containsMouse ? Qt.rgba(errorWindow.theme.getColor("error").r, errorWindow.theme.getColor("error").g, errorWindow.theme.getColor("error").b, 0.8) : errorWindow.theme.getColor("error")
                Behavior on color { ColorAnimation { duration: Design.motion.fast } }
                UI.Typography { theme: errorWindow.theme; anchors.centerIn: parent; text: "Dismiss"; variant: "labelMedium"; font.pixelSize: Design.typeScale.bodySmall; font.bold: true; color: errorWindow.theme.getColor("onError") || "white" }
                MouseArea { id: dismissBtnHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: errorWindow.active = false }
            }
        }
    }
}
