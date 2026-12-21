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
    property var sysStats
    property var appService
    property int activeTab: 0

    readonly property var tabs: [
        { label: "Appearance", icon: "system/palette.svg" },
        { label: "Layout", icon: "system/layout.svg" },
        { label: "Input & Display", icon: "system/monitor.svg" },
        { label: "Notifications", icon: "notifications/bell.svg" },
        { label: "Keybinds", icon: "system/keyboard.svg" },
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
        color: "#55000000"
        opacity: settingsWindow.active ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutQuad } }

        MouseArea {
            anchors.fill: parent
            onClicked: settingsWindow.active = false
        }
    }

    // Outer Material 3 Expressive window
    Rectangle {
        id: modalCard
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 820)
        height: Math.min(parent.height - 80, 580)
        radius: 24
        color: settingsWindow.theme ? settingsWindow.theme.getColor("surface") : "#131314"
        border.width: 1
        border.color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("outlineVariant"), 0.35) : "#46464c"
        clip: true

        opacity: settingsWindow.active ? 1.0 : 0.0
        scale: settingsWindow.active ? 1.0 : 0.95
        Behavior on opacity { NumberAnimation { duration: 170; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }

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

            // Centered Material 3 Top Header Bar (matches screenshot)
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
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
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

            // Body: Left Navigation Rail + Inner Elevated Content Card
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: 14
                Layout.rightMargin: 14
                Layout.bottomMargin: 14
                spacing: 14

                // Left Navigation Rail
                ColumnLayout {
                    Layout.preferredWidth: 185
                    Layout.fillHeight: true
                    spacing: 6

                    // Top FAB Pill ("Config file") matching screenshot
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        Layout.bottomMargin: 10
                        radius: 16
                        color: cfgBtnMouse.containsMouse
                            ? (settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4")
                            : (settingsWindow.theme ? settingsWindow.theme.getColor("primaryContainer") : "#434453")

                        Behavior on color { ColorAnimation { duration: 140 } }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 8

                            UI.Icon {
                                size: 16
                                icon: "system/terminal.svg"
                                color: cfgBtnMouse.containsMouse
                                    ? (settingsWindow.theme ? settingsWindow.theme.getColor("onPrimary") : "#1b1111")
                                    : (settingsWindow.theme ? settingsWindow.theme.getColor("onPrimaryContainer") : "#e1dfe7")
                            }

                            UI.Typography {
                                theme: settingsWindow.theme
                                text: "Config file"
                                variant: "labelLarge"
                                font.bold: true
                                color: cfgBtnMouse.containsMouse
                                    ? (settingsWindow.theme ? settingsWindow.theme.getColor("onPrimary") : "#1b1111")
                                    : (settingsWindow.theme ? settingsWindow.theme.getColor("onPrimaryContainer") : "#e1dfe7")
                            }
                        }

                        MouseArea {
                            id: cfgBtnMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                settingsWindow.active = false;
                                var home = Quickshell.env("HOME") || "";
                                Quickshell.execDetached([home + "/.config/hypr/scripts/terminal.sh", "-e", "nvim", home + "/.config/qs/user_settings.json"]);
                            }
                        }
                    }

                    Repeater {
                        model: settingsWindow.tabs

                        delegate: Rectangle {
                            id: navItem
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40
                            radius: 20
                            readonly property bool selected: settingsWindow.activeTab === index
                            color: selected
                                ? (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.95) : "#34353c")
                                : (navMouse.containsMouse
                                    ? (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45) : "#26272c")
                                    : "transparent")

                            Behavior on color { ColorAnimation { duration: 130 } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                spacing: 11

                                UI.Icon {
                                    size: 17
                                    icon: modelData.icon
                                    color: navItem.selected
                                        ? (settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4")
                                        : (settingsWindow.theme ? settingsWindow.theme.getColor("onSurfaceVariant") : "#c8c5cc")
                                }

                                UI.Typography {
                                    Layout.fillWidth: true
                                    theme: settingsWindow.theme
                                    text: modelData.label
                                    variant: "labelLarge"
                                    font.bold: navItem.selected
                                    color: navItem.selected
                                        ? (settingsWindow.theme ? settingsWindow.theme.getColor("onSurface") : "#e5e1e3")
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

                    // Reload & Reset actions
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 34
                        radius: 17
                        color: reloadMouse.containsMouse
                            ? (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("primary"), 0.2) : "#383030")
                            : (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.45) : "#26262a")

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 6
                            UI.Icon {
                                size: 14
                                icon: "system/arrow-clockwise-filled.svg"
                                color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
                            }
                            UI.Typography {
                                theme: settingsWindow.theme
                                text: "Reload Desktop"
                                variant: "labelSmall"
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
                        Layout.preferredHeight: 34
                        radius: 17
                        color: resetMouse.containsMouse
                            ? (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("error"), 0.18) : "#4a2525")
                            : "transparent"

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 6
                            UI.Icon {
                                size: 13
                                icon: "system/trash.svg"
                                color: settingsWindow.theme ? settingsWindow.theme.getColor("error") : "#ffb4ab"
                            }
                            UI.Typography {
                                theme: settingsWindow.theme
                                text: "Reset Defaults"
                                variant: "labelSmall"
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

                // Inner Elevated Rounded Content Card (matches screenshot)
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 18
                    color: settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.28) : "#1b1c1f"
                    clip: true

                    Flickable {
                        id: contentFlick
                        anchors.fill: parent
                        anchors.margins: 20
                        contentHeight: contentColumn.implicitHeight + 20
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ColumnLayout {
                            id: contentColumn
                            width: contentFlick.width
                            spacing: 18

                            // ================= TAB 0: APPEARANCE =================
                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: settingsWindow.activeTab === 0
                                spacing: 16

                                // Section: Colors
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 10

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8
                                        UI.Icon {
                                            size: 16
                                            icon: "system/palette.svg"
                                            color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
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
                                            radius: 14
                                            color: wpMouse.containsMouse
                                                ? (settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4")
                                                : (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("primary"), 0.16) : "#383030")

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

                                        Rectangle {
                                            width: 68
                                            height: 28
                                            radius: 14
                                            readonly property bool isAuto: !settingsWindow.settingsService || settingsWindow.settingsService.accentColor === "auto"
                                            color: isAuto
                                                ? (settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4")
                                                : (settingsWindow.theme ? Qt.alpha(settingsWindow.theme.getColor("surfaceVariant"), 0.65) : "#2a272b")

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
                                                width: 28
                                                height: 28
                                                radius: 14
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

                                // Section: Typography & Shape
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 12

                                    RowLayout {
                                        spacing: 8
                                        UI.Icon {
                                            size: 16
                                            icon: "system/font.svg"
                                            color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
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

                            // ================= TAB 1: LAYOUT & HYPRLAND =================
                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: settingsWindow.activeTab === 1
                                spacing: 14

                                RowLayout {
                                    spacing: 8
                                    UI.Icon {
                                        size: 16
                                        icon: "system/layout.svg"
                                        color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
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

                                RowLayout {
                                    Layout.topMargin: 4
                                    spacing: 8
                                    UI.Icon {
                                        size: 16
                                        icon: "system/sparkles.svg"
                                        color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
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

                            // ================= TAB 2: INPUT & DISPLAY =================
                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: settingsWindow.activeTab === 2
                                spacing: 14

                                RowLayout {
                                    spacing: 8
                                    UI.Icon {
                                        size: 16
                                        icon: "system/monitor.svg"
                                        color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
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
                                        settingsWindow.settingsService.cursorSize = val;
                                        settingsWindow.settingsService.saveSettings(true);
                                    }
                                }

                                RowLayout {
                                    Layout.topMargin: 4
                                    spacing: 8
                                    UI.Icon {
                                        size: 16
                                        icon: "system/keyboard.svg"
                                        color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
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
                                    Layout.topMargin: 4
                                    spacing: 8
                                    UI.Icon {
                                        size: 16
                                        icon: "system/lock-closed.svg"
                                        color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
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
                                    max: 30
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
                                    min: 5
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

                            // ================= TAB 3: NOTIFICATIONS =================
                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: settingsWindow.activeTab === 3
                                spacing: 14

                                RowLayout {
                                    spacing: 8
                                    UI.Icon {
                                        size: 16
                                        icon: "notifications/bell.svg"
                                        color: settingsWindow.theme ? settingsWindow.theme.getColor("primary") : "#ffb3b4"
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

                            // ================= TAB 4: KEYBINDS =================
                            KeybindsSection {
                                visible: settingsWindow.activeTab === 4
                                theme: settingsWindow.theme
                            }

                            // ================= TAB 5: ABOUT =================
                            AboutSection {
                                visible: settingsWindow.activeTab === 5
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
