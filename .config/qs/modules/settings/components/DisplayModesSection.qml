import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: displayModesRoot
    Layout.fillWidth: true
    spacing: Design.space.sm

    property var theme: rootTheme
    property var displayService: root?.displayService ?? null

    onVisibleChanged: {
        if (visible && displayService) displayService.refresh();
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Design.space.sm

        UI.Typography {
            Layout.fillWidth: true
            theme: displayModesRoot.theme
            text: "Refresh Rate (Per Monitor)"
            variant: "labelLarge"
            font.bold: true
            colorRole: "onSurface"
        }

        UI.IconButton {
            theme: displayModesRoot.theme
            icon: "system/arrow-clockwise-filled.svg"
            accessibleName: "Refresh monitors"
            buttonSize: 28
            iconSize: Design.icon.sm
            onClicked: if (displayModesRoot.displayService) displayModesRoot.displayService.refresh()
        }
    }

    Rectangle {
        visible: Boolean(displayModesRoot.displayService && displayModesRoot.displayService.awaitingConfirmation)
        Layout.fillWidth: true
        implicitHeight: confirmCol.implicitHeight + Design.space.md * 2
        radius: Design.radius.card
        color: Qt.alpha(displayModesRoot.theme.getColor("primaryContainer"), 0.85)
        border.width: 1
        border.color: displayModesRoot.theme.getColor("primary")

        ColumnLayout {
            id: confirmCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Design.space.md
            spacing: Design.space.sm

            UI.Typography {
                Layout.fillWidth: true
                theme: displayModesRoot.theme
                text: displayModesRoot.displayService
                    ? ("Keep " + displayModesRoot.displayService.pendingMode + " on " + displayModesRoot.displayService.pendingOutput + "? Reverting in " + displayModesRoot.displayService.remainingSeconds + "s.")
                    : ""
                variant: "labelMedium"
                font.bold: true
                color: displayModesRoot.theme.getColor("onPrimaryContainer")
                wrapMode: Text.WordWrap
            }

            RowLayout {
                spacing: Design.space.sm

                UI.Button {
                    theme: displayModesRoot.theme
                    active: true
                    text: "Keep Changes"
                    onClicked: displayModesRoot.displayService.confirmChange()
                }

                UI.Button {
                    theme: displayModesRoot.theme
                    text: "Revert Now"
                    onClicked: displayModesRoot.displayService.revertChange()
                }
            }
        }
    }

    UI.Typography {
        visible: Boolean(displayModesRoot.displayService && displayModesRoot.displayService.lastError !== "")
        Layout.fillWidth: true
        theme: displayModesRoot.theme
        text: displayModesRoot.displayService ? displayModesRoot.displayService.lastError : ""
        variant: "bodySmall"
        color: displayModesRoot.theme.getColor("error")
        wrapMode: Text.WordWrap
    }

    Repeater {
        model: displayModesRoot.displayService ? displayModesRoot.displayService.monitors : []

        delegate: Rectangle {
            id: monCard
            readonly property var monitorData: modelData
            Layout.fillWidth: true
            implicitHeight: monCol.implicitHeight + Design.space.md * 2
            radius: Design.radius.card
            color: Qt.alpha(displayModesRoot.theme.getColor("surfaceVariant"), 0.4)

            ColumnLayout {
                id: monCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Design.space.md
                spacing: Design.space.sm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Design.space.sm

                    UI.Typography {
                        Layout.fillWidth: true
                        theme: displayModesRoot.theme
                        text: modelData.name + " · " + modelData.width + "×" + modelData.height
                        variant: "labelMedium"
                        font.bold: true
                        colorRole: "onSurface"
                    }

                    UI.Typography {
                        theme: displayModesRoot.theme
                        text: modelData.refreshRate.toFixed(2) + " Hz"
                        variant: "bodySmall"
                        color: displayModesRoot.theme.getColor("primary")
                    }
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: Design.space.xs

                    Repeater {
                        model: modelData.modes

                        delegate: Rectangle {
                            readonly property bool isCurrent: modelData.mode === monCard.monitorData.currentMode
                            implicitWidth: rateLabel.implicitWidth + 18
                            height: 28
                            radius: Design.radius.control
                            color: isCurrent
                                ? displayModesRoot.theme.getColor("primary")
                                : (rateArea.containsMouse
                                    ? Qt.alpha(displayModesRoot.theme.getColor("surfaceVariant"), 0.9)
                                    : Qt.alpha(displayModesRoot.theme.getColor("surface"), 0.7))

                            UI.Typography {
                                id: rateLabel
                                anchors.centerIn: parent
                                theme: displayModesRoot.theme
                                text: modelData.label
                                variant: "labelSmall"
                                font.bold: parent.isCurrent
                                color: parent.isCurrent
                                    ? displayModesRoot.theme.getColor("onPrimary")
                                    : displayModesRoot.theme.getColor("onSurface")
                            }

                            UI.ActionArea {
                                id: rateArea
                                anchors.fill: parent
                                label: "Switch " + monCard.monitorData.name + " to " + modelData.label
                                enabled: !parent.isCurrent && !(displayModesRoot.displayService && displayModesRoot.displayService.awaitingConfirmation)
                                onActivated: displayModesRoot.displayService.applyRefreshRate(monCard.monitorData.name, modelData.mode)
                            }
                        }
                    }
                }
            }
        }
    }
}
