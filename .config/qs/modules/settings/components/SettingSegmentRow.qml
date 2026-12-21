import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: segRow
    opacity: enabled ? 1 : Design.disabledOpacity
    Layout.fillWidth: true
    spacing: Design.space.sm

    property var theme: rootTheme
    property string icon: ""
    property string title: ""
    property var options: [] // [{ label: "1.0x", value: 1.0 }, ...]
    property var currentValue: null

    signal selected(var value)

    RowLayout {
        Layout.fillWidth: true
        spacing: Design.space.sm

        UI.Icon {
            visible: segRow.icon !== ""
            size: Design.icon.md
            icon: segRow.icon
            color: segRow.theme.getColor("onSurfaceVariant")
        }

        UI.Typography {
            Layout.fillWidth: true
            theme: segRow.theme
            text: segRow.title
            variant: "labelMedium"
            colorRole: "onSurfaceVariant"
        }
    }

    // Connected Material 3 pill group
    RowLayout {
        Layout.fillWidth: true
        spacing: Design.space.xs

        Repeater {
            model: segRow.options

            delegate: Rectangle {
                id: chip
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                readonly property bool isSelected: String(modelData.value) === String(segRow.currentValue)
                readonly property bool isFirst: index === 0
                readonly property bool isLast: index === segRow.options.length - 1
                radius: isSelected ? height / 2 : Design.radius.sm
                color: isSelected
                    ? segRow.theme.getColor("primary")
                    : (chipMouse.containsMouse
                        ? Qt.alpha(segRow.theme.getColor("surfaceVariant"), 0.95)
                        : Qt.alpha(segRow.theme.getColor("surfaceVariant"), 0.55))

                Behavior on color { ColorAnimation { duration: Design.motion.fast } }
                Behavior on radius { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }

                UI.Typography {
                    anchors.centerIn: parent
                    width: Math.max(0, parent.width - 2 * Design.space.xs)
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    theme: segRow.theme
                    text: modelData.label
                    variant: "labelMedium"
                    font.bold: chip.isSelected
                    color: chip.isSelected
                        ? segRow.theme.getColor("onPrimary")
                        : segRow.theme.getColor("onSurface")
                }

                UI.ActionArea {
                    id: chipMouse
                    label: modelData.label
                    Accessible.role: Accessible.RadioButton
                    Accessible.checked: chip.isSelected
                    highlight: chip.isSelected ? segRow.theme.getColor("onPrimary") : segRow.theme.getColor("primary")
                    anchors.fill: parent
                    onActivated: segRow.selected(modelData.value)
                }
            }
        }
    }
}
