import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: notifAppsRoot
    Layout.fillWidth: true
    spacing: Design.space.sm

    property var theme: rootTheme
    property var settingsService
    property var appService

    readonly property var notifCategories: [
        "InstantMessaging", "Chat", "Email", "WebBrowser", "Network",
        "AudioVideo", "Music", "FileTransfer", "Calendar", "Feed", "News", "Game"
    ]

    function supportsNotifications(app) {
        if (!app) return false;
        if (settingsService && settingsService.isAppMuted(app.name)) return true;
        var cats = app.categories || [];
        for (var i = 0; i < cats.length; i++) {
            if (notifCategories.indexOf(cats[i]) !== -1) return true;
        }
        return false;
    }

    readonly property var notifApps: {
        var list = [];
        var seen = {};
        if (appService && appService.apps) {
            for (var i = 0; i < appService.apps.length; i++) {
                var a = appService.apps[i];
                if (!a || !a.name || seen[a.name.toLowerCase()]) continue;
                if (supportsNotifications(a)) {
                    seen[a.name.toLowerCase()] = true;
                    list.push(a);
                }
            }
        }
        // Include any previously muted app not matched by desktop categories
        if (settingsService && Array.isArray(settingsService.mutedApps)) {
            for (var j = 0; j < settingsService.mutedApps.length; j++) {
                var mutedName = settingsService.mutedApps[j];
                if (!mutedName || seen[mutedName.toLowerCase()]) continue;
                var found = appService ? appService.findApp(mutedName) : null;
                seen[mutedName.toLowerCase()] = true;
                list.push(found || { name: mutedName, icon: "", desktopId: mutedName });
            }
        }
        return list;
    }

    RowLayout {
        Layout.topMargin: Design.space.xs
        spacing: Design.space.sm
        UI.Icon {
            size: Design.icon.md
            icon: "notifications/bell.svg"
            color: notifAppsRoot.theme.getColor("primary")
        }
        UI.Typography {
            theme: notifAppsRoot.theme
            text: "App Notifications"
            variant: "titleSmall"
            font.bold: true
            colorRole: "onSurface"
        }
    }

    UI.Typography {
        visible: notifAppsRoot.notifApps.length === 0
        theme: notifAppsRoot.theme
        text: "No notification-capable apps detected."
        variant: "bodySmall"
        colorRole: "onSurfaceVariant"
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Design.space.xs

        Repeater {
            model: notifAppsRoot.notifApps

            delegate: Rectangle {
                id: appRow
                Layout.fillWidth: true
                Layout.preferredHeight: 42
                radius: Design.radius.md
                readonly property bool isMuted: notifAppsRoot.settingsService ? notifAppsRoot.settingsService.isAppMuted(modelData.name) : false
                readonly property bool allowed: !isMuted
                color: appRowMouse.containsMouse
                    ? Qt.alpha(notifAppsRoot.theme.getColor("surfaceVariant"), 0.45)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Design.space.tight
                    anchors.rightMargin: Design.space.tight
                    spacing: Design.space.compact

                    IconImage {
                        width: 22
                        height: 22
                        source: modelData.icon || ""
                        visible: (modelData.icon || "") !== ""
                        Layout.alignment: Qt.AlignVCenter
                    }

                    UI.Icon {
                        size: Design.icon.lg
                        icon: "system/default-app.svg"
                        visible: (modelData.icon || "") === ""
                        color: notifAppsRoot.theme.getColor("onSurfaceVariant")
                        Layout.alignment: Qt.AlignVCenter
                    }

                    UI.Typography {
                        Layout.fillWidth: true
                        theme: notifAppsRoot.theme
                        text: modelData.name
                        variant: "bodyMedium"
                        colorRole: "onSurface"
                        elide: Text.ElideRight
                        Layout.alignment: Qt.AlignVCenter
                    }

                    // M3 pill switch (ON = notifications enabled, OFF = muted)
                    Rectangle {
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 24
                        Layout.alignment: Qt.AlignVCenter
                        radius: height / 2
                        color: appRow.allowed
                            ? notifAppsRoot.theme.getColor("primary")
                            : "transparent"
                        border.width: appRow.allowed ? 0 : 1.5
                        border.color: Qt.alpha(notifAppsRoot.theme.getColor("outline"), 0.75)

                        Behavior on color { ColorAnimation { duration: Design.motion.fast } }

                        Rectangle {
                            width: appRow.allowed ? 18 : 14
                            height: width
                            radius: width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            x: appRow.allowed ? (parent.width - width - 3) : 5
                            color: appRow.allowed
                                ? notifAppsRoot.theme.getColor("onPrimary")
                                : notifAppsRoot.theme.getColor("outline")

                            Behavior on x { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
                            Behavior on width { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
                        }
                    }
                }

                UI.ActionArea {
                    id: appRowMouse
                    label: modelData.name + " notifications"
                    Accessible.role: Accessible.CheckBox
                    Accessible.checked: appRow.allowed
                    anchors.fill: parent
                    onActivated: {
                        if (notifAppsRoot.settingsService) {
                            notifAppsRoot.settingsService.setMuteApp(modelData.name, appRow.allowed);
                        }
                    }
                }
            }
        }
    }
}
