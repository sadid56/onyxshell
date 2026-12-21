import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../design"

Rectangle {
    id: inputRoot
    Layout.fillWidth: true
    implicitHeight: 40
    height: 40
    opacity: enabled ? 1 : Design.disabledOpacity
    radius: height / 2
    color: inputRoot.theme.getColor("surfaceVariant")
    border.color: textInput.activeFocus ? inputRoot.theme.getColor("primary") : "transparent"
    border.width: textInput.activeFocus ? Design.focusWidth : 0

    Behavior on border.color { ColorAnimation { duration: Design.motion.normal } }
    Behavior on color { ColorAnimation { duration: Design.motion.normal } }

    property var theme: rootTheme
    property alias text: textInput.text
    property string placeholder: "Search..."
    property alias placeholderText: inputRoot.placeholder
    property string icon: "actions/search.svg"
    property int echoMode: TextInput.Normal
    property bool clearButtonEnabled: true
    property alias textInput: textInput

    signal escapePressed()
    signal downPressed()
    signal upPressed()
    signal leftPressed()
    signal rightPressed()
    signal returnPressed()
    signal editingFinished()

    function forceFocus() {
        textInput.forceActiveFocus();
    }

    function resolveIcon(src) {
        return shellConfig.getIcon(src);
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
        anchors.leftMargin: Design.space.inset
        anchors.rightMargin: Design.space.inset
        spacing: Design.space.compact

        IconImage {
            width: 16
            height: 16
            source: inputRoot.resolveIcon(inputRoot.icon)
            visible: inputRoot.icon !== "" && inputRoot.icon.length > 2
            Layout.alignment: Qt.AlignVCenter
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: textInput.activeFocus ? inputRoot.theme.getColor("primary") : inputRoot.theme.getColor("outline")
            }
        }

        Typography {
            theme: inputRoot.theme
            text: inputRoot.icon
            mono: true
            font.pixelSize: Design.typeScale.titleMedium
            color: textInput.activeFocus ? inputRoot.theme.getColor("primary") : inputRoot.theme.getColor("outline")
            visible: inputRoot.icon !== "" && inputRoot.icon.length <= 2
            Layout.alignment: Qt.AlignVCenter

            Behavior on color { ColorAnimation { duration: Design.motion.normal } }
        }

        TextInput {
            id: textInput
            activeFocusOnTab: true
            Accessible.name: inputRoot.placeholder
            Layout.fillWidth: true
            color: inputRoot.theme.getColor("onSurface")
            font.family: inputRoot.theme ? inputRoot.theme.fontFamily : ""
            font.pixelSize: Design.typeScale.bodyMedium
            echoMode: inputRoot.echoMode
            selectByMouse: true
            onEditingFinished: inputRoot.editingFinished()
            Layout.alignment: Qt.AlignVCenter

            Typography {
                theme: inputRoot.theme
                text: inputRoot.placeholder
                font.pixelSize: Design.typeScale.bodyMedium
                colorRole: "outline"
                visible: !textInput.text && !textInput.activeFocus
                anchors.verticalCenter: parent.verticalCenter
            }

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    inputRoot.escapePressed();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Down) {
                    inputRoot.downPressed();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Up) {
                    inputRoot.upPressed();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Left && (!textInput.text || textInput.cursorPosition === 0)) {
                    inputRoot.leftPressed();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Right && (!textInput.text || textInput.cursorPosition === textInput.text.length)) {
                    inputRoot.rightPressed();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    inputRoot.returnPressed();
                    event.accepted = true;
                }
            }
        }

        Rectangle {
            id: clearBtn
            width: 22
            height: 22
            radius: height / 2
            color: clearMouse.containsMouse ? inputRoot.theme.getColor("surface") : "transparent"
            visible: inputRoot.clearButtonEnabled && textInput.text.length > 0
            Layout.alignment: Qt.AlignVCenter

            Behavior on color { ColorAnimation { duration: Design.motion.instant } }

            IconImage {
                anchors.centerIn: parent
                width: 12
                height: 12
                source: inputRoot.resolveIcon("actions/dismiss.svg")
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: clearMouse.containsMouse ? inputRoot.theme.getColor("primary") : inputRoot.theme.getColor("outline")
                }
            }

            ActionArea {
                id: clearMouse
                label: "Clear text"
                anchors.fill: parent
                onActivated: {
                    textInput.text = "";
                    textInput.forceActiveFocus();
                }
            }
        }
    }
}
