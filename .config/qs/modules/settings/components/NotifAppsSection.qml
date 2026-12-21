import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../components/ui" as UI

ColumnLayout {
    id: notifAppsRoot
    Layout.fillWidth: true
    spacing: 8

    property var theme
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
        Layout.topMargin: 4
        spacing: 8
        UI.Icon {
            size: 16
            icon: "notifications/bell.svg"
            color: notifAppsRoot.theme ? notifAppsRoot.theme.getColor("primary") : "#ffb3b4"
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
        spacing: 4

        Repeater {
            model: notifAppsRoot.notifApps

            delegate: Rectangle {
                id: appRow
                Layout.fillWidth: true
                Layout.preferredHeight: 42
                radius: 12
                readonly property bool isMuted: notifAppsRoot.settingsService ? notifAppsRoot.settingsService.isAppMuted(modelData.name) : false
                readonly property bool allowed: !isMuted
                color: appRowMouse.containsMouse
                    ? (notifAppsRoot.theme ? Qt.alpha(notifAppsRoot.theme.getColor("surfaceVariant"), 0.45) : "#2d2a2e")
                    : "transparent"

                Behavior on color { ColorAnimation { duration: 120 } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    spacing: 10

                    IconImage {
                        width: 22
                        height: 22
                        source: modelData.icon || ""
                        visible: (modelData.icon || "") !== ""
                        Layout.alignment: Qt.AlignVCenter
                    }

                    UI.Icon {
                        size: 20
                        icon: "system/default-app.svg"
                        visible: (modelData.icon || "") === ""
                        color: notifAppsRoot.theme ? notifAppsRoot.theme.getColor("onSurfaceVariant") : "#c8c5cc"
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
                        radius: 12
                        color: appRow.allowed
                            ? (notifAppsRoot.theme ? notifAppsRoot.theme.getColor("primary") : "#ffb3b4")
                            : "transparent"
                        border.width: appRow.allowed ? 0 : 1.5
                        border.color: notifAppsRoot.theme ? Qt.alpha(notifAppsRoot.theme.getColor("outline"), 0.75) : "#777777"

                        Behavior on color { ColorAnimation { duration: 150 } }

                        Rectangle {
                            width: appRow.allowed ? 18 : 14
                            height: width
                            radius: width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            x: appRow.allowed ? (parent.width - width - 3) : 5
                            color: appRow.allowed
                                ? (notifAppsRoot.theme ? notifAppsRoot.theme.getColor("onPrimary") : "#1b1111")
                                : (notifAppsRoot.theme ? notifAppsRoot.theme.getColor("outline") : "#919096")

                            Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                            Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        }
                    }
                }

                MouseArea {
                    id: appRowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (notifAppsRoot.settingsService) {
                            notifAppsRoot.settingsService.setMuteApp(modelData.name, appRow.allowed);
                        }
                    }
                }
            }
        }
    }
}
