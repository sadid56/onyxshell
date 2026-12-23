import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

Rectangle {
    id: switchRow
    opacity: enabled ? 1 : Tokens.disabledOpacity
    Layout.fillWidth: true
    implicitHeight: subtitle !== "" ? Tokens.control.switchWithSubtitle : Tokens.control.switchRow
    radius: Tokens.radius.md
    color: rowMouse.containsMouse
        ? Qt.alpha(theme.getColor("surfaceVariant"), 0.45)
        : "transparent"

    property var theme: UiDefaults.theme
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool checked: false

    signal toggled(bool value)

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.space.md
        anchors.rightMargin: Tokens.space.md
        spacing: Tokens.space.md

        UI.Icon {
            visible: switchRow.icon !== ""
            size: Tokens.icon.md
            icon: switchRow.icon
            color: switchRow.checked
                ? switchRow.theme.getColor("primary")
                : switchRow.theme.getColor("onSurfaceVariant")
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: Tokens.space.hairline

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
                font.pixelSize: Tokens.typeScale.bodySmall
                colorRole: "onSurfaceVariant"
                elide: Text.ElideRight
            }
        }

        UI.SwitchIndicator {
            Layout.alignment: Qt.AlignVCenter
            theme: switchRow.theme
            checked: switchRow.checked
        }
    }

    UI.ActionArea {
        id: rowMouse
        label: switchRow.title
        Accessible.role: Accessible.CheckBox
        Accessible.checked: switchRow.checked
        Accessible.description: switchRow.subtitle
        anchors.fill: parent
        onActivated: switchRow.toggled(!switchRow.checked)
    }
}
