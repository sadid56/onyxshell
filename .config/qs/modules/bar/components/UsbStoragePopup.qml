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

    property var theme: rootTheme
    property var usbStorageService: root?.usbStorageService ?? null
    property real targetX: -1

    readonly property bool bottomBar: root?.settingsService?.barPosition === "bottom"
    readonly property int currentBarHeight: root?.settingsService?.barHeight ?? 40
    readonly property int hyprGap: 8
    readonly property int safeWidth: width > 0 ? width : (screen ? screen.width : 1920)
    readonly property int safeHeight: height > 0 ? height : (screen ? screen.height : 1080)
    readonly property int popupWidth: Math.min(360, safeWidth - 2 * hyprGap)
    readonly property int maxPopupHeight: Math.max(220, safeHeight - currentBarHeight - 3 * hyprGap)
    readonly property int calculatedX: {
        var desired = targetX > 0 ? (targetX - popupWidth / 2) : (safeWidth - popupWidth - hyprGap);
        return Math.max(hyprGap, Math.min(safeWidth - popupWidth - hyprGap, desired));
    }
    readonly property int popupTopY: bottomBar
        ? Math.max(hyprGap, safeHeight - currentBarHeight - hyprGap - popupCard.height)
        : currentBarHeight + hyprGap

    onActiveChanged: {
        if (active && usbStorageService) usbStorageService.refresh();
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
        height: Math.min(usbPopup.maxPopupHeight, contentCol.implicitHeight + Design.space.inset * 2)
        radius: Design.radius.panel
        color: usbPopup.theme.getColor("surface")
        border.width: 1
        border.color: Qt.alpha(usbPopup.theme.getColor("outlineVariant"), 0.35)
        clip: true
        opacity: usbPopup.active ? 1.0 : 0.0
        scale: usbPopup.active ? 1.0 : 0.96
        transformOrigin: usbPopup.bottomBar ? Item.Bottom : Item.Top

        transform: Translate {
            y: usbPopup.active ? 0 : (usbPopup.bottomBar ? 12 : -12)
            Behavior on y { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }
        }

        Behavior on opacity { NumberAnimation { duration: Design.motion.fast } }
        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }

        layer.enabled: Design.shadowsEnabled && usbPopup.visible
        layer.effect: MultiEffect {
            shadowEnabled: usbPopup.active
            shadowColor: "#60000000"
            shadowBlur: 0.9
            shadowVerticalOffset: 6
        }

        ColumnLayout {
            id: contentCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Design.space.inset
            spacing: Design.space.md

            RowLayout {
                Layout.fillWidth: true
                spacing: Design.space.sm

                UI.Icon {
                    size: Design.icon.md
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
                    buttonSize: 28
                    iconSize: Design.icon.sm
                    onClicked: if (usbPopup.usbStorageService) usbPopup.usbStorageService.refresh()
                }
            }

            Rectangle {
                visible: Boolean(usbPopup.usbStorageService && usbPopup.usbStorageService.lastError !== "")
                Layout.fillWidth: true
                implicitHeight: errText.implicitHeight + Design.space.sm * 2
                radius: Design.radius.control
                color: Qt.alpha(usbPopup.theme.getColor("errorContainer"), 0.85)

                UI.Typography {
                    id: errText
                    anchors.fill: parent
                    anchors.margins: Design.space.sm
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
                Layout.preferredHeight: 96
                theme: usbPopup.theme
                icon: "system/swap.svg"
                title: "No removable drives"
                subtitle: "Insert a USB drive to mount or safely remove it"
            }

            Flickable {
                visible: Boolean(usbPopup.usbStorageService && usbPopup.usbStorageService.driveCount > 0)
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(340, drivesCol.implicitHeight)
                contentHeight: drivesCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: drivesCol
                    width: parent.width
                    spacing: Design.space.sm

                    Repeater {
                        model: usbPopup.usbStorageService ? usbPopup.usbStorageService.drives : []

                        delegate: Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: driveInner.implicitHeight + Design.space.md * 2
                            radius: Design.radius.card
                            color: Qt.alpha(usbPopup.theme.getColor("surfaceVariant"), 0.45)
                            border.width: 1
                            border.color: Qt.alpha(usbPopup.theme.getColor("outlineVariant"), 0.25)

                            ColumnLayout {
                                id: driveInner
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: Design.space.md
                                spacing: Design.space.sm

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Design.space.sm

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2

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
                                        opacity: enabled ? 1.0 : Design.disabledOpacity
                                        onClicked: usbPopup.usbStorageService.ejectDrive(modelData.diskPath)
                                    }
                                }

                                Repeater {
                                    model: modelData.partitions

                                    delegate: RowLayout {
                                        Layout.fillWidth: true
                                        spacing: Design.space.sm

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 1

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
                                                usbPopup.usbStorageService.openMountpoint(modelData.mountpoint);
                                                usbPopup.active = false;
                                            }
                                        }

                                        UI.Button {
                                            theme: usbPopup.theme
                                            active: !modelData.mounted
                                            text: (usbPopup.usbStorageService && usbPopup.usbStorageService.busy && usbPopup.usbStorageService.busyTarget === modelData.path)
                                                ? "..."
                                                : (modelData.mounted ? "Unmount" : "Mount")
                                            enabled: !(usbPopup.usbStorageService && usbPopup.usbStorageService.busy)
                                            onClicked: {
                                                if (modelData.mounted) {
                                                    usbPopup.usbStorageService.unmountPartition(modelData.path);
                                                } else {
                                                    usbPopup.usbStorageService.mountPartition(modelData.path);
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
