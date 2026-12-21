import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../components/containers"
import "../../components/ui" as UI
import "./components"
import "../../design"

LayerWindow {
    id: settingsWindow

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || modalCard.opacity > 0.01

    property var theme: rootTheme
    property var settingsService
    property var popupManager
    property var statusBar
    property var sysStats
    property var appService
    property int activeTab: 0
    readonly property bool compact: modalCard.width < 680

    readonly property var tabs: [
        { label: "Appearance", icon: "system/palette.svg" },
        { label: "Layout", icon: "system/layout.svg" },
        { label: "Input & Display", icon: "system/monitor.svg" },
        { label: "Notifications", icon: "notifications/bell.svg" },
        { label: "Gaming & Privacy", icon: "system/zap.svg" },
        { label: "Recording", icon: "actions/crop.svg" },
        { label: "About", icon: "system/info.svg" }
    ]

    readonly property var barPosOptions: [
        { label: "Top", value: "top" },
        { label: "Bottom", value: "bottom" }
    ]

    readonly property var clockFormatOptions: [
        { label: "12-hour", value: false },
        { label: "24-hour", value: true }
    ]

    readonly property var cursorSizeOptions: [
        { label: "16px", value: 16 },
        { label: "24px", value: 24 },
        { label: "32px", value: 32 }
    ]

    readonly property var uiFontOptions: [
        { label: "Noto Sans", value: "Noto Sans" },
        { label: "Inter", value: "Inter" },
        { label: "Cantarell", value: "Cantarell" }
    ]

    readonly property var monoFontOptions: [
        { label: "JetBrainsMono", value: "JetBrainsMono Nerd Font" },
        { label: "Noto Mono", value: "Noto Sans Mono" },
        { label: "FiraCode", value: "FiraCode Nerd Font" }
    ]

    readonly property var vrrOptions: [
        { label: "Off", value: 0 },
        { label: "Always", value: 1 },
        { label: "Fullscreen", value: 2 }
    ]

    readonly property var scaleOptions: [
        { label: "1.0x", value: 1.0 },
        { label: "1.25x", value: 1.25 },
        { label: "1.5x", value: 1.5 },
        { label: "2.0x", value: 2.0 }
    ]

    onActiveTabChanged: contentFlick.contentY = 0

    onActiveChanged: {
        if (active) keyScope.forceActiveFocus();
    }

    Item {
        id: keyScope
        anchors.fill: parent
        focus: settingsWindow.active
        Keys.onEscapePressed: settingsWindow.active = false
    }

    // Dimmed backdrop
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(settingsWindow.theme.getColor("shadow"), 0.33)
        opacity: settingsWindow.active ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.standard } }

        MouseArea {
            anchors.fill: parent
            onClicked: settingsWindow.active = false
        }
    }

    Rectangle {
        id: modalCard
        Keys.onEscapePressed: settingsWindow.active = false
        anchors.centerIn: parent
        width: Math.max(1, Math.min(parent.width - 2 * Design.space.xxl, 940))
        height: Math.max(1, Math.min(parent.height - 2 * Design.space.section, 660))
        radius: Design.radius.dialog
        color: settingsWindow.theme.getColor("surface")
        border.width: 1
        border.color: Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.35)
        clip: true

        opacity: settingsWindow.active ? 1.0 : 0.0
        scale: settingsWindow.active ? 1.0 : 0.95
        Behavior on opacity { NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.standard } }
        Behavior on scale { NumberAnimation { duration: Design.motion.normal; easing.type: Easing.OutQuint } }

        layer.enabled: settingsWindow.visible
        layer.effect: MultiEffect {
            shadowEnabled: settingsWindow.active
            shadowColor: "#75000000"
            shadowBlur: 1.0
            shadowVerticalOffset: 10
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 48

                UI.Typography {
                    anchors.centerIn: parent
                    theme: settingsWindow.theme
                    text: "Settings"
                    variant: "titleMedium"
                    font.bold: true
                    colorRole: "onSurface"
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: Design.space.md
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    radius: height / 2
                    color: closeMouse.containsMouse
                        ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.85)
                        : "transparent"

                    UI.Icon {
                        anchors.centerIn: parent
                        size: Design.icon.md
                        icon: "actions/dismiss.svg"
                        color: settingsWindow.theme.getColor("onSurfaceVariant")
                    }

                    UI.ActionArea {
                        id: closeMouse
                        label: "Close settings"
                        anchors.fill: parent
                        onActivated: settingsWindow.active = false
                    }
                }
            }

            // Body: Left Navigation Rail + Inner Elevated Content Card
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: Design.space.inset
                Layout.rightMargin: Design.space.inset
                Layout.bottomMargin: Design.space.inset
                spacing: Design.space.inset

                // Left Navigation Rail
                ColumnLayout {
                    Layout.preferredWidth: settingsWindow.compact ? 52 : 210
                    Layout.minimumWidth: settingsWindow.compact ? 52 : 210
                    Layout.maximumWidth: settingsWindow.compact ? 52 : 210
                    Layout.fillWidth: false
                    Layout.fillHeight: true
                    spacing: Design.space.tight

                    Repeater {
                        model: settingsWindow.tabs

                        delegate: Rectangle {
                            id: navItem
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40
                            radius: height / 2
                            readonly property bool selected: settingsWindow.activeTab === index
                            color: selected
                                ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.95)
                                : (navMouse.containsMouse
                                    ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45)
                                    : "transparent")

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Design.space.inset
                                anchors.rightMargin: Design.space.inset
                                spacing: Design.space.md

                                UI.Icon {
                                    size: Design.icon.action
                                    icon: modelData.icon
                                    color: navItem.selected
                                        ? settingsWindow.theme.getColor("primary")
                                        : settingsWindow.theme.getColor("onSurfaceVariant")
                                }

                                UI.Typography {
                                    Layout.fillWidth: true
                                    theme: settingsWindow.theme
                                    visible: !settingsWindow.compact
                                    text: modelData.label
                                    variant: "labelLarge"
                                    font.bold: navItem.selected
                                    color: navItem.selected
                                        ? settingsWindow.theme.getColor("onSurface")
                                        : settingsWindow.theme.getColor("onSurfaceVariant")
                                    elide: Text.ElideRight
                                }
                            }

                            UI.ActionArea {
                                id: navMouse
                                label: modelData.label
                                Accessible.role: Accessible.PageTab
                                Accessible.selected: navItem.selected
                                anchors.fill: parent
                                onActivated: settingsWindow.activeTab = index
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // Reload & Reset actions side-by-side
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: false
                        Layout.preferredHeight: 36
                        Layout.minimumHeight: 36
                        Layout.maximumHeight: 36
                        spacing: Design.space.tight

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: height / 2
                            color: reloadMouse.containsMouse
                                ? Qt.alpha(settingsWindow.theme.getColor("primary"), 0.22)
                                : Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.5)

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: Design.space.xs
                                UI.Icon {
                                    size: Design.icon.sm
                                    icon: "system/arrow-clockwise-filled.svg"
                                    color: settingsWindow.theme.getColor("primary")
                                }
                                UI.Typography {
                                    theme: settingsWindow.theme
                                    visible: !settingsWindow.compact
                                    text: "Reload"
                                    variant: "labelSmall"
                                    font.bold: true
                                    colorRole: "onSurface"
                                }
                            }

                            UI.ActionArea {
                                id: reloadMouse
                                label: "Reload desktop"
                                anchors.fill: parent
                                onActivated: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/scripts/reload.sh"])
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: height / 2
                            color: resetMouse.containsMouse
                                ? Qt.alpha(settingsWindow.theme.getColor("error"), 0.22)
                                : Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.35)

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: Design.space.xs
                                UI.Icon {
                                    size: Design.icon.sm
                                    icon: "system/trash.svg"
                                    color: settingsWindow.theme.getColor("error")
                                }
                                UI.Typography {
                                    theme: settingsWindow.theme
                                    visible: !settingsWindow.compact
                                    text: "Reset"
                                    variant: "labelSmall"
                                    font.bold: true
                                    color: settingsWindow.theme.getColor("error")
                                }
                            }

                            UI.ActionArea {
                                id: resetMouse
                                label: "Reset defaults"
                                anchors.fill: parent
                                onActivated: {
                                    if (settingsWindow.popupManager && settingsWindow.popupManager.confirmationModal) {
                                        settingsWindow.active = false;
                                        settingsWindow.popupManager.confirmationModal.ask({
                                            title: "Reset Settings",
                                            message: "Restore default Appearance, Layout, Input, and Notification settings?",
                                            icon: "categories/category-settings.svg",
                                            confirmText: "Reset",
                                            cancelText: "Cancel",
                                            isDanger: true,
                                            onConfirm: () => {
                                                if (settingsWindow.settingsService) settingsWindow.settingsService.resetToDefaults();
                                            }
                                        });
                                    } else if (settingsWindow.settingsService) {
                                        settingsWindow.settingsService.resetToDefaults();
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumWidth: 0
                    radius: Design.radius.lg
                    color: Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.28)
                    clip: true

                    Flickable {
                        id: contentFlick
                        anchors.fill: parent
                        anchors.margins: settingsWindow.compact ? Design.space.md : Design.space.xl
                        contentHeight: contentColumn.implicitHeight + Design.space.xl

                        Connections {
                            target: contentFlick.Window.window

                            function onActiveFocusItemChanged() {
                                const item = contentFlick.Window.window?.activeFocusItem;
                                for (let node = item; node; node = node.parent) {
                                    if (node !== contentColumn) continue;
                                    const y = item.mapToItem(contentColumn, 0, 0).y;
                                    const bottom = y + item.height + Design.space.sm;
                                    if (y < contentFlick.contentY)
                                        contentFlick.contentY = Math.max(0, y - Design.space.sm);
                                    else if (bottom > contentFlick.contentY + contentFlick.height)
                                        contentFlick.contentY = bottom - contentFlick.height;
                                    break;
                                }
                            }
                        }
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ColumnLayout {
                            id: contentColumn
                            width: contentFlick.width
                            spacing: Design.space.xl

                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: settingsWindow.activeTab === 0
                                spacing: Design.space.xxl

                                // Section: Colors
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Design.space.md

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.bottomMargin: Design.space.micro
                                        spacing: Design.space.sm
                                        UI.Icon {
                                            size: Design.icon.md
                                            icon: "system/palette.svg"
                                            color: settingsWindow.theme.getColor("primary")
                                        }
                                        UI.Typography {
                                            Layout.fillWidth: true
                                            theme: settingsWindow.theme
                                            text: "Material You Accent"
                                            variant: "titleSmall"
                                            font.bold: true
                                            colorRole: "onSurface"
                                        }
                                        Rectangle {
                                            implicitWidth: wpBtnRow.implicitWidth + 18
                                            height: 28
                                            radius: height / 2
                                            color: wpMouse.containsMouse
                                                ? settingsWindow.theme.getColor("primary")
                                                : Qt.alpha(settingsWindow.theme.getColor("primary"), 0.16)

                                            RowLayout {
                                                id: wpBtnRow
                                                anchors.centerIn: parent
                                                spacing: Design.space.tight
                                                UI.Icon {
                                                    size: Design.icon.sm
                                                    icon: "actions/image.svg"
                                                    color: wpMouse.containsMouse
                                                        ? settingsWindow.theme.getColor("onPrimary")
                                                        : settingsWindow.theme.getColor("primary")
                                                }
                                                UI.Typography {
                                                    theme: settingsWindow.theme
                                                    text: "Wallpapers"
                                                    variant: "labelSmall"
                                                    font.bold: true
                                                    color: wpMouse.containsMouse
                                                        ? settingsWindow.theme.getColor("onPrimary")
                                                        : settingsWindow.theme.getColor("primary")
                                                }
                                            }
                                            UI.ActionArea {
                                                id: wpMouse
                                                label: "Choose wallpaper"
                                                anchors.fill: parent
                                                onActivated: {
                                                    if (settingsWindow.popupManager) {
                                                        settingsWindow.popupManager.toggleLoaderActive(settingsWindow.popupManager.wallpaperSelectorLoader);
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    Flow {
                                        Layout.fillWidth: true
                                        spacing: Design.space.sm

                                        Rectangle {
                                            width: 68
                                            height: 28
                                            radius: height / 2
                                            readonly property bool isAuto: !settingsWindow.settingsService || settingsWindow.settingsService.accentColor === "auto"
                                            color: isAuto
                                                ? settingsWindow.theme.getColor("primary")
                                                : Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.65)

                                            UI.Typography {
                                                anchors.centerIn: parent
                                                theme: settingsWindow.theme
                                                text: "Auto"
                                                variant: "labelSmall"
                                                font.bold: true
                                                color: parent.isAuto
                                                    ? settingsWindow.theme.getColor("onPrimary")
                                                    : settingsWindow.theme.getColor("onSurface")
                                            }

                                            UI.ActionArea {
                                                anchors.fill: parent
                                                label: "Automatic accent"
                                                onActivated: if (settingsWindow.settingsService) settingsWindow.settingsService.applyAccentColor("auto")
                                            }
                                        }

                                        Repeater {
                                            model: settingsWindow.settingsService ? Object.keys(settingsWindow.settingsService.catppuccinPalette) : []

                                            delegate: Rectangle {
                                                readonly property string hex: settingsWindow.settingsService.catppuccinPalette[modelData]
                                                readonly property bool isCurrent: settingsWindow.settingsService && (settingsWindow.settingsService.accentColor === modelData || settingsWindow.settingsService.accentColor === hex)
                                                width: 28
                                                height: 28
                                                radius: height / 2
                                                color: hex
                                                border.width: isCurrent ? 3 : 0
                                                border.color: settingsWindow.theme.getColor("onSurface")

                                                UI.ActionArea {
                                                    anchors.fill: parent
                                                    label: "Accent " + modelData
                                                    onActivated: settingsWindow.settingsService.applyAccentColor(modelData)
                                                }
                                            }
                                        }
                                    }
                                }

                                // Section: Typography & Shape
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Design.space.inset

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.bottomMargin: Design.space.xs
                                        spacing: Design.space.sm
                                        UI.Icon {
                                            size: Design.icon.md
                                            icon: "system/font.svg"
                                            color: settingsWindow.theme.getColor("primary")
                                        }
                                        UI.Typography {
                                            theme: settingsWindow.theme
                                            text: "Typography & Shape"
                                            variant: "titleSmall"
                                            font.bold: true
                                            colorRole: "onSurface"
                                        }
                                    }

                                    SettingSegmentRow {
                                        theme: settingsWindow.theme
                                        icon: "system/font.svg"
                                        title: "Interface Font"
                                        options: settingsWindow.uiFontOptions
                                        currentValue: settingsWindow.settingsService ? settingsWindow.settingsService.fontFamily : "Noto Sans"
                                        onSelected: val => {
                                            if (!settingsWindow.settingsService) return;
                                            settingsWindow.settingsService.fontFamily = val;
                                            settingsWindow.settingsService.saveSettings(false);
                                        }
                                    }

                                    SettingSegmentRow {
                                        theme: settingsWindow.theme
                                        icon: "system/terminal.svg"
                                        title: "Monospace Font"
                                        options: settingsWindow.monoFontOptions
                                        currentValue: settingsWindow.settingsService ? settingsWindow.settingsService.fontMono : "JetBrainsMono Nerd Font"
                                        onSelected: val => {
                                            if (!settingsWindow.settingsService) return;
                                            settingsWindow.settingsService.fontMono = val;
                                            settingsWindow.settingsService.saveSettings(false);
                                        }
                                    }

                                    SettingStepperRow {
                                        theme: settingsWindow.theme
                                        icon: "system/text-size.svg"
                                        title: "Font Size"
                                        suffix: "px"
                                        min: 10
                                        max: 16
                                        value: settingsWindow.settingsService ? settingsWindow.settingsService.fontSize : 12
                                        onChanged: val => {
                                            if (!settingsWindow.settingsService) return;
                                            settingsWindow.settingsService.fontSize = val;
                                            settingsWindow.settingsService.saveSettings(false);
                                        }
                                    }

                                    UI.Slider {
                                        theme: settingsWindow.theme
                                        icon: shellConfig.getIcon("system/corner-radius.svg")
                                        title: "Corner Radius"
                                        suffix: "px"
                                        min: 0
                                        max: 28
                                        value: settingsWindow.settingsService ? settingsWindow.settingsService.cornerRadius : 20
                                        onMoved: val => {
                                            if (!settingsWindow.settingsService) return;
                                            settingsWindow.settingsService.cornerRadius = val;
                                            settingsWindow.settingsService.saveSettings(true);
                                        }
                                    }
                                }

                                // Section: Icon Theme
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Design.space.md

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.bottomMargin: Design.space.micro
                                        spacing: Design.space.sm

                                        UI.Icon {
                                            size: Design.icon.md
                                            icon: "system/sparkles.svg"
                                            color: settingsWindow.theme.getColor("primary")
                                        }

                                        UI.Typography {
                                            Layout.fillWidth: true
                                            theme: settingsWindow.theme
                                            text: "Icon Theme"
                                            variant: "titleSmall"
                                            font.bold: true
                                            colorRole: "onSurface"
                                        }

                                        Rectangle {
                                            visible: Boolean(settingsWindow.settingsService && settingsWindow.settingsService.iconThemeRestartNeeded)
                                            implicitWidth: restartIconRow.implicitWidth + 18
                                            height: 28
                                            radius: height / 2
                                            color: restartIconMouse.containsMouse
                                                ? settingsWindow.theme.getColor("primary")
                                                : Qt.alpha(settingsWindow.theme.getColor("primary"), 0.18)

                                            RowLayout {
                                                id: restartIconRow
                                                anchors.centerIn: parent
                                                spacing: Design.space.tight

                                                UI.Icon {
                                                    size: Design.icon.sm
                                                    icon: "system/arrow-clockwise-filled.svg"
                                                    color: restartIconMouse.containsMouse
                                                        ? settingsWindow.theme.getColor("onPrimary")
                                                        : settingsWindow.theme.getColor("primary")
                                                }

                                                UI.Typography {
                                                    theme: settingsWindow.theme
                                                    text: "Restart to apply"
                                                    variant: "labelSmall"
                                                    font.bold: true
                                                    color: restartIconMouse.containsMouse
                                                        ? settingsWindow.theme.getColor("onPrimary")
                                                        : settingsWindow.theme.getColor("primary")
                                                }
                                            }

                                            UI.ActionArea {
                                                id: restartIconMouse
                                                label: "Restart shell to apply icon theme"
                                                anchors.fill: parent
                                                onActivated: if (settingsWindow.settingsService) settingsWindow.settingsService.restartShell()
                                            }
                                        }
                                    }

                                    Flow {
                                        Layout.fillWidth: true
                                        spacing: Design.space.sm

                                        Rectangle {
                                            implicitWidth: autoIconLabel.implicitWidth + 24
                                            height: 30
                                            radius: height / 2
                                            readonly property bool isCurrent: !settingsWindow.settingsService || settingsWindow.settingsService.iconTheme === "auto" || settingsWindow.settingsService.iconTheme === ""
                                            color: isCurrent
                                                ? settingsWindow.theme.getColor("primary")
                                                : (autoIconMouse.containsMouse
                                                    ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.9)
                                                    : Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.6))

                                            UI.Typography {
                                                id: autoIconLabel
                                                anchors.centerIn: parent
                                                theme: settingsWindow.theme
                                                text: "Auto"
                                                variant: "labelSmall"
                                                font.bold: parent.isCurrent
                                                color: parent.isCurrent
                                                    ? settingsWindow.theme.getColor("onPrimary")
                                                    : settingsWindow.theme.getColor("onSurface")
                                            }

                                            UI.ActionArea {
                                                id: autoIconMouse
                                                anchors.fill: parent
                                                label: "Auto icon theme"
                                                onActivated: if (settingsWindow.settingsService) settingsWindow.settingsService.applyIconTheme("auto")
                                            }
                                        }

                                        Repeater {
                                            model: settingsWindow.settingsService ? settingsWindow.settingsService.availableIconThemes : []

                                            delegate: Rectangle {
                                                implicitWidth: iconThemeLabel.implicitWidth + 24
                                                height: 30
                                                radius: height / 2
                                                readonly property bool isCurrent: Boolean(settingsWindow.settingsService && settingsWindow.settingsService.iconTheme === modelData.id)
                                                color: isCurrent
                                                    ? settingsWindow.theme.getColor("primary")
                                                    : (iconThemeMouse.containsMouse
                                                        ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.9)
                                                        : Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.6))

                                                UI.Typography {
                                                    id: iconThemeLabel
                                                    anchors.centerIn: parent
                                                    theme: settingsWindow.theme
                                                    text: modelData.name || modelData.id
                                                    variant: "labelSmall"
                                                    font.bold: parent.isCurrent
                                                    color: parent.isCurrent
                                                        ? settingsWindow.theme.getColor("onPrimary")
                                                        : settingsWindow.theme.getColor("onSurface")
                                                }

                                                UI.ActionArea {
                                                    id: iconThemeMouse
                                                    anchors.fill: parent
                                                    label: "Icon theme " + (modelData.name || modelData.id)
                                                    onActivated: if (settingsWindow.settingsService) settingsWindow.settingsService.applyIconTheme(modelData.id)
                                                }
                                            }
                                        }
                                    }

                                    UI.Typography {
                                        visible: Boolean(settingsWindow.settingsService && settingsWindow.settingsService.iconThemeRestartNeeded)
                                        theme: settingsWindow.theme
                                        text: "Icon theme updated in Onyxshell, GTK, and KDE configs. Restart shell to apply."
                                        variant: "bodySmall"
                                        colorRole: "onSurfaceVariant"
                                    }
                                }

                                // Section: Cursor Theme
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Design.space.md

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.bottomMargin: Design.space.micro
                                        spacing: Design.space.sm

                                        UI.Icon {
                                            size: Design.icon.md
                                            icon: "system/mouse.svg"
                                            color: settingsWindow.theme.getColor("primary")
                                        }

                                        UI.Typography {
                                            Layout.fillWidth: true
                                            theme: settingsWindow.theme
                                            text: "Cursor Theme"
                                            variant: "titleSmall"
                                            font.bold: true
                                            colorRole: "onSurface"
                                        }
                                    }

                                    Flow {
                                        Layout.fillWidth: true
                                        spacing: Design.space.sm

                                        Rectangle {
                                            implicitWidth: autoCursorLabel.implicitWidth + 24
                                            height: 30
                                            radius: height / 2
                                            readonly property bool isCurrent: !settingsWindow.settingsService || settingsWindow.settingsService.cursorTheme === "auto" || settingsWindow.settingsService.cursorTheme === ""
                                            color: isCurrent
                                                ? settingsWindow.theme.getColor("primary")
                                                : (autoCursorMouse.containsMouse
                                                    ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.9)
                                                    : Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.6))

                                            UI.Typography {
                                                id: autoCursorLabel
                                                anchors.centerIn: parent
                                                theme: settingsWindow.theme
                                                text: "Auto"
                                                variant: "labelSmall"
                                                font.bold: parent.isCurrent
                                                color: parent.isCurrent
                                                    ? settingsWindow.theme.getColor("onPrimary")
                                                    : settingsWindow.theme.getColor("onSurface")
                                            }

                                            UI.ActionArea {
                                                id: autoCursorMouse
                                                anchors.fill: parent
                                                label: "Auto cursor theme"
                                                onActivated: if (settingsWindow.settingsService) settingsWindow.settingsService.applyCursorTheme("auto")
                                            }
                                        }

                                        Repeater {
                                            model: settingsWindow.settingsService ? settingsWindow.settingsService.availableCursorThemes : []

                                            delegate: Rectangle {
                                                implicitWidth: cursorThemeLabel.implicitWidth + 24
                                                height: 30
                                                radius: height / 2
                                                readonly property bool isCurrent: Boolean(settingsWindow.settingsService && settingsWindow.settingsService.cursorTheme === modelData.id)
                                                color: isCurrent
                                                    ? settingsWindow.theme.getColor("primary")
                                                    : (cursorThemeMouse.containsMouse
                                                        ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.9)
                                                        : Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.6))

                                                UI.Typography {
                                                    id: cursorThemeLabel
                                                    anchors.centerIn: parent
                                                    theme: settingsWindow.theme
                                                    text: modelData.name || modelData.id
                                                    variant: "labelSmall"
                                                    font.bold: parent.isCurrent
                                                    color: parent.isCurrent
                                                        ? settingsWindow.theme.getColor("onPrimary")
                                                        : settingsWindow.theme.getColor("onSurface")
                                                }

                                                UI.ActionArea {
                                                    id: cursorThemeMouse
                                                    anchors.fill: parent
                                                    label: "Cursor theme " + (modelData.name || modelData.id)
                                                    onActivated: if (settingsWindow.settingsService) settingsWindow.settingsService.applyCursorTheme(modelData.id)
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: settingsWindow.activeTab === 1
                                spacing: Design.space.inset

                                RowLayout {
                                    spacing: Design.space.sm
                                    UI.Icon {
                                        size: Design.icon.md
                                        icon: "system/layout.svg"
                                        color: settingsWindow.theme.getColor("primary")
                                    }
                                    UI.Typography {
                                        theme: settingsWindow.theme
                                        text: "Bar & Gaps"
                                        variant: "titleSmall"
                                        font.bold: true
                                        colorRole: "onSurface"
                                    }
                                }

                                SettingStepperRow {
                                    theme: settingsWindow.theme
                                    icon: "system/app-window.svg"
                                    title: "Bar Height"
                                    suffix: "px"
                                    min: 32
                                    max: 52
                                    step: 2
                                    value: settingsWindow.settingsService ? settingsWindow.settingsService.barHeight : 40
                                    onChanged: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.barHeight = val;
                                        settingsWindow.settingsService.saveSettings(false);
                                    }
                                }

                                SettingSegmentRow {
                                    theme: settingsWindow.theme
                                    icon: "system/layout.svg"
                                    title: "Bar Position"
                                    options: settingsWindow.barPosOptions
                                    currentValue: settingsWindow.settingsService ? settingsWindow.settingsService.barPosition : "top"
                                    onSelected: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.barPosition = val;
                                        settingsWindow.settingsService.saveSettings(false);
                                    }
                                }

                                SettingSegmentRow {
                                    theme: settingsWindow.theme
                                    icon: "system/clock.svg"
                                    title: "Clock Format"
                                    options: settingsWindow.clockFormatOptions
                                    currentValue: settingsWindow.settingsService ? settingsWindow.settingsService.clock24h : false
                                    onSelected: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.clock24h = val;
                                        settingsWindow.settingsService.saveSettings(false);
                                    }
                                }

                                UI.Slider {
                                    theme: settingsWindow.theme
                                    icon: shellConfig.getIcon("system/layout.svg")
                                    title: "Inner Gaps"
                                    suffix: "px"
                                    min: 0
                                    max: 20
                                    value: settingsWindow.settingsService ? settingsWindow.settingsService.gapsIn : 5
                                    onMoved: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.gapsIn = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                UI.Slider {
                                    theme: settingsWindow.theme
                                    icon: shellConfig.getIcon("system/layout.svg")
                                    title: "Outer Gaps"
                                    suffix: "px"
                                    min: 0
                                    max: 24
                                    value: settingsWindow.settingsService ? settingsWindow.settingsService.gapsOut : 8
                                    onMoved: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.gapsOut = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                RowLayout {
                                    Layout.topMargin: Design.space.md
                                    Layout.bottomMargin: Design.space.micro
                                    spacing: Design.space.sm
                                    UI.Icon {
                                        size: Design.icon.md
                                        icon: "system/sparkles.svg"
                                        color: settingsWindow.theme.getColor("primary")
                                    }
                                    UI.Typography {
                                        theme: settingsWindow.theme
                                        text: "Effects & Gaming"
                                        variant: "titleSmall"
                                        font.bold: true
                                        colorRole: "onSurface"
                                    }
                                }

                                SettingSwitchRow {
                                    theme: settingsWindow.theme
                                    icon: "system/opacity.svg"
                                    title: "Window Blur"
                                    subtitle: "Disable to save battery or boost GPU performance"
                                    checked: settingsWindow.settingsService ? settingsWindow.settingsService.blurEnabled : true
                                    onToggled: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.blurEnabled = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                SettingSwitchRow {
                                    theme: settingsWindow.theme
                                    icon: "system/sparkles.svg"
                                    title: "Animations"
                                    subtitle: "Animate windows, shell controls and transitions"
                                    checked: settingsWindow.settingsService ? settingsWindow.settingsService.animationsEnabled : true
                                    onToggled: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.animationsEnabled = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                SettingSwitchRow {
                                    theme: settingsWindow.theme
                                    icon: "system/zap.svg"
                                    title: "Allow Tearing (Gaming)"
                                    subtitle: "Low-latency frames for fullscreen Steam / gamescope"
                                    checked: settingsWindow.settingsService ? settingsWindow.settingsService.allowTearing : true
                                    onToggled: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.allowTearing = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                SettingSegmentRow {
                                    theme: settingsWindow.theme
                                    icon: "system/gpu.svg"
                                    title: "Adaptive Sync (VRR)"
                                    options: settingsWindow.vrrOptions
                                    currentValue: settingsWindow.settingsService ? settingsWindow.settingsService.vrrMode : 1
                                    onSelected: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.vrrMode = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: settingsWindow.activeTab === 2
                                spacing: Design.space.inset

                                RowLayout {
                                    spacing: Design.space.sm
                                    UI.Icon {
                                        size: Design.icon.md
                                        icon: "system/monitor.svg"
                                        color: settingsWindow.theme.getColor("primary")
                                    }
                                    UI.Typography {
                                        theme: settingsWindow.theme
                                        text: "Display"
                                        variant: "titleSmall"
                                        font.bold: true
                                        colorRole: "onSurface"
                                    }
                                }

                                SettingSegmentRow {
                                    theme: settingsWindow.theme
                                    icon: "system/monitor.svg"
                                    title: "Display Scale"
                                    options: settingsWindow.scaleOptions
                                    currentValue: settingsWindow.settingsService ? settingsWindow.settingsService.monitorScale : 1.0
                                    onSelected: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.monitorScale = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                SettingSegmentRow {
                                    theme: settingsWindow.theme
                                    icon: "system/mouse.svg"
                                    title: "Cursor Size"
                                    options: settingsWindow.cursorSizeOptions
                                    currentValue: settingsWindow.settingsService ? settingsWindow.settingsService.cursorSize : 24
                                    onSelected: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.applyCursorSize(val);
                                    }
                                }

                                DisplayModesSection {
                                    Layout.topMargin: Design.space.md
                                    theme: settingsWindow.theme
                                }

                                RowLayout {
                                    Layout.topMargin: Design.space.md
                                    Layout.bottomMargin: Design.space.micro
                                    spacing: Design.space.sm
                                    UI.Icon {
                                        size: Design.icon.md
                                        icon: "system/keyboard.svg"
                                        color: settingsWindow.theme.getColor("primary")
                                    }
                                    UI.Typography {
                                        theme: settingsWindow.theme
                                        text: "Touchpad & Keyboard"
                                        variant: "titleSmall"
                                        font.bold: true
                                        colorRole: "onSurface"
                                    }
                                }

                                SettingSwitchRow {
                                    theme: settingsWindow.theme
                                    icon: "system/mouse.svg"
                                    title: "Natural Scroll (Touchpad)"
                                    checked: settingsWindow.settingsService ? settingsWindow.settingsService.naturalScroll : true
                                    onToggled: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.naturalScroll = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                UI.Slider {
                                    theme: settingsWindow.theme
                                    icon: shellConfig.getIcon("system/mouse.svg")
                                    title: "Touchpad Speed"
                                    suffix: "%"
                                    min: -100
                                    max: 100
                                    value: settingsWindow.settingsService ? Math.round(settingsWindow.settingsService.touchpadSensitivity * 100) : 80
                                    onMoved: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.touchpadSensitivity = val / 100.0;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                SettingStepperRow {
                                    theme: settingsWindow.theme
                                    icon: "system/keyboard.svg"
                                    title: "Key Repeat Rate"
                                    suffix: "/s"
                                    min: 20
                                    max: 80
                                    step: 5
                                    value: settingsWindow.settingsService ? settingsWindow.settingsService.repeatRate : 50
                                    onChanged: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.repeatRate = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                SettingStepperRow {
                                    theme: settingsWindow.theme
                                    icon: "system/clock.svg"
                                    title: "Key Repeat Delay"
                                    suffix: "ms"
                                    min: 150
                                    max: 600
                                    step: 25
                                    value: settingsWindow.settingsService ? settingsWindow.settingsService.repeatDelay : 250
                                    onChanged: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.repeatDelay = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                RowLayout {
                                    Layout.topMargin: Design.space.md
                                    Layout.bottomMargin: Design.space.micro
                                    spacing: Design.space.sm
                                    UI.Icon {
                                        size: Design.icon.md
                                        icon: "system/lock-closed.svg"
                                        color: settingsWindow.theme.getColor("primary")
                                    }
                                    UI.Typography {
                                        theme: settingsWindow.theme
                                        text: "Idle & Lock Timeouts"
                                        variant: "titleSmall"
                                        font.bold: true
                                        colorRole: "onSurface"
                                    }
                                }

                                SettingStepperRow {
                                    theme: settingsWindow.theme
                                    icon: "system/brightness.svg"
                                    title: "Dim Screen After"
                                    suffix: "m"
                                    min: 1
                                    max: Math.min(30, (settingsWindow.settingsService?.idleLockMins ?? 5) - 1)
                                    value: settingsWindow.settingsService ? settingsWindow.settingsService.idleDimMins : 3
                                    onChanged: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.idleDimMins = val;
                                        settingsWindow.settingsService.saveSettings(false, true);
                                    }
                                }

                                SettingStepperRow {
                                    theme: settingsWindow.theme
                                    icon: "system/lock-closed.svg"
                                    title: "Lock Screen After"
                                    suffix: "m"
                                    min: 2
                                    max: 60
                                    value: settingsWindow.settingsService ? settingsWindow.settingsService.idleLockMins : 5
                                    onChanged: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.idleLockMins = val;
                                        settingsWindow.settingsService.saveSettings(false, true);
                                    }
                                }

                                SettingStepperRow {
                                    theme: settingsWindow.theme
                                    icon: "system/power.svg"
                                    title: "Suspend on Battery After"
                                    suffix: "m"
                                    min: Math.max(5, (settingsWindow.settingsService?.idleLockMins ?? 5) + 2)
                                    max: 120
                                    step: 5
                                    value: settingsWindow.settingsService ? settingsWindow.settingsService.idleSuspendMins : 30
                                    onChanged: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.idleSuspendMins = val;
                                        settingsWindow.settingsService.saveSettings(false, true);
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: settingsWindow.activeTab === 3
                                spacing: Design.space.inset

                                RowLayout {
                                    spacing: Design.space.sm
                                    UI.Icon {
                                        size: Design.icon.md
                                        icon: "notifications/bell.svg"
                                        color: settingsWindow.theme.getColor("primary")
                                    }
                                    UI.Typography {
                                        theme: settingsWindow.theme
                                        text: "Behavior"
                                        variant: "titleSmall"
                                        font.bold: true
                                        colorRole: "onSurface"
                                    }
                                }

                                SettingSwitchRow {
                                    theme: settingsWindow.theme
                                    icon: (settingsWindow.settingsService && settingsWindow.settingsService.dndEnabled) ? "notifications/bell-off.svg" : "notifications/bell.svg"
                                    title: "Do Not Disturb"
                                    subtitle: "Silence incoming toast notifications"
                                    checked: settingsWindow.settingsService ? settingsWindow.settingsService.dndEnabled : false
                                    onToggled: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.dndEnabled = val;
                                        settingsWindow.settingsService.saveSettings(false);
                                    }
                                }

                                SettingSwitchRow {
                                    theme: settingsWindow.theme
                                    icon: "system/app-window.svg"
                                    title: "Fullscreen Automatic DND"
                                    subtitle: "Suppress ordinary toasts while a fullscreen app or game is active"
                                    checked: settingsWindow.settingsService ? settingsWindow.settingsService.fullscreenAutoDnd : true
                                    onToggled: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.fullscreenAutoDnd = val;
                                        settingsWindow.settingsService.saveSettings(false);
                                    }
                                }

                                SettingSwitchRow {
                                    theme: settingsWindow.theme
                                    icon: "battery/battery-2.svg"
                                    title: "Low Battery Notifications"
                                    subtitle: "Warn at 20%, 10% and 5% (critical alerts bypass DND)"
                                    checked: settingsWindow.settingsService ? settingsWindow.settingsService.batteryNotifications : true
                                    onToggled: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.batteryNotifications = val;
                                        settingsWindow.settingsService.saveSettings(false);
                                    }
                                }

                                SettingStepperRow {
                                    theme: settingsWindow.theme
                                    icon: "system/clock.svg"
                                    title: "Toast Timeout"
                                    suffix: "s"
                                    min: 2
                                    max: 15
                                    value: settingsWindow.settingsService ? settingsWindow.settingsService.notifTimeout : 5
                                    onChanged: val => {
                                        if (!settingsWindow.settingsService) return;
                                        settingsWindow.settingsService.notifTimeout = val;
                                        settingsWindow.settingsService.saveSettings(false);
                                    }
                                }

                                NotifAppsSection {
                                    theme: settingsWindow.theme
                                    settingsService: settingsWindow.settingsService
                                    appService: settingsWindow.appService
                                }
                            }

                            GamingPrivacySection {
                                visible: settingsWindow.activeTab === 4
                                theme: settingsWindow.theme
                                settingsService: settingsWindow.settingsService
                            }

                            RecordingSection {
                                visible: settingsWindow.activeTab === 5
                                theme: settingsWindow.theme
                                settingsService: settingsWindow.settingsService
                            }

                            AboutSection {
                                visible: settingsWindow.activeTab === 6
                                theme: settingsWindow.theme
                                sysStats: settingsWindow.sysStats
                            }
                        }
                    }
                }
            }
        }
    }
}
