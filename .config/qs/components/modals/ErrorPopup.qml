import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import "../containers"
import "../ui" as UI
import "../../design"

Popup {
    id: errorWindow

    popupWidth: Tokens.panel.errorWidth
    popupHeight: Math.min(500, mainLayout.implicitHeight + 44)
    contentRectX: 30
    closeOnHoverOutside: false
    showCorners: true
    property string errorText: ""
    property bool isCopied: false

    signal copyRequested(string text)

    onErrorTextChanged: {
        copyTimer.stop()
        isCopied = false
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
        spacing: Tokens.space.lg

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.md

            Rectangle {
                width: Tokens.icon.display
                height: Tokens.icon.display
                radius: height / 2
                color: Qt.alpha(errorWindow.theme.getColor("error"), 0.15)
                Layout.alignment: Qt.AlignVCenter
                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.md
                    icon: "notifications/alert.svg"
                    color: errorWindow.theme.getColor("error")
                }
            }

            ColumnLayout {
                spacing: Tokens.space.micro
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                UI.Typography {
                    theme: errorWindow.theme
                    text: "Configuration Error"
                    variant: "bodyMedium"
                    font.pixelSize: Tokens.typeScale.bodyMedium
                    font.bold: true
                    colorRole: "onSurface"
                }
                UI.Typography {
                    theme: errorWindow.theme
                    text: "Reload failed, system reverted to last safe config."
                    variant: "caption"
                    font.pixelSize: Tokens.typeScale.caption
                    colorRole: "outline"
                }
            }

            Rectangle {
                width: Tokens.icon.xl
                height: Tokens.icon.xl
                radius: height / 2
                color: closeHoverArea.containsMouse ? Qt.alpha(errorWindow.theme.getColor("outline"), 0.1) : "transparent"

                Layout.alignment: Qt.AlignTop
                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.motion.fast
                    }
                }
                UI.Icon {
                    anchors.centerIn: parent
                    size: Tokens.icon.tiny
                    icon: "actions/dismiss.svg"
                    color: errorWindow.theme.getColor("outline")
                }
                MouseArea {
                    id: closeHoverArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: errorWindow.active = false
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(Tokens.panel.errorLimit, errorMsgText.implicitHeight + Tokens.space.xxl)
            radius: Tokens.radius.control
            color: Qt.rgba(0, 0, 0, 0.25)
            border.width: Tokens.space.hairline
            border.color: Qt.alpha(errorWindow.theme.getColor("outline"), 0.15)
            clip: true

            Controls.ScrollView {
                anchors.fill: parent
                anchors.margins: Tokens.space.md
                clip: true
                UI.Typography {
                    id: errorMsgText
                    theme: errorWindow.theme
                    width: parent.width - Tokens.space.xxl
                    text: errorWindow.errorText
                    mono: true
                    font.pixelSize: Tokens.typeScale.bodySmall
                    color: errorWindow.theme.getColor("onErrorContainer") || Tokens.fallback.errorText
                    wrapMode: Text.WrapAnywhere
                    textFormat: Text.PlainText
                    lineHeight: Tokens.typeScale.errorLeading
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.md

            Rectangle {
                id: copyBtn
                Layout.fillWidth: true
                height: Tokens.control.standard
                radius: Tokens.radius.sm
                color: copyBtnHover.containsMouse ? Qt.alpha(errorWindow.theme.getColor("surfaceVariant"), 0.8) : errorWindow.theme.getColor("surfaceVariant")
                border.width: Tokens.space.hairline
                border.color: errorWindow.theme.getColor("outline")
                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.motion.fast
                    }
                }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: Tokens.space.tight
                    UI.Icon {
                        size: Tokens.icon.sm
                        icon: errorWindow.isCopied ? "actions/check.svg" : "actions/image-copy.svg"
                        color: errorWindow.isCopied ? errorWindow.theme.getColor("primary") : errorWindow.theme.getColor("onSurface")
                    }
                    UI.Typography {
                        theme: errorWindow.theme
                        text: errorWindow.isCopied ? "Copied!" : "Copy Error"
                        variant: "labelMedium"
                        font.pixelSize: Tokens.typeScale.bodySmall
                        font.bold: true
                        color: errorWindow.isCopied ? errorWindow.theme.getColor("primary") : errorWindow.theme.getColor("onSurface")
                    }
                }
                MouseArea {
                    id: copyBtnHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        errorWindow.copyRequested(errorWindow.errorText)
                        errorWindow.isCopied = true
                        copyTimer.restart()
                    }
                }
            }

            Rectangle {
                id: dismissBtn
                Layout.preferredWidth: Tokens.control.actionWidth
                height: Tokens.control.standard
                radius: Tokens.radius.sm
                color: dismissBtnHover.containsMouse ? Qt.alpha(errorWindow.theme.getColor("error"), 0.8) : errorWindow.theme.getColor("error")
                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.motion.fast
                    }
                }
                UI.Typography {
                    theme: errorWindow.theme
                    anchors.centerIn: parent
                    text: "Dismiss"
                    variant: "labelMedium"
                    font.pixelSize: Tokens.typeScale.bodySmall
                    font.bold: true
                    color: errorWindow.theme.getColor("onError") || "white"
                }
                MouseArea {
                    id: dismissBtnHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: errorWindow.active = false
                }
            }
        }
    }
}
