import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI

Rectangle {
    id: switchRow
    Layout.fillWidth: true
    implicitHeight: subtitle !== "" ? 58 : 48
    radius: 14
    color: rowMouse.containsMouse
        ? (theme ? Qt.alpha(theme.getColor("surfaceVariant"), 0.72) : "#383232")
        : (theme ? Qt.alpha(theme.getColor("surfaceVariant"), 0.45) : "#2a2525")
    border.width: 1
    border.color: theme ? Qt.alpha(theme.getColor("outlineVariant"), 0.25) : "#403838"

    property var theme
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool checked: false

    signal toggled(bool value)

    Behavior on color { ColorAnimation { duration: 120 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 12

        UI.Icon {
            visible: switchRow.icon !== ""
            size: 18
            icon: switchRow.icon
            color: switchRow.checked
                ? (switchRow.theme ? switchRow.theme.getColor("primary") : "#ffb3b4")
                : (switchRow.theme ? switchRow.theme.getColor("onSurfaceVariant") : "#c8c5cc")
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            UI.Typography {
                Layout.fillWidth: true
                theme: switchRow.theme
                text: switchRow.title
                variant: "bodyMedium"
                font.bold: true
                colorRole: "onSurface"
                elide: Text.ElideRight
            }

            UI.Typography {
                Layout.fillWidth: true
                visible: switchRow.subtitle !== ""
                theme: switchRow.theme
                text: switchRow.subtitle
                variant: "bodySmall"
                font.pixelSize: 11
                colorRole: "onSurfaceVariant"
                elide: Text.ElideRight
            }
        }

        // Material 3 pill switch
        Rectangle {
            id: track
            Layout.preferredWidth: 46
            Layout.preferredHeight: 26
            Layout.alignment: Qt.AlignVCenter
            radius: 13
            color: switchRow.checked
                ? (switchRow.theme ? switchRow.theme.getColor("primary") : "#ffb3b4")
                : (switchRow.theme ? Qt.alpha(switchRow.theme.getColor("outlineVariant"), 0.6) : "#46464c")
            border.width: switchRow.checked ? 0 : 1
            border.color: switchRow.theme ? Qt.alpha(switchRow.theme.getColor("outline"), 0.6) : "#777777"

            Behavior on color { ColorAnimation { duration: 150 } }

            Rectangle {
                id: thumb
                width: switchRow.checked ? 20 : 16
                height: width
                radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                x: switchRow.checked ? (parent.width - width - 3) : 5
                color: switchRow.checked
                    ? (switchRow.theme ? switchRow.theme.getColor("onPrimary") : "#1b1111")
                    : (switchRow.theme ? switchRow.theme.getColor("onSurfaceVariant") : "#c8c5cc")

                Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 150 } }
            }
        }
    }

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: switchRow.toggled(!switchRow.checked)
    }
}
