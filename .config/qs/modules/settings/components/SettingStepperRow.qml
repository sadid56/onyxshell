import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: stepperRow
    opacity: enabled ? 1 : Tokens.disabledOpacity
    Layout.fillWidth: true
    implicitHeight: Tokens.control.input

    property var theme: UiDefaults.theme
    property string icon: ""
    property string title: ""
    property string suffix: ""
    property int value: 0
    property int min: 0
    property int max: 100
    property int step: 1

    signal changed(int value)

    RowLayout {
        anchors.fill: parent
        spacing: Tokens.space.compact

        UI.Icon {
            visible: stepperRow.icon !== ""
            size: Tokens.icon.md
            icon: stepperRow.icon
            color: stepperRow.theme.getColor("onSurfaceVariant")
            Layout.alignment: Qt.AlignVCenter
        }

        UI.Typography {
            Layout.fillWidth: true
            theme: stepperRow.theme
            text: stepperRow.title
            variant: "bodyMedium"
            colorRole: "onSurface"
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
        }

        // Compact M3 stepper pill (- 107 +)
        Rectangle {
            Layout.preferredHeight: Tokens.control.chip
            implicitWidth: stepContent.implicitWidth + Tokens.space.compact
            radius: height / 2
            color: Qt.alpha(stepperRow.theme.getColor("surfaceVariant"), 0.65)

            RowLayout {
                id: stepContent
                anchors.centerIn: parent
                spacing: Tokens.space.xs

                Rectangle {
                    width: Tokens.control.small
                    height: Tokens.control.small
                    radius: height / 2
                    opacity: minusMouse.enabled ? 1 : Tokens.disabledOpacity
                    color: minusMouse.containsMouse
                        ? Qt.alpha(stepperRow.theme.getColor("primary"), 0.22)
                        : "transparent"

                    UI.Typography {
                        anchors.centerIn: parent
                        theme: stepperRow.theme
                        text: "−"
                        variant: "labelLarge"
                        font.bold: true
                        colorRole: "onSurface"
                    }

                    UI.ActionArea {
                        id: minusMouse
                        label: "Decrease " + stepperRow.title
                        enabled: stepperRow.value > stepperRow.min
                        Accessible.description: stepperRow.value + stepperRow.suffix
                        anchors.fill: parent
                        onActivated: {
                            var next = Math.max(stepperRow.min, stepperRow.value - stepperRow.step);
                            if (next !== stepperRow.value) stepperRow.changed(next);
                        }
                    }
                }

                UI.Typography {
                    Layout.minimumWidth: Tokens.control.stepperValue
                    horizontalAlignment: Text.AlignHCenter
                    theme: stepperRow.theme
                    text: stepperRow.value + stepperRow.suffix
                    variant: "labelMedium"
                    font.bold: true
                    colorRole: "onSurface"
                }

                Rectangle {
                    width: Tokens.control.small
                    height: Tokens.control.small
                    radius: height / 2
                    opacity: plusMouse.enabled ? 1 : Tokens.disabledOpacity
                    color: plusMouse.containsMouse
                        ? Qt.alpha(stepperRow.theme.getColor("primary"), 0.22)
                        : "transparent"

                    UI.Typography {
                        anchors.centerIn: parent
                        theme: stepperRow.theme
                        text: "+"
                        variant: "labelLarge"
                        font.bold: true
                        colorRole: "onSurface"
                    }

                    UI.ActionArea {
                        id: plusMouse
                        label: "Increase " + stepperRow.title
                        enabled: stepperRow.value < stepperRow.max
                        Accessible.description: stepperRow.value + stepperRow.suffix
                        anchors.fill: parent
                        onActivated: {
                            var next = Math.min(stepperRow.max, stepperRow.value + stepperRow.step);
                            if (next !== stepperRow.value) stepperRow.changed(next);
                        }
                    }
                }
            }
        }
    }
}
