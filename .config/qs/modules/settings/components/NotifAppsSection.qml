import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: notifAppsRoot
    Layout.fillWidth: true
    spacing: Tokens.space.sm

    property var theme: UiDefaults.theme
    property var settingsService
    property var appService

    readonly property var notifCategories: ["InstantMessaging", "Chat", "Email", "WebBrowser", "Network", "AudioVideo", "Music", "FileTransfer", "Calendar", "Feed", "News", "Game", "Development", "IDE"]

    function supportsNotifications(app) {
        if (!app)
            return false
        if (settingsService && settingsService.isAppMuted(app.name))
            return true
        var cats = app.categories || []
        for (var i = 0; i < cats.length; i++) {
            if (notifCategories.indexOf(cats[i]) !== -1)
                return true
        }
        return false
    }

    readonly property var notifApps: {
        var list = []
        var seen = {}
        if (appService && appService.apps) {
            for (var i = 0; i < appService.apps.length; i++) {
                var a = appService.apps[i]
                if (!a || !a.name || seen[a.name.toLowerCase()])
                    continue
                if (supportsNotifications(a)) {
                    seen[a.name.toLowerCase()] = true
                    list.push(a)
                }
            }
        }
        // Include any previously muted app not matched by desktop categories
        if (settingsService && Array.isArray(settingsService.mutedApps)) {
            for (var j = 0; j < settingsService.mutedApps.length; j++) {
                var mutedName = settingsService.mutedApps[j]
                if (!mutedName)
                    continue
                var found = appService ? appService.findApp(mutedName) : null
                if (found) {
                    var foundKey = (found.name || "").toLowerCase()
                    if (seen[foundKey])
                        continue
                    seen[foundKey] = true
                    list.push(found)
                } else {
                    if (seen[mutedName.toLowerCase()])
                        continue
                    seen[mutedName.toLowerCase()] = true
                    list.push({
                        name: mutedName,
                        icon: "",
                        desktopId: mutedName
                    })
                }
            }
        }
        return list
    }

    UI.Divider {
        theme: notifAppsRoot.theme
        horizontal: true
        Layout.fillWidth: true
        Layout.topMargin: Tokens.space.sm
        Layout.bottomMargin: Tokens.space.xs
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
        spacing: Tokens.space.xs

        Repeater {
            model: notifAppsRoot.notifApps

            delegate: Rectangle {
                id: appRow
                Layout.fillWidth: true
                implicitHeight: Tokens.list.settingRow
                radius: Tokens.radius.md
                readonly property bool isMuted: {
                    const settings = notifAppsRoot.settingsService
                    if (!settings)
                        return false
                    const muted = settings.mutedApps
                    return settings.isAppMuted(modelData.name)
                }
                readonly property bool allowed: !isMuted
                color: appRowMouse.containsMouse ? Qt.alpha(notifAppsRoot.theme.getColor("surfaceVariant"), 0.45) : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Tokens.space.md
                    anchors.rightMargin: Tokens.space.md
                    spacing: Tokens.space.md

                    IconImage {
                        width: Tokens.icon.largePlus
                        height: Tokens.icon.largePlus
                        source: modelData.icon || ""
                        visible: (modelData.icon || "") !== ""
                        Layout.alignment: Qt.AlignVCenter
                    }

                    UI.Icon {
                        size: Tokens.icon.lg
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

                    UI.SwitchIndicator {
                        Layout.alignment: Qt.AlignVCenter
                        theme: notifAppsRoot.theme
                        checked: appRow.allowed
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
                            notifAppsRoot.settingsService.setMuteApp(modelData.name, appRow.allowed)
                        }
                    }
                }
            }
        }
    }
}
