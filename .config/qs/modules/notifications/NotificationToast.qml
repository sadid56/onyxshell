import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../components/ui" as UI

PanelWindow {
    id: toastWindow

    anchors {
        top: true
        right: true
    }

    readonly property int currentBarHeight: (typeof root !== "undefined" && root && root.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 40
    readonly property int hyprGap: 8

    margins {
        top: currentBarHeight + hyprGap
        right: hyprGap
    }

    implicitWidth: 380
    implicitHeight: Math.max(1, toastColumn.implicitHeight + 16)
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: 0

    visible: toastModel.count > 0

    property var theme
    property var toastObjects: ({})

    ListModel {
        id: toastModel
    }

    function showNotification(notif) {
        if (!notif) return;
        var uid = notif._uid || ("toast_" + Date.now() + "_" + Math.floor(Math.random() * 10000));
        var app = (notif.appName || notif.applicationName || "Notification").trim();
        var sum = (notif.summary || "Notification").trim();
        var bdy = (notif.body || "").replace(/\n/g, " ").trim();
        var ic = notif.appIcon || notif.icon || "";
        var isEmoji = Boolean(notif.isEmoji);
        var emojiChar = notif.emojiChar || "";

        var actionsList = [];
        if (notif.actions && notif.actions.length > 0) {
            for (var i = 0; i < notif.actions.length; i++) {
                var a = notif.actions[i];
                if (a && a.text && a.text.toLowerCase() !== "default") {
                    actionsList.push(a);
                }
            }
        }

        // Limit maximum active toasts on screen to 4 (Sonner clean stack)
        if (toastModel.count >= 4) {
            var oldestUid = toastModel.get(0).uid;
            removeToast(oldestUid);
        }

        var map = Object.assign({}, toastObjects);
        map[uid] = {
            rawNotif: notif,
            actions: actionsList
        };
        toastObjects = map;

        toastModel.append({
            "uid": uid,
            "appName": app,
            "summary": sum,
            "body": bdy,
            "appIcon": ic,
            "isEmoji": isEmoji,
            "emojiChar": emojiChar,
            "hasActions": actionsList.length > 0
        });
    }

    function removeToast(uid) {
        for (var i = 0; i < toastModel.count; i++) {
            if (toastModel.get(i).uid === uid) {
                toastModel.remove(i);
                break;
            }
        }
        var map = Object.assign({}, toastObjects);
        delete map[uid];
        toastObjects = map;
    }

    function redirectToApp(uid, appName) {
        var obj = toastObjects[uid];
        if (obj && obj.rawNotif) {
            var raw = obj.rawNotif;
            var invoked = false;
            if (raw.actions && raw.actions.length > 0) {
                for (var i = 0; i < raw.actions.length; i++) {
                    var act = raw.actions[i];
                    if (act && (act.id === "default" || act.id === "0" || act.id === "default-action" || act.id === "open" || act.text === "Open" || act.text === "Default")) {
                        try { act.invoke(); invoked = true; } catch(e) {}
                        break;
                    }
                }
                if (!invoked && raw.actions[0]) {
                    try { raw.actions[0].invoke(); invoked = true; } catch(e) {}
                }
            }
            if (!invoked) {
                if (typeof raw.invokeDefault === "function") {
                    try { raw.invokeDefault(); } catch(e) {}
                } else if (typeof raw.invoke === "function") {
                    try { raw.invoke("default"); } catch(e) {}
                }
            }
        }

        var app = (appName || "").trim();
        if (app !== "") {
            Hyprland.dispatch("focuswindow " + app);
        }
    }

    function resolveIcon(appIcon, appName, summary) {
        var cfg = ((typeof shellConfig !== "undefined" && shellConfig) ? shellConfig : (typeof root !== "undefined" ? root.shellConfig : null));
        var app = (appName || "").toLowerCase();
        var sum = (summary || "").toLowerCase();

        if (app.indexOf("hyprshot") !== -1 || app.indexOf("screenshot") !== -1 || sum.indexOf("screenshot") !== -1 || sum.indexOf("hyprshot") !== -1) {
            if (cfg && cfg.getIcon) return cfg.getIcon("actions/crop.svg");
            return "file://" + (Quickshell.env("HOME") + "/.config/qs/assets/icons/actions/crop.svg");
        }

        if (appIcon) {
            if (appIcon.startsWith("/")) return "file://" + appIcon;
            if (appIcon.startsWith("file://") || appIcon.startsWith("image://") || appIcon.startsWith("qrc:/")) return appIcon;
            return "image://icon/" + appIcon;
        }
        if (cfg && cfg.defaultAppIcon) return "file://" + cfg.defaultAppIcon;
        return "";
    }

    ColumnLayout {
        id: toastColumn
        width: 380
        spacing: 10
        anchors.top: parent.top
        anchors.right: parent.right

        Repeater {
            model: toastModel

            delegate: Item {
                id: toastCardRoot
                width: 380
                Layout.preferredWidth: 380
                Layout.preferredHeight: cardContainer.implicitHeight
                implicitWidth: 380
                implicitHeight: cardContainer.implicitHeight

                readonly property string itemUid: uid
                readonly property string itemAppName: appName
                readonly property string itemSummary: summary
                readonly property string itemBody: body
                readonly property string itemAppIcon: appIcon
                readonly property bool itemIsEmoji: isEmoji
                readonly property string itemEmojiChar: emojiChar
                readonly property bool itemHasActions: hasActions

                readonly property var extraData: toastWindow.toastObjects[itemUid] || null
                readonly property var notifActions: (extraData && extraData.actions) ? extraData.actions : []

                transform: Translate {
                    id: cardTranslate
                    x: 70
                }

                opacity: 0.0
                scale: 0.92

                Component.onCompleted: {
                    enterAnim.start();
                }

                ParallelAnimation {
                    id: enterAnim
                    NumberAnimation { target: cardTranslate; property: "x"; to: 0; duration: 260; easing.type: Easing.OutQuint }
                    NumberAnimation { target: toastCardRoot; property: "opacity"; to: 1.0; duration: 180; easing.type: Easing.OutQuad }
                    NumberAnimation { target: toastCardRoot; property: "scale"; to: 1.0; duration: 260; easing.type: Easing.OutQuint }
                }

                ParallelAnimation {
                    id: exitAnim
                    NumberAnimation { target: cardTranslate; property: "x"; to: 80; duration: 200; easing.type: Easing.InQuint }
                    NumberAnimation { target: toastCardRoot; property: "opacity"; to: 0.0; duration: 160; easing.type: Easing.InQuad }
                    NumberAnimation { target: toastCardRoot; property: "scale"; to: 0.94; duration: 200; easing.type: Easing.InQuint }
                    onStopped: {
                        toastWindow.removeToast(itemUid);
                    }
                }

                Timer {
                    id: autoDismissTimer
                    interval: 5000
                    running: true
                    repeat: false
                    onTriggered: {
                        if (!exitAnim.running) exitAnim.start();
                    }
                }

                Rectangle {
                    id: cardContainer
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    implicitHeight: contentCol.implicitHeight + 24
                    radius: 16
                    color: toastWindow.theme
                        ? Qt.alpha(toastWindow.theme.getColor("surface"), 0.95)
                        : "#1d1c24"
                    border.width: 1
                    border.color: cardMouse.containsMouse
                        ? (toastWindow.theme ? Qt.alpha(toastWindow.theme.getColor("primary"), 0.45) : "#5e5768")
                        : (toastWindow.theme ? Qt.alpha(toastWindow.theme.getColor("outlineVariant"), 0.3) : "#353440")
                    clip: true

                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    layer.enabled: true
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: "#65000000"
                        shadowBlur: 0.8
                        shadowVerticalOffset: 6
                    }

                    MouseArea {
                        id: cardMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onEntered: {
                            autoDismissTimer.stop();
                        }

                        onExited: {
                            if (!exitAnim.running) {
                                autoDismissTimer.interval = 3000;
                                autoDismissTimer.restart();
                            }
                        }

                        onClicked: {
                            toastWindow.redirectToApp(itemUid, itemAppName);
                            if (!exitAnim.running) exitAnim.start();
                        }
                    }

                    ColumnLayout {
                        id: contentCol
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 12
                        spacing: 8

                        // Top Header Row: Icon + App Name + Bullet + Time + Close Button
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            // App Icon container
                            Rectangle {
                                width: 26
                                height: 26
                                radius: 8
                                color: toastWindow.theme
                                    ? Qt.alpha(toastWindow.theme.getColor("primaryContainer"), 0.45)
                                    : "#342c3a"
                                Layout.alignment: Qt.AlignVCenter
                                clip: true

                                UI.Typography {
                                    anchors.centerIn: parent
                                    text: itemEmojiChar
                                    font.pixelSize: 13
                                    visible: itemIsEmoji
                                }

                                IconImage {
                                    anchors.centerIn: parent
                                    width: 16
                                    height: 16
                                    visible: !itemIsEmoji
                                    source: toastWindow.resolveIcon(itemAppIcon, itemAppName, itemSummary)
                                }
                            }

                            // App Name
                            UI.Typography {
                                text: (itemAppName || "NOTIFICATION").toUpperCase()
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                font.letterSpacing: 0.6
                                color: toastWindow.theme ? toastWindow.theme.getColor("onSurfaceVariant") : "#c2bdcf"
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                Layout.alignment: Qt.AlignVCenter
                            }

                            // Timestamp Badge
                            UI.Typography {
                                text: "now"
                                font.pixelSize: 11
                                color: toastWindow.theme ? Qt.alpha(toastWindow.theme.getColor("onSurfaceVariant"), 0.6) : "#7d798a"
                                Layout.alignment: Qt.AlignVCenter
                            }

                            // Close Button (Dismiss)
                            MouseArea {
                                id: closeBtn
                                width: 22
                                height: 22
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                Layout.alignment: Qt.AlignVCenter

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 11
                                    color: closeBtn.containsMouse
                                        ? (toastWindow.theme ? Qt.alpha(toastWindow.theme.getColor("onSurface"), 0.12) : "#353440")
                                        : "transparent"
                                    Behavior on color { ColorAnimation { duration: 120 } }

                                    UI.Icon {
                                        anchors.centerIn: parent
                                        size: 11
                                        icon: "actions/dismiss.svg"
                                        color: closeBtn.containsMouse
                                            ? (toastWindow.theme ? toastWindow.theme.getColor("primary") : "#ffb3b4")
                                            : (toastWindow.theme ? toastWindow.theme.getColor("onSurfaceVariant") : "#a5a0b2")
                                    }
                                }

                                onClicked: {
                                    if (!exitAnim.running) exitAnim.start();
                                }
                            }
                        }

                        // Summary (Title)
                        UI.Typography {
                            text: itemSummary
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            color: toastWindow.theme ? toastWindow.theme.getColor("onSurface") : "#ffffff"
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }

                        // Body (Description)
                        UI.Typography {
                            text: itemBody
                            font.pixelSize: 12
                            color: toastWindow.theme ? Qt.alpha(toastWindow.theme.getColor("onSurface"), 0.8) : "#ded9e7"
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            lineHeight: 1.25
                            visible: itemBody !== ""
                        }

                        // Action Buttons Row (Material 3 Tonal Buttons)
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            visible: itemHasActions && notifActions.length > 0

                            Repeater {
                                model: notifActions

                                delegate: Rectangle {
                                    id: actionBtn
                                    implicitHeight: 26
                                    implicitWidth: actionText.implicitWidth + 20
                                    radius: 8
                                    color: actionMouse.containsMouse
                                        ? (toastWindow.theme ? Qt.alpha(toastWindow.theme.getColor("primary"), 0.25) : "#453846")
                                        : (toastWindow.theme ? Qt.alpha(toastWindow.theme.getColor("surfaceVariant"), 0.65) : "#2c2b36")
                                    border.width: 1
                                    border.color: toastWindow.theme ? Qt.alpha(toastWindow.theme.getColor("outlineVariant"), 0.25) : "#434250"

                                    Behavior on color { ColorAnimation { duration: 120 } }

                                    UI.Typography {
                                        id: actionText
                                        anchors.centerIn: parent
                                        text: modelData.text || "Action"
                                        font.pixelSize: 12
                                        font.weight: Font.Medium
                                        color: actionMouse.containsMouse
                                            ? (toastWindow.theme ? toastWindow.theme.getColor("primary") : "#ffb3b4")
                                            : (toastWindow.theme ? toastWindow.theme.getColor("onSurface") : "#ffffff")
                                    }

                                    MouseArea {
                                        id: actionMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            try {
                                                modelData.invoke();
                                            } catch(e) {}
                                            if (!exitAnim.running) exitAnim.start();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Bottom Sonner Accent Line (Fading timeout progress)
                    Rectangle {
                        id: progressLine
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        height: 2
                        radius: 1
                        color: toastWindow.theme
                            ? Qt.alpha(toastWindow.theme.getColor("primary"), 0.5)
                            : "#ffb3b4"

                        PropertyAnimation on width {
                            from: cardContainer.width
                            to: 0
                            duration: 5000
                            running: !cardMouse.containsMouse && !exitAnim.running
                        }
                    }
                }
            }
        }
    }
}
