import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: displayModesRoot
    Layout.fillWidth: true
    z: 20
    spacing: Tokens.space.sm

    property var theme: UiDefaults.theme
    property var displayService: null

    onVisibleChanged: {
        if (visible && displayService)
            displayService.refresh()
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.bottomMargin: Tokens.space.micro
        spacing: Tokens.space.sm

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
            buttonSize: Tokens.control.button
            iconSize: Tokens.icon.sm
            onClicked: if (displayModesRoot.displayService)
                displayModesRoot.displayService.refresh()
        }
    }

    Rectangle {
        visible: Boolean(displayModesRoot.displayService && displayModesRoot.displayService.awaitingConfirmation)
        Layout.fillWidth: true
        implicitHeight: confirmCol.implicitHeight + Tokens.space.md * 2
        radius: Tokens.radius.card
        color: Qt.alpha(displayModesRoot.theme.getColor("primaryContainer"), 0.85)
        border.width: Tokens.space.hairline
        border.color: displayModesRoot.theme.getColor("primary")

        ColumnLayout {
            id: confirmCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Tokens.space.md
            spacing: Tokens.space.sm

            UI.Typography {
                Layout.fillWidth: true
                theme: displayModesRoot.theme
                text: displayModesRoot.displayService ? ("Keep " + displayModesRoot.displayService.pendingMode + " on " + displayModesRoot.displayService.pendingOutput + "? Reverting in " + displayModesRoot.displayService.remainingSeconds + "s.") : ""
                variant: "labelMedium"
                font.bold: true
                color: displayModesRoot.theme.getColor("onPrimaryContainer")
                wrapMode: Text.WordWrap
            }

            RowLayout {
                spacing: Tokens.space.sm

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
            implicitHeight: monRow.implicitHeight + Tokens.space.md * 2
            z: rateDropdown.expanded ? 50 : 0
            clip: false
            radius: Tokens.radius.card
            color: Qt.alpha(displayModesRoot.theme.getColor("surfaceVariant"), 0.4)

            RowLayout {
                id: monRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Tokens.space.md
                anchors.rightMargin: Tokens.space.md
                spacing: Tokens.space.md

                UI.Typography {
                    Layout.fillWidth: true
                    theme: displayModesRoot.theme
                    text: modelData.name + " · " + modelData.width + "×" + modelData.height
                    variant: "labelMedium"
                    font.bold: true
                    colorRole: "onSurface"
                    elide: Text.ElideRight
                    Layout.alignment: Qt.AlignVCenter
                }

                UI.Dropdown {
                    id: rateDropdown
                    Layout.preferredWidth: Tokens.settings.displayAction
                    Layout.fillWidth: false
                    Layout.alignment: Qt.AlignVCenter
                    theme: displayModesRoot.theme
                    accessibleName: "Refresh rate for " + monCard.monitorData.name
                    placeholder: "Refresh rate"
                    enabled: !(displayModesRoot.displayService && displayModesRoot.displayService.awaitingConfirmation)
                    currentValue: monCard.monitorData.currentMode
                    options: (monCard.monitorData.modes || []).map(m => ({
                                label: m.label,
                                value: m.mode
                            }))
                    onSelected: val => displayModesRoot.displayService.applyRefreshRate(monCard.monitorData.name, val)
                }
            }
        }
    }
}
