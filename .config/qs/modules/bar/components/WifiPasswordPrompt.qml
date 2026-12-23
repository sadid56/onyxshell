import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: promptRoot
    Layout.fillWidth: true
    spacing: Tokens.space.inset

    property var theme: UiDefaults.theme
    property string selectedSsid: ""
    property string errorMessage: ""
    property bool isConnecting: false
    readonly property bool isValidPassword: passwordInput.text.trim().length >= 8

    signal cancelRequested
    signal connectRequested(string password)

    onVisibleChanged: {
        if (!visible) {
            passwordInput.text = ""
            isConnecting = false
        }
    }

    function focusInput() {
        passwordInput.forceFocus()
        errorMessage = ""
        isConnecting = false
    }

    function showError(msg) {
        isConnecting = false
        errorMessage = msg && msg !== "" ? msg : "Incorrect password. Please try again."
        passwordInput.forceFocus()
    }

    UI.Typography {
        theme: promptRoot.theme
        text: "Connect to Network"
        variant: "titleMedium"
        font.pixelSize: Tokens.typeScale.titleSmall
        colorRole: "onSurface"
    }

    UI.Typography {
        theme: promptRoot.theme
        text: promptRoot.selectedSsid
        variant: "bodyMedium"
        font.bold: true
        colorRole: "primary"
        elide: Text.ElideRight
        Layout.fillWidth: true
    }

    UI.Input {
        id: passwordInput
        theme: promptRoot.theme
        placeholder: "Enter password (min 8 chars)..."
        icon: UiIcons.getIcon("system/lock-closed.svg")
        echoMode: TextInput.Password
        onTextChanged: {
            if (promptRoot.errorMessage !== "") {
                promptRoot.errorMessage = ""
            }
        }
        onEscapePressed: {
            passwordInput.text = ""
            promptRoot.errorMessage = ""
            promptRoot.cancelRequested()
        }
        onReturnPressed: {
            if (promptRoot.isValidPassword && !promptRoot.isConnecting) {
                promptRoot.isConnecting = true
                promptRoot.errorMessage = ""
                promptRoot.connectRequested(passwordInput.text)
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.space.tight
        visible: promptRoot.errorMessage !== ""

        IconImage {
            width: Tokens.icon.sm
            height: Tokens.icon.sm
            source: UiIcons.getIcon("notifications/alert.svg")
            Layout.alignment: Qt.AlignVCenter
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: promptRoot.theme.getColor("error")
            }
        }

        UI.Typography {
            theme: promptRoot.theme
            Layout.fillWidth: true
            text: promptRoot.errorMessage
            variant: "bodySmall"
            font.bold: true
            colorRole: "error"
            wrapMode: Text.Wrap
            Layout.alignment: Qt.AlignVCenter
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.space.md

        Rectangle {
            Layout.fillWidth: true
            height: Tokens.control.field
            radius: Tokens.radius.sm
            color: promptRoot.theme.getColor("surfaceVariant")

            UI.Typography {
                theme: promptRoot.theme
                anchors.centerIn: parent
                text: "Cancel"
                variant: "labelMedium"
                font.bold: true
                colorRole: "onSurface"
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    passwordInput.text = ""
                    promptRoot.errorMessage = ""
                    promptRoot.isConnecting = false
                    promptRoot.cancelRequested()
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: Tokens.control.field
            radius: Tokens.radius.sm
            color: promptRoot.isValidPassword ? promptRoot.theme.getColor("primary") : promptRoot.theme.getColor("surfaceVariant")
            opacity: (promptRoot.isValidPassword && !promptRoot.isConnecting) ? 1.0 : 0.45

            Behavior on opacity {
                NumberAnimation {
                    duration: Tokens.motion.fast
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.fast
                }
            }

            UI.Typography {
                theme: promptRoot.theme
                anchors.centerIn: parent
                text: promptRoot.isConnecting ? "Connecting..." : "Connect"
                variant: "labelMedium"
                font.bold: true
                color: promptRoot.isValidPassword ? promptRoot.theme.getColor("onPrimary") : promptRoot.theme.getColor("outline")
            }

            MouseArea {
                anchors.fill: parent
                enabled: promptRoot.isValidPassword && !promptRoot.isConnecting
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (promptRoot.isValidPassword && !promptRoot.isConnecting) {
                        promptRoot.isConnecting = true
                        promptRoot.errorMessage = ""
                        promptRoot.connectRequested(passwordInput.text)
                    }
                }
            }
        }
    }
}
