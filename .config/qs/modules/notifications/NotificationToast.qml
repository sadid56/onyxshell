import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import "../../core/Activation.js" as Activation
import "../../components/containers"
import "../../components/ui" as UI
import "../../design"

LayerWindow {
    id: toastWindow
    fillScreen: false

    readonly property bool bottomBar: root?.settingsService?.barPosition === "bottom"

    anchors {
        top: !bottomBar
        bottom: bottomBar
        right: true
    }

    readonly property int currentBarHeight: (root?.settingsService && root.settingsService.barHeight !== undefined) ? root.settingsService.barHeight : 40
    readonly property int hyprGap: 8

    margins {
        top: bottomBar ? 0 : currentBarHeight + hyprGap
        bottom: bottomBar ? currentBarHeight + hyprGap : 0
        right: hyprGap
    }

    implicitWidth: 380
    implicitHeight: Math.max(1, toastColumn.implicitHeight + 16)

    visible: toastModel.count > 0

    property var theme: rootTheme
    property var toastObjects: ({})

    ListModel {
        id: toastModel
    }

    function showNotification(notif) {
        if (!notif) return;
        var uid = notif.id ? String(notif.id) : ("toast_" + Date.now() + "_" + Math.floor(Math.random() * 10000));
        var app = (notif.appName || notif.applicationName || "Notification").trim();
        var sum = (notif.summary || "Notification").trim();
        var bdy = (notif.body || "").replace(/\n/g, " ").trim();
        var ic = notif.appIcon || notif.icon || "";
        var isEmoji = Boolean(notif.isEmoji);
        var emojiChar = notif.emojiChar || "";
        var isCritical = Boolean(notif.isCritical || notif.urgency === 2);
        var role = notif.semanticRole || (isCritical ? "error" : "primary");

        var actionsList = [];
        if (notif.actions && notif.actions.length > 0) {
            for (var i = 0; i < notif.actions.length; i++) {
                var a = notif.actions[i];
                if (a && a.text && a.identifier !== "default") {
                    actionsList.push(a);
                }
            }
        }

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
            "isCritical": isCritical,
            "semanticRole": role,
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

    function redirectToApp(uid) {
        Activation.openNotification(ToplevelManager.toplevels.values, toastObjects[uid]?.rawNotif);
    }

    function resolveIcon(appIcon, appName, summary) {
        var cfg = shellConfig;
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
        spacing: Design.space.compact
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
                readonly property bool itemIsCritical: isCritical
                readonly property string itemRole: semanticRole
                readonly property bool itemHasActions: hasActions
                readonly property color accentColor: itemRole === "error"
                    ? toastWindow.theme.getColor("error")
                    : (itemRole === "tertiary" ? toastWindow.theme.getColor("tertiary") : toastWindow.theme.getColor("primary"))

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
                    NumberAnimation { target: cardTranslate; property: "x"; to: 0; duration: Design.motion.slow; easing.type: Easing.OutQuint }
                    NumberAnimation { target: toastCardRoot; property: "opacity"; to: 1.0; duration: Design.motion.normal; easing.type: Design.motion.standard }
                    NumberAnimation { target: toastCardRoot; property: "scale"; to: 1.0; duration: Design.motion.slow; easing.type: Easing.OutQuint }
                }

                ParallelAnimation {
                    id: exitAnim
                    NumberAnimation { target: cardTranslate; property: "x"; to: 80; duration: Design.motion.normal; easing.type: Easing.InQuint }
                    NumberAnimation { target: toastCardRoot; property: "opacity"; to: 0.0; duration: Design.motion.fast; easing.type: Design.motion.leave }
                    NumberAnimation { target: toastCardRoot; property: "scale"; to: 0.94; duration: Design.motion.normal; easing.type: Easing.InQuint }
                    onStopped: {
                        toastWindow.removeToast(itemUid);
                    }
                }

                Timer {
                    id: autoDismissTimer
                    interval: Math.max(1, (itemIsCritical ? 10 : (root.settingsService?.notifTimeout ?? 5))) * 1000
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
                    radius: Design.radius.panel
                    color: itemRole === "error"
                        ? Qt.alpha(toastWindow.theme.getColor("errorContainer"), 0.96)
                        : Qt.alpha(toastWindow.theme.getColor("surface"), 0.95)
                    border.width: itemIsCritical ? 2 : 1
                    border.color: (cardMouse.containsMouse || itemIsCritical)
                        ? Qt.alpha(toastCardRoot.accentColor, itemIsCritical ? 0.8 : 0.45)
                        : Qt.alpha(toastWindow.theme.getColor("outlineVariant"), 0.3)
                    clip: true

                    Behavior on border.color { ColorAnimation { duration: Design.motion.fast } }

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
                                autoDismissTimer.restart();
                            }
                        }

                        onClicked: {
                            toastWindow.redirectToApp(itemUid);
                            if (!exitAnim.running) exitAnim.start();
                        }
                    }

                    ColumnLayout {
                        id: contentCol
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: Design.space.md
                        spacing: Design.space.sm

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Design.space.sm

                            Rectangle {
                                width: 26
                                height: 26
                                radius: Design.radius.sm
                                color: itemRole === "error"
                                    ? Qt.alpha(toastWindow.theme.getColor("error"), 0.28)
                                    : Qt.alpha(toastWindow.theme.getColor("primaryContainer"), 0.45)
                                Layout.alignment: Qt.AlignVCenter
                                clip: true

                                UI.Typography {
                                    anchors.centerIn: parent
                                    text: itemEmojiChar
                                    font.pixelSize: Design.typeScale.bodyMedium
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

                            UI.Typography {
                                text: (itemAppName || "NOTIFICATION").toUpperCase()
                                font.pixelSize: Design.typeScale.bodySmall
                                font.weight: Font.Bold
                                font.letterSpacing: 0.6
                                color: toastWindow.theme.getColor("onSurfaceVariant")
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                Layout.alignment: Qt.AlignVCenter
                            }

                            UI.Typography {
                                text: "now"
                                font.pixelSize: Design.typeScale.bodySmall
                                color: Qt.alpha(toastWindow.theme.getColor("onSurfaceVariant"), 0.6)
                                Layout.alignment: Qt.AlignVCenter
                            }

                            MouseArea {
                                id: closeBtn
                                width: 22
                                height: 22
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                Layout.alignment: Qt.AlignVCenter

                                Rectangle {
                                    anchors.fill: parent
                                    radius: height / 2
                                    color: closeBtn.containsMouse
                                        ? Qt.alpha(toastWindow.theme.getColor("onSurface"), 0.12)
                                        : "transparent"
                                    Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                                    UI.Icon {
                                        anchors.centerIn: parent
                                        size: Design.icon.tiny
                                        icon: "actions/dismiss.svg"
                                        color: closeBtn.containsMouse
                                            ? toastWindow.theme.getColor("primary")
                                            : toastWindow.theme.getColor("onSurfaceVariant")
                                    }
                                }

                                onClicked: {
                                    if (!exitAnim.running) exitAnim.start();
                                }
                            }
                        }

                        UI.Typography {
                            text: itemSummary
                            font.pixelSize: Design.typeScale.bodyLarge
                            font.weight: Font.DemiBold
                            color: toastWindow.theme.getColor("onSurface")
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }

                        UI.Typography {
                            text: itemBody
                            font.pixelSize: Design.typeScale.labelMedium
                            color: Qt.alpha(toastWindow.theme.getColor("onSurface"), 0.8)
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            lineHeight: 1.25
                            visible: itemBody !== ""
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Design.space.sm
                            visible: itemHasActions && notifActions.length > 0

                            Repeater {
                                model: notifActions

                                delegate: Rectangle {
                                    id: actionBtn
                                    implicitHeight: 26
                                    implicitWidth: actionText.implicitWidth + 20
                                    radius: Design.radius.sm
                                    color: actionMouse.containsMouse
                                        ? Qt.alpha(toastWindow.theme.getColor("primary"), 0.25)
                                        : Qt.alpha(toastWindow.theme.getColor("surfaceVariant"), 0.65)
                                    border.width: 1
                                    border.color: Qt.alpha(toastWindow.theme.getColor("outlineVariant"), 0.25)

                                    Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                                    UI.Typography {
                                        id: actionText
                                        anchors.centerIn: parent
                                        text: modelData.text || "Action"
                                        font.pixelSize: Design.typeScale.labelMedium
                                        font.weight: Font.Medium
                                        color: actionMouse.containsMouse
                                            ? toastWindow.theme.getColor("primary")
                                            : toastWindow.theme.getColor("onSurface")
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

                    Rectangle {
                        id: progressLine
                        visible: Design.animated
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        height: 2
                        radius: height / 2
                        color: Qt.alpha(toastCardRoot.accentColor, 0.7)

                        PropertyAnimation on width {
                            from: cardContainer.width
                            to: 0
                            duration: autoDismissTimer.interval
                            running: Design.animated && !cardMouse.containsMouse && !exitAnim.running
                        }
                    }
                }
            }
        }
    }
}
