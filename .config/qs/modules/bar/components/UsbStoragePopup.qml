import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../../components/containers"
import "../../../components/ui" as UI
import "../../../design"

LayerWindow {
    id: usbPopup
    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || popupCard.opacity > 0.01

    property var theme: UiDefaults.theme
    property var usbStorageService: null
    property real targetX: -1

    readonly property bool bottomBar: Tokens.preferences?.barPosition === "bottom"
    readonly property int currentBarHeight: Tokens.preferences?.barHeight ?? Tokens.bar.height
    readonly property int hyprGap: Tokens.space.sm
    readonly property int safeWidth: width > 0 ? width : (screen ? screen.width : 1920)
    readonly property int safeHeight: height > 0 ? height : (screen ? screen.height : 1080)
    readonly property int popupWidth: Math.min(Tokens.panel.usbWidth, safeWidth - 2 * hyprGap)
    readonly property int maxPopupHeight: Math.max(Tokens.panel.usbMin, safeHeight - currentBarHeight - 3 * hyprGap)
    readonly property int calculatedX: {
        var desired = targetX > 0 ? (targetX - popupWidth / 2) : (safeWidth - popupWidth - hyprGap)
        return Math.max(hyprGap, Math.min(safeWidth - popupWidth - hyprGap, desired))
    }
    readonly property int popupTopY: bottomBar ? Math.max(hyprGap, safeHeight - currentBarHeight - hyprGap - popupCard.height) : currentBarHeight + hyprGap

    onActiveChanged: {
        if (active && usbStorageService)
            usbStorageService.refresh()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: usbPopup.active = false
    }

    Rectangle {
        id: popupCard
        Keys.onEscapePressed: usbPopup.active = false
        x: usbPopup.calculatedX
        anchors.top: usbPopup.bottomBar ? undefined : parent.top
        anchors.topMargin: usbPopup.bottomBar ? 0 : (usbPopup.currentBarHeight + usbPopup.hyprGap)
        anchors.bottom: usbPopup.bottomBar ? parent.bottom : undefined
        anchors.bottomMargin: usbPopup.bottomBar ? (usbPopup.currentBarHeight + usbPopup.hyprGap) : 0
        width: usbPopup.popupWidth
        height: Math.min(usbPopup.maxPopupHeight, contentCol.implicitHeight + Tokens.space.inset * 2)
        radius: Tokens.radius.panel
        color: usbPopup.theme.getColor("surface")
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(usbPopup.theme.getColor("outlineVariant"), 0.35)
        clip: true
        opacity: usbPopup.active ? 1.0 : 0.0
        scale: usbPopup.active ? 1.0 : 0.96
        transformOrigin: usbPopup.bottomBar ? Item.Bottom : Item.Top

        transform: Translate {
            y: usbPopup.active ? 0 : (usbPopup.bottomBar ? 12 : -12)
            Behavior on y {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.emphasized
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.fast
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.emphasized
            }
        }

        layer.enabled: Tokens.shadowsEnabled && usbPopup.visible
        layer.effect: MultiEffect {
            shadowEnabled: usbPopup.active
            shadowColor: Tokens.popupShadow
            shadowBlur: 0.9
            shadowVerticalOffset: Tokens.space.tight
        }

        ColumnLayout {
            id: contentCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Tokens.space.inset
            spacing: Tokens.space.md

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.space.sm

                UI.Icon {
                    size: Tokens.icon.md
                    icon: "system/swap.svg"
                    color: usbPopup.theme.getColor("primary")
                }

                UI.Typography {
                    Layout.fillWidth: true
                    theme: usbPopup.theme
                    text: "Removable Storage"
                    variant: "titleSmall"
                    colorRole: "onSurface"
                }

                UI.IconButton {
                    theme: usbPopup.theme
                    icon: "system/arrow-clockwise-filled.svg"
                    accessibleName: "Refresh storage devices"
                    buttonSize: Tokens.control.button
                    iconSize: Tokens.icon.sm
                    onClicked: if (usbPopup.usbStorageService)
                        usbPopup.usbStorageService.refresh()
                }
            }

            Rectangle {
                visible: Boolean(usbPopup.usbStorageService && usbPopup.usbStorageService.lastError !== "")
                Layout.fillWidth: true
                implicitHeight: errText.implicitHeight + Tokens.space.sm * 2
                radius: Tokens.radius.control
                color: Qt.alpha(usbPopup.theme.getColor("errorContainer"), 0.85)

                UI.Typography {
                    id: errText
                    anchors.fill: parent
                    anchors.margins: Tokens.space.sm
                    theme: usbPopup.theme
                    text: usbPopup.usbStorageService ? usbPopup.usbStorageService.lastError : ""
                    variant: "bodySmall"
                    color: usbPopup.theme.getColor("onErrorContainer")
                    wrapMode: Text.WordWrap
                }
            }

            UI.EmptyState {
                visible: !usbPopup.usbStorageService || usbPopup.usbStorageService.driveCount === 0
                Layout.fillWidth: true
                Layout.preferredHeight: Tokens.panel.usbEmpty
                theme: usbPopup.theme
                icon: "system/swap.svg"
                title: "No removable drives"
                subtitle: "Insert a USB drive to mount or safely remove it"
            }

            Flickable {
                visible: Boolean(usbPopup.usbStorageService && usbPopup.usbStorageService.driveCount > 0)
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(Tokens.panel.usbLimit, drivesCol.implicitHeight)
                contentHeight: drivesCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: drivesCol
                    width: parent.width
                    spacing: Tokens.space.sm

                    Repeater {
                        model: usbPopup.usbStorageService ? usbPopup.usbStorageService.drives : []

                        delegate: Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: driveInner.implicitHeight + Tokens.space.md * 2
                            radius: Tokens.radius.card
                            color: Qt.alpha(usbPopup.theme.getColor("surfaceVariant"), 0.45)
                            border.width: Tokens.space.hairline
                            border.color: Qt.alpha(usbPopup.theme.getColor("outlineVariant"), 0.25)

                            ColumnLayout {
                                id: driveInner
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: Tokens.space.md
                                spacing: Tokens.space.sm

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Tokens.space.sm

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: Tokens.space.micro

                                        UI.Typography {
                                            Layout.fillWidth: true
                                            theme: usbPopup.theme
                                            text: modelData.model
                                            variant: "labelMedium"
                                            font.bold: true
                                            colorRole: "onSurface"
                                            elide: Text.ElideRight
                                        }

                                        UI.Typography {
                                            theme: usbPopup.theme
                                            text: modelData.sizeLabel + " · " + String(modelData.tran || "usb").toUpperCase()
                                            variant: "bodySmall"
                                            colorRole: "onSurfaceVariant"
                                        }
                                    }

                                    UI.Button {
                                        theme: usbPopup.theme
                                        text: "Eject"
                                        enabled: modelData.canPowerOff && !(usbPopup.usbStorageService && usbPopup.usbStorageService.busy)
                                        opacity: enabled ? 1.0 : Tokens.disabledOpacity
                                        onClicked: usbPopup.usbStorageService.ejectDrive(modelData.diskPath)
                                    }
                                }

                                Repeater {
                                    model: modelData.partitions

                                    delegate: RowLayout {
                                        Layout.fillWidth: true
                                        spacing: Tokens.space.sm

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: Tokens.space.hairline

                                            UI.Typography {
                                                Layout.fillWidth: true
                                                theme: usbPopup.theme
                                                text: modelData.label + " (" + modelData.sizeLabel + ")"
                                                variant: "bodySmall"
                                                font.weight: Font.Medium
                                                colorRole: "onSurface"
                                                elide: Text.ElideRight
                                            }

                                            UI.Typography {
                                                Layout.fillWidth: true
                                                theme: usbPopup.theme
                                                text: modelData.mounted ? ("Mounted: " + modelData.mountpoint) : "Not mounted"
                                                variant: "bodySmall"
                                                colorRole: "onSurfaceVariant"
                                                elide: Text.ElideMiddle
                                            }
                                        }

                                        UI.Button {
                                            visible: modelData.mounted
                                            theme: usbPopup.theme
                                            text: "Open"
                                            onClicked: {
                                                usbPopup.usbStorageService.openMountpoint(modelData.mountpoint)
                                                usbPopup.active = false
                                            }
                                        }

                                        UI.Button {
                                            theme: usbPopup.theme
                                            active: !modelData.mounted
                                            text: (usbPopup.usbStorageService && usbPopup.usbStorageService.busy && usbPopup.usbStorageService.busyTarget === modelData.path) ? "..." : (modelData.mounted ? "Unmount" : "Mount")
                                            enabled: !(usbPopup.usbStorageService && usbPopup.usbStorageService.busy)
                                            onClicked: {
                                                if (modelData.mounted) {
                                                    usbPopup.usbStorageService.unmountPartition(modelData.path)
                                                } else {
                                                    usbPopup.usbStorageService.mountPartition(modelData.path)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
