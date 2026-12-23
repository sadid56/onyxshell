import QtQuick
import QtQuick.Layouts
import "../../design"

Rectangle {
    id: inputRoot
    Layout.fillWidth: true
    implicitHeight: Tokens.control.input
    height: Tokens.control.input
    opacity: enabled ? 1 : Tokens.disabledOpacity
    radius: height / 2
    color: inputRoot.theme.getColor("surfaceVariant")
    border.color: textInput.activeFocus ? inputRoot.theme.getColor("primary") : "transparent"
    border.width: textInput.activeFocus ? Tokens.focusWidth : 0

    property var theme: UiDefaults.theme
    property alias text: textInput.text
    property string placeholder: "Search..."
    property alias placeholderText: inputRoot.placeholder
    property string icon: "actions/search.svg"
    property int echoMode: TextInput.Normal
    property bool clearButtonEnabled: true
    property alias textInput: textInput

    signal escapePressed
    signal downPressed
    signal upPressed
    signal leftPressed
    signal rightPressed
    signal returnPressed
    signal editingFinished

    function forceFocus() {
        textInput.forceActiveFocus()
    }

    MouseArea {
        id: inputMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.IBeamCursor
        onClicked: textInput.forceActiveFocus()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.space.inset
        anchors.rightMargin: Tokens.space.inset
        spacing: Tokens.space.compact

        Icon {
            size: Tokens.icon.md
            source: inputRoot.icon.length > 2 ? inputRoot.icon : ""
            visible: inputRoot.icon !== "" && inputRoot.icon.length > 2
            Layout.alignment: Qt.AlignVCenter
            color: textInput.activeFocus ? inputRoot.theme.getColor("primary") : inputRoot.theme.getColor("outline")
        }

        Typography {
            theme: inputRoot.theme
            text: inputRoot.icon
            mono: true
            font.pixelSize: Tokens.typeScale.titleMedium
            color: textInput.activeFocus ? inputRoot.theme.getColor("primary") : inputRoot.theme.getColor("outline")
            visible: inputRoot.icon !== "" && inputRoot.icon.length <= 2
            Layout.alignment: Qt.AlignVCenter

            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.normal
                }
            }
        }

        TextInput {
            id: textInput
            activeFocusOnTab: true
            Accessible.name: inputRoot.placeholder
            Layout.fillWidth: true
            color: inputRoot.theme.getColor("onSurface")
            font.family: inputRoot.theme ? inputRoot.theme.fontFamily : ""
            font.pixelSize: Tokens.typeScale.bodyMedium
            echoMode: inputRoot.echoMode
            selectByMouse: true
            onEditingFinished: inputRoot.editingFinished()
            Layout.alignment: Qt.AlignVCenter

            Typography {
                theme: inputRoot.theme
                text: inputRoot.placeholder
                font.pixelSize: Tokens.typeScale.bodyMedium
                colorRole: "outline"
                visible: !textInput.text
                anchors.verticalCenter: parent.verticalCenter
            }

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    inputRoot.escapePressed()
                    event.accepted = true
                } else if (event.key === Qt.Key_Down) {
                    inputRoot.downPressed()
                    event.accepted = true
                } else if (event.key === Qt.Key_Up) {
                    inputRoot.upPressed()
                    event.accepted = true
                } else if (event.key === Qt.Key_Left && (!textInput.text || textInput.cursorPosition === 0)) {
                    inputRoot.leftPressed()
                    event.accepted = true
                } else if (event.key === Qt.Key_Right && (!textInput.text || textInput.cursorPosition === textInput.text.length)) {
                    inputRoot.rightPressed()
                    event.accepted = true
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    inputRoot.returnPressed()
                    event.accepted = true
                }
            }
        }

        Rectangle {
            id: clearBtn
            width: Tokens.icon.largePlus
            height: Tokens.icon.largePlus
            radius: height / 2
            color: clearMouse.containsMouse ? inputRoot.theme.getColor("surface") : "transparent"
            visible: inputRoot.clearButtonEnabled && textInput.text.length > 0
            Layout.alignment: Qt.AlignVCenter

            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.instant
                }
            }

            Icon {
                anchors.centerIn: parent
                size: Tokens.icon.tiny
                source: "actions/dismiss.svg"
                color: clearMouse.containsMouse ? inputRoot.theme.getColor("primary") : inputRoot.theme.getColor("outline")
            }

            ActionArea {
                id: clearMouse
                highlight: inputRoot.theme.getColor("primary")
                label: "Clear text"
                anchors.fill: parent
                onActivated: {
                    textInput.text = ""
                    textInput.forceActiveFocus()
                }
            }
        }
    }
}
