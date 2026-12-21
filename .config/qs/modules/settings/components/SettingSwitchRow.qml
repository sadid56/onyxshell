import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI

Rectangle {
    id: switchRow
    Layout.fillWidth: true
    implicitHeight: subtitle !== "" ? 46 : 38
    radius: 12
    color: rowMouse.containsMouse
        ? Qt.alpha(theme.getColor("surfaceVariant"), 0.45)
        : "transparent"

    property var theme: rootTheme
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool checked: false

    signal toggled(bool value)

    Behavior on color { ColorAnimation { duration: 120 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        spacing: 10

        UI.Icon {
            visible: switchRow.icon !== ""
            size: 16
            icon: switchRow.icon
            color: switchRow.checked
                ? switchRow.theme.getColor("primary")
                : switchRow.theme.getColor("onSurfaceVariant")
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 1

            UI.Typography {
                Layout.fillWidth: true
                theme: switchRow.theme
                text: switchRow.title
                variant: "bodyMedium"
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

        // Material 3 Expressive pill switch
        Rectangle {
            id: track
            Layout.preferredWidth: 44
            Layout.preferredHeight: 24
            Layout.alignment: Qt.AlignVCenter
            radius: 12
            color: switchRow.checked
                ? switchRow.theme.getColor("primary")
                : "transparent"
            border.width: switchRow.checked ? 0 : 1.5
            border.color: Qt.alpha(switchRow.theme.getColor("outline"), 0.75)

            Behavior on color { ColorAnimation { duration: 150 } }

            Rectangle {
                id: thumb
                width: switchRow.checked ? 18 : 14
                height: width
                radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                x: switchRow.checked ? (parent.width - width - 3) : 5
                color: switchRow.checked
                    ? switchRow.theme.getColor("onPrimary")
                    : switchRow.theme.getColor("outline")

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
