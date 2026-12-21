import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI

Item {
    id: stepperRow
    Layout.fillWidth: true
    implicitHeight: 40

    property var theme: rootTheme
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
        spacing: 10

        UI.Icon {
            visible: stepperRow.icon !== ""
            size: 16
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
            Layout.preferredHeight: 30
            implicitWidth: stepContent.implicitWidth + 10
            radius: 15
            color: Qt.alpha(stepperRow.theme.getColor("surfaceVariant"), 0.65)

            RowLayout {
                id: stepContent
                anchors.centerIn: parent
                spacing: 4

                Rectangle {
                    width: 24
                    height: 24
                    radius: 12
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

                    MouseArea {
                        id: minusMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var next = Math.max(stepperRow.min, stepperRow.value - stepperRow.step);
                            if (next !== stepperRow.value) stepperRow.changed(next);
                        }
                    }
                }

                UI.Typography {
                    Layout.minimumWidth: 38
                    horizontalAlignment: Text.AlignHCenter
                    theme: stepperRow.theme
                    text: stepperRow.value + stepperRow.suffix
                    variant: "labelMedium"
                    font.bold: true
                    colorRole: "onSurface"
                }

                Rectangle {
                    width: 24
                    height: 24
                    radius: 12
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

                    MouseArea {
                        id: plusMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var next = Math.min(stepperRow.max, stepperRow.value + stepperRow.step);
                            if (next !== stepperRow.value) stepperRow.changed(next);
                        }
                    }
                }
            }
        }
    }
}
