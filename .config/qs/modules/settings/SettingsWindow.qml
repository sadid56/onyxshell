import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../components/containers"
import "../../components/ui" as UI
import "./components"

LayerWindow {
    id: settingsWindow

    focusPolicy: active ? "ondemand" : "none"

    property bool active: false
    visible: active || modalCard.opacity > 0.01

    property var theme
    property var settingsService
    property var popupManager
    property var statusBar
    property int activeTab: 0

    readonly property var tabs: [
        { label: "Appearance", icon: "system/palette.svg" },
        { label: "Layout", icon: "system/layout.svg" },
        { label: "Input & Display", icon: "system/monitor.svg" },
        { label: "Notifications", icon: "notifications/bell.svg" }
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

    onActiveChanged: {
        if (active) keyScope.forceActiveFocus();
    }

    Item {
        id: keyScope
        anchors.fill: parent
        focus: settingsWindow.active
        Keys.onEscapePressed: settingsWindow.active = false
    }

    // Dimmed backdrop click-outside to close
    Rectangle {
        anchors.fill: parent
        color: "#55000000"
        opacity: settingsWindow.active ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutQuad } }

        MouseArea {
            anchors.fill: parent
            onClicked: settingsWindow.active = false
        }
    }

    Rectangle {
        id: modalCard
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 780)
        height: Math.min(parent.height - 80, 560)
        radius: 22
        color: settingsWindow.theme ? settingsWindow.theme.getColor("surface") : "#131314"
        border.width: 1
        border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.45) : "#46464c"
        clip: true

        opacity: settingsWindow.active ? 1.0 : 0.0
        scale: settingsWindow.active ? 1.0 : 0.95
        Behavior on opacity { NumberAnimation { duration: 170; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }

        layer.enabled: settingsWindow.visible
        layer.effect: MultiEffect {
            shadowEnabled: settingsWindow.active
            shadowColor: "#70000000"
            shadowBlur: 1.0
            shadowVerticalOffset: 10
        }

        MouseArea { anchors.fill: parent }

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // Left Material 3 Navigation Rail
            Rectangle {
                Layout.preferredWidth: 205
                Layout.fillHeight: true
                color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.35) : "#1d1e22"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 10
                        spacing: 10

                        Rectangle {
                            width: 34
                            height: 34
                            radius: 12
                            color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("primary"), 0.18) : "#332a2a"

                            UI.Icon {
                                anchors.centerIn: parent
                                size: 18
                                icon: "categories/category-settings.svg"
                                color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
                            }
                        }

                        ColumnLayout {
                            spacing: 0
                            UI.Typography {
                                theme: settingsWindow.theme
                                text: "Settings"
                                variant: "titleSmall"
                                font.bold: true
                                colorRole: "onSurface"
                            }
                            UI.Typography {
                                theme: settingsWindow.theme
                                text: "Onyxshell"
                                variant: "labelSmall"
                                colorRole: "onSurfaceVariant"
                            }
                        }
                    }

                    Repeater {
                        model: settingsWindow.tabs

                        delegate: Rectangle {
                            id: navItem
                            Layout.fillWidth: true
                            Layout.preferredHeight: 42
                            radius: 13
                            readonly property bool selected: settingsWindow.activeTab === index
                            color: selected
                                ? (settingsWindow.theme ? settingsWindow.theme.getColor("primaryContainer") : "#434453")
                                : (navMouse.containsMouse
                                    ? (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.7) : "#303138")
                                    : "transparent")

                            Behavior on color { ColorAnimation { duration: 130 } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                UI.Icon {
                                    size: 17
                                    icon: modelData.icon
                                    color: navItem.selected
                                        ? (settingsWindow.theme ? settingsWindow.theme.getColor("onPrimaryContainer") : "#e1dfe7")
                                        : (settingsWindow.theme ? settingsWindow.theme.getColor("onSurfaceVariant") : "#c8c5cc")
                                }

                                UI.Typography {
                                    Layout.fillWidth: true
                                    theme: settingsWindow.theme
                                    text: modelData.label
                                    variant: "labelLarge"
                                    font.bold: navItem.selected
                                    color: navItem.selected
                                        ? (settingsWindow.theme ? settingsWindow.theme.getColor("onPrimaryContainer") : "#e1dfe7")
                                        : (settingsWindow.theme ? settingsWindow.theme.getColor("onSurfaceVariant") : "#c8c5cc")
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                id: navMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: settingsWindow.activeTab = index
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // Utility actions at bottom of rail
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 36
                        radius: 11
                        color: reloadMouse.containsMouse
                            ? (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("primary"), 0.2) : "#383030")
                            : (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.55) : "#2a282c")

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 7
                            UI.Icon {
                                size: 15
                                icon: "system/arrow-clockwise-filled.svg"
                                color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
                            }
                            UI.Typography {
                                theme: settingsWindow.theme
                                text: "Reload Desktop"
                                variant: "labelMedium"
                                font.bold: true
                                colorRole: "onSurface"
                            }
                        }

                        MouseArea {
                            id: reloadMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/scripts/reload.sh"])
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 36
                        radius: 11
                        color: resetMouse.containsMouse
                            ? (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("error"), 0.2) : "#4a2525")
                            : "transparent"
                        border.width: 1
                        border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.35) : "#403838"

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 7
                            UI.Icon {
                                size: 14
                                icon: "system/trash.svg"
                                color: settingsWindow.theme ? settingsWindow.theme.getColor("error") : "#ffb4ab"
                            }
                            UI.Typography {
                                theme: settingsWindow.theme
                                text: "Reset Defaults"
                                variant: "labelMedium"
                                color: settingsWindow.theme ? settingsWindow.theme.getColor("error") : "#ffb4ab"
                            }
                        }

                        MouseArea {
                            id: resetMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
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

            // Right Content Pane
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                // Top Header Bar
                RowLayout {
                    Layout.fillWidth: true
                    Layout.margins: 18
                    Layout.bottomMargin: 10

                    UI.Typography {
                        Layout.fillWidth: true
                        theme: settingsWindow.theme
                        text: settingsWindow.tabs[settingsWindow.activeTab].label
                        variant: "titleMedium"
                        font.bold: true
                        colorRole: "onSurface"
                    }

                    Rectangle {
                        width: 32
                        height: 32
                        radius: 16
                        color: closeMouse.containsMouse
                            ? (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.85) : "#3a3535")
                            : "transparent"

                        UI.Icon {
                            anchors.centerIn: parent
                            size: 16
                            icon: "actions/dismiss.svg"
                            color: settingsWindow.theme ? settingsWindow.theme.getColor("onSurfaceVariant") : "#c8c5cc"
                        }

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: settingsWindow.active = false
                        }
                    }
                }

                Flickable {
                    id: contentFlick
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.leftMargin: 18
                    Layout.rightMargin: 18
                    Layout.bottomMargin: 18
                    contentHeight: contentColumn.implicitHeight + 16
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: contentColumn
                        width: contentFlick.width
                        spacing: 12

                        // ================= TAB 0: APPEARANCE =================
                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: settingsWindow.activeTab === 0
                            spacing: 12

                            // Accent Color Card
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: accentCol.implicitHeight + 24
                                radius: 14
                                color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45) : "#2a2525"
                                border.width: 1
                                border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.25) : "#403838"

                                ColumnLayout {
                                    id: accentCol
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 10

                                    RowLayout {
                                        Layout.fillWidth: true
                                        UI.Icon {
                                            size: 16
                                            icon: "system/palette.svg"
                                            color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
                                        }
                                        UI.Typography {
                                            Layout.fillWidth: true
                                            theme: settingsWindow.theme
                                            text: "Material You Accent"
                                            variant: "bodyMedium"
                                            font.bold: true
                                            colorRole: "onSurface"
                                        }
                                        Rectangle {
                                            implicitWidth: wpBtnRow.implicitWidth + 18
                                            height: 28
                                            radius: 14
                                            color: wpMouse.containsMouse
                                                ? (settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4")
                                                : (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("primary"), 0.18) : "#383030")

                                            RowLayout {
                                                id: wpBtnRow
                                                anchors.centerIn: parent
                                                spacing: 5
                                                UI.Icon {
                                                    size: 13
                                                    icon: "actions/image.svg"
                                                    color: wpMouse.containsMouse
                                                        ? (settingsWindow.theme ? settingsWindow.theme.getColor("onPrimary") : "#1b1111")
                                                        : (settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4")
                                                }
                                                UI.Typography {
                                                    theme: settingsWindow.theme
                                                    text: "Wallpapers"
                                                    variant: "labelSmall"
                                                    font.bold: true
                                                    color: wpMouse.containsMouse
                                                        ? (settingsWindow.theme ? settingsWindow.theme.getColor("onPrimary") : "#1b1111")
                                                        : (settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4")
                                                }
                                            }
                                            MouseArea {
                                                id: wpMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    if (settingsWindow.popupManager) {
                                                        settingsWindow.popupManager.toggleLoaderActive(settingsWindow.popupManager.wallpaperSelectorLoader);
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    Flow {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        // Auto (Wallpaper) pill
                                        Rectangle {
                                            width: 72
                                            height: 30
                                            radius: 15
                                            readonly property bool isAuto: !settingsWindow.settingsService || settingsWindow.settingsService.accentColor === "auto"
                                            color: isAuto
                                                ? (settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4")
                                                : (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surface"), 0.7) : "#1d1a1a")
                                            border.width: isAuto ? 0 : 1
                                            border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.4) : "#444"

                                            UI.Typography {
                                                anchors.centerIn: parent
                                                theme: settingsWindow.theme
                                                text: "Auto"
                                                variant: "labelSmall"
                                                font.bold: true
                                                color: parent.isAuto
                                                    ? (settingsWindow.theme ? settingsWindow.theme.getColor("onPrimary") : "#1b1111")
                                                    : (settingsWindow.theme ? settingsWindow.theme.getColor("onSurface") : "#e5e1e3")
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: if (settingsWindow.settingsService) settingsWindow.settingsService.applyAccentColor("auto")
                                            }
                                        }

                                        Repeater {
                                            model: settingsWindow.settingsService ? Object.keys(settingsWindow.settingsService.catppuccinPalette) : []

                                            delegate: Rectangle {
                                                readonly property string hex: settingsWindow.settingsService.catppuccinPalette[modelData]
                                                readonly property bool isCurrent: settingsWindow.settingsService && (settingsWindow.settingsService.accentColor === modelData || settingsWindow.settingsService.accentColor === hex)
                                                width: 30
                                                height: 30
                                                radius: 15
                                                color: hex
                                                border.width: isCurrent ? 3 : 0
                                                border.color: settingsWindow.theme ? settingsWindow.theme.getColor("onSurface") : "#ffffff"

                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: settingsWindow.settingsService.applyAccentColor(modelData)
                                                }
                                            }
                                        }
                                    }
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

                            // Font Size + Corner Radius Sliders Card
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: appSliders.implicitHeight + 24
                                radius: 14
                                color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45) : "#2a2525"
                                border.width: 1
                                border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.25) : "#403838"

                                ColumnLayout {
                                    id: appSliders
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 14

                                    UI.Slider {
                                        theme: settingsWindow.theme
                                        icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/text-size.svg")
                                        title: "Font Size"
                                        suffix: "px"
                                        min: 10
                                        max: 16
                                        value: settingsWindow.settingsService ? settingsWindow.settingsService.fontSize : 12
                                        onMoved: val => {
                                            if (!settingsWindow.settingsService) return;
                                            settingsWindow.settingsService.fontSize = val;
                                            settingsWindow.settingsService.saveSettings(false);
                                        }
                                    }

                                    UI.Slider {
                                        theme: settingsWindow.theme
                                        icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/corner-radius.svg")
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
                            }
                        }

                        // ================= TAB 1: LAYOUT & HYPRLAND =================
                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: settingsWindow.activeTab === 1
                            spacing: 12

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: layoutSliders.implicitHeight + 24
                                radius: 14
                                color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45) : "#2a2525"
                                border.width: 1
                                border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.25) : "#403838"

                                ColumnLayout {
                                    id: layoutSliders
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 14

                                    UI.Slider {
                                        theme: settingsWindow.theme
                                        icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/app-window.svg")
                                        title: "Bar Height"
                                        suffix: "px"
                                        min: 32
                                        max: 52
                                        value: settingsWindow.settingsService ? settingsWindow.settingsService.barHeight : 40
                                        onMoved: val => {
                                            if (!settingsWindow.settingsService) return;
                                            settingsWindow.settingsService.barHeight = val;
                                            settingsWindow.settingsService.saveSettings(false);
                                        }
                                    }

                                    UI.Slider {
                                        theme: settingsWindow.theme
                                        icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/layout.svg")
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
                                        icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/layout.svg")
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
                                subtitle: "Smooth Hyprland window & workspace transitions"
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
                                subtitle: "Low-latency frames for fullscreen Steam / gamescope windows"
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

                        // ================= TAB 2: INPUT & DISPLAY =================
                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: settingsWindow.activeTab === 2
                            spacing: 12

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

                            SettingSwitchRow {
                                theme: settingsWindow.theme
                                icon: "system/mouse.svg"
                                title: "Natural Scroll (Touchpad)"
                                subtitle: "Reverse touchpad scroll direction"
                                checked: settingsWindow.settingsService ? settingsWindow.settingsService.naturalScroll : true
                                onToggled: val => {
                                    if (!settingsWindow.settingsService) return;
                                    settingsWindow.settingsService.naturalScroll = val;
                                    settingsWindow.settingsService.saveSettings(true);
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: inputSliders.implicitHeight + 24
                                radius: 14
                                color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45) : "#2a2525"
                                border.width: 1
                                border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.25) : "#403838"

                                ColumnLayout {
                                    id: inputSliders
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 14

                                    UI.Slider {
                                        theme: settingsWindow.theme
                                        icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/mouse.svg")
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

                                    UI.Slider {
                                        theme: settingsWindow.theme
                                        icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/keyboard.svg")
                                        title: "Key Repeat Rate"
                                        suffix: "/s"
                                        min: 20
                                        max: 80
                                        value: settingsWindow.settingsService ? settingsWindow.settingsService.repeatRate : 50
                                        onMoved: val => {
                                            if (!settingsWindow.settingsService) return;
                                            settingsWindow.settingsService.repeatRate = val;
                                            settingsWindow.settingsService.saveSettings(true);
                                        }
                                    }

                                    UI.Slider {
                                        theme: settingsWindow.theme
                                        icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/clock.svg")
                                        title: "Key Repeat Delay"
                                        suffix: "ms"
                                        min: 150
                                        max: 600
                                        value: settingsWindow.settingsService ? settingsWindow.settingsService.repeatDelay : 250
                                        onMoved: val => {
                                            if (!settingsWindow.settingsService) return;
                                            settingsWindow.settingsService.repeatDelay = val;
                                            settingsWindow.settingsService.saveSettings(true);
                                        }
                                    }
                                }
                            }
                        }

                        // ================= TAB 3: NOTIFICATIONS =================
                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: settingsWindow.activeTab === 3
                            spacing: 12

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

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: notifSliderCol.implicitHeight + 24
                                radius: 14
                                color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45) : "#2a2525"
                                border.width: 1
                                border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.25) : "#403838"

                                ColumnLayout {
                                    id: notifSliderCol
                                    anchors.fill: parent
                                    anchors.margins: 12

                                    UI.Slider {
                                        theme: settingsWindow.theme
                                        icon: (typeof shellConfig !== "undefined" ? shellConfig : root.shellConfig).getIcon("system/clock.svg")
                                        title: "Toast Timeout"
                                        suffix: "s"
                                        min: 2
                                        max: 15
                                        value: settingsWindow.settingsService ? settingsWindow.settingsService.notifTimeout : 5
                                        onMoved: val => {
                                            if (!settingsWindow.settingsService) return;
                                            settingsWindow.settingsService.notifTimeout = val;
                                            settingsWindow.settingsService.saveSettings(false);
                                        }
                                    }
                                }
                            }

                            // Muted Apps Card
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: mutedCol.implicitHeight + 24
                                radius: 14
                                color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45) : "#2a2525"
                                border.width: 1
                                border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.25) : "#403838"

                                ColumnLayout {
                                    id: mutedCol
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 10

                                    RowLayout {
                                        Layout.fillWidth: true
                                        UI.Icon {
                                            size: 16
                                            icon: "notifications/bell-off.svg"
                                            color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
                                        }
                                        UI.Typography {
                                            Layout.fillWidth: true
                                            theme: settingsWindow.theme
                                            text: "Muted Apps"
                                            variant: "bodyMedium"
                                            font.bold: true
                                            colorRole: "onSurface"
                                        }
                                    }

                                    UI.Typography {
                                        visible: !settingsWindow.settingsService || !settingsWindow.settingsService.mutedApps || settingsWindow.settingsService.mutedApps.length === 0
                                        theme: settingsWindow.theme
                                        text: "No muted apps. Mute apps directly from notification cards."
                                        variant: "bodySmall"
                                        colorRole: "onSurfaceVariant"
                                    }

                                    Flow {
                                        Layout.fillWidth: true
                                        spacing: 6
                                        visible: settingsWindow.settingsService && settingsWindow.settingsService.mutedApps && settingsWindow.settingsService.mutedApps.length > 0

                                        Repeater {
                                            model: settingsWindow.settingsService ? settingsWindow.settingsService.mutedApps : []

                                            delegate: Rectangle {
                                                implicitWidth: chipRow.implicitWidth + 18
                                                height: 28
                                                radius: 14
                                                color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surface"), 0.8) : "#1d1a1a"
                                                border.width: 1
                                                border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.4) : "#444"

                                                RowLayout {
                                                    id: chipRow
                                                    anchors.centerIn: parent
                                                    spacing: 6
                                                    UI.Typography {
                                                        theme: settingsWindow.theme
                                                        text: modelData
                                                        variant: "labelSmall"
                                                        colorRole: "onSurface"
                                                    }
                                                    UI.Icon {
                                                        size: 12
                                                        icon: "actions/dismiss.svg"
                                                        color: settingsWindow.theme ? settingsWindow.theme.getColor("error") : "#ffb4ab"
                                                    }
                                                }

                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: settingsWindow.settingsService.setMuteApp(modelData, false)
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
