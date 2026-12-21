import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

Rectangle {
    id: switchRow
    opacity: enabled ? 1 : Design.disabledOpacity
    Layout.fillWidth: true
    implicitHeight: subtitle !== "" ? 46 : 38
    radius: Design.radius.md
    color: rowMouse.containsMouse
        ? Qt.alpha(theme.getColor("surfaceVariant"), 0.45)
        : "transparent"

    property var theme: rootTheme
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool checked: false

    signal toggled(bool value)

    Behavior on color { ColorAnimation { duration: Design.motion.instant } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Design.space.tight
        anchors.rightMargin: Design.space.tight
        spacing: Design.space.compact

        UI.Icon {
            visible: switchRow.icon !== ""
            size: Design.icon.md
            icon: switchRow.icon
            color: switchRow.checked
                ? switchRow.theme.getColor("primary")
                : switchRow.theme.getColor("onSurfaceVariant")
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: Design.space.hairline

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
                font.pixelSize: Design.typeScale.bodySmall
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
            radius: height / 2
            color: switchRow.checked
                ? switchRow.theme.getColor("primary")
                : "transparent"
            border.width: switchRow.checked ? 0 : 1.5
            border.color: Qt.alpha(switchRow.theme.getColor("outline"), 0.75)

            Behavior on color { ColorAnimation { duration: Design.motion.fast } }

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

                Behavior on x { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
                Behavior on width { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
                Behavior on color { ColorAnimation { duration: Design.motion.fast } }
            }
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
