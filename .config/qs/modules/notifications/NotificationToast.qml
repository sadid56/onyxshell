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

    readonly property bool bottomBar: Tokens.preferences?.barPosition === "bottom"

    anchors {
        top: !bottomBar
        bottom: bottomBar
        right: true
    }

    readonly property int currentBarHeight: Tokens.preferences?.barHeight ?? Tokens.bar.height
    readonly property int hyprGap: Tokens.space.sm

    margins {
        top: bottomBar ? 0 : currentBarHeight + hyprGap
        bottom: bottomBar ? currentBarHeight + hyprGap : 0
        right: hyprGap
    }

    implicitWidth: Tokens.panel.width
    implicitHeight: Math.max(1, toastColumn.implicitHeight + Tokens.space.lg)

    visible: toastModel.count > 0

    property var theme: UiDefaults.theme
    property var toastObjects: ({})

    ListModel {
        id: toastModel
    }

    function showNotification(notif) {
        if (!notif)
            return
        var uid = notif.id ? String(notif.id) : ("toast_" + Date.now() + "_" + Math.floor(Math.random() * 10000))
        var app = (notif.appName || notif.applicationName || "Notification").trim()
        var sum = (notif.summary || "Notification").trim()
        var bdy = (notif.body || "").replace(/\n/g, " ").trim()
        var ic = notif.appIcon || notif.image || notif.icon || ""
        var isEmoji = Boolean(notif.isEmoji)
        var emojiChar = notif.emojiChar || ""
        var isCritical = Boolean(notif.isCritical || notif.urgency === 2)
        var role = notif.semanticRole || (isCritical ? "error" : "primary")

        var actionsList = []
        if (notif.actions && notif.actions.length > 0) {
            for (var i = 0; i < notif.actions.length; i++) {
                var a = notif.actions[i]
                if (a && a.text && a.identifier !== "default") {
                    actionsList.push(a)
                }
            }
        }

        if (toastModel.count >= 4) {
            var oldestUid = toastModel.get(0).uid
            removeToast(oldestUid)
        }

        var map = Object.assign({}, toastObjects)
        map[uid] = {
            rawNotif: notif,
            actions: actionsList
        }
        toastObjects = map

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
        })
    }

    function removeToast(uid) {
        for (var i = 0; i < toastModel.count; i++) {
            if (toastModel.get(i).uid === uid) {
                toastModel.remove(i)
                break
            }
        }
        var map = Object.assign({}, toastObjects)
        delete map[uid]
        toastObjects = map
    }

    function redirectToApp(uid) {
        Activation.openNotification(ToplevelManager.toplevels.values, toastObjects[uid]?.rawNotif)
    }

    function resolveIcon(appIcon, appName, summary) {
        var app = (appName || "").toLowerCase()
        var sum = (summary || "").toLowerCase()

        if (app.indexOf("hyprshot") !== -1 || app.indexOf("screenshot") !== -1 || sum.indexOf("screenshot") !== -1 || sum.indexOf("hyprshot") !== -1) {
            return UiIcons.getIcon("actions/crop.svg")
        }
        if (appIcon && (appIcon.indexOf("file://") === 0 || appIcon.indexOf("image://") === 0 || appIcon.indexOf("http") === 0)) {
            return appIcon
        }
        if (appIcon && appIcon.indexOf("/") === 0) {
            return "file://" + appIcon
        }
        return UiIcons.getAppIcon(appIcon)
    }

    ColumnLayout {
        id: toastColumn
        width: Tokens.panel.width
        spacing: Tokens.space.compact
        anchors.top: parent.top
        anchors.right: parent.right

        Repeater {
            model: toastModel

            delegate: Item {
                id: toastCardRoot
                width: Tokens.panel.width
                Layout.preferredWidth: Tokens.panel.width
                Layout.preferredHeight: cardContainer.implicitHeight
                implicitWidth: Tokens.panel.width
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
                readonly property color accentColor: itemRole === "error" ? toastWindow.theme.getColor("error") : (itemRole === "tertiary" ? toastWindow.theme.getColor("tertiary") : toastWindow.theme.getColor("primary"))

                readonly property var extraData: toastWindow.toastObjects[itemUid] || null
                readonly property var notifActions: (extraData && extraData.actions) ? extraData.actions : []

                transform: Translate {
                    id: cardTranslate
                    x: 70
                }

                opacity: 1.0
                scale: 0.96

                Component.onCompleted: {
                    enterAnim.start()
                }

                ParallelAnimation {
                    id: enterAnim
                    NumberAnimation {
                        target: cardTranslate
                        property: "x"
                        to: 0
                        duration: Tokens.motion.slow
                        easing.type: Tokens.motion.emphasized
                    }
                    NumberAnimation {
                        target: toastCardRoot
                        property: "scale"
                        to: 1.0
                        duration: Tokens.motion.slow
                        easing.type: Tokens.motion.emphasized
                    }
                }

                ParallelAnimation {
                    id: exitAnim
                    NumberAnimation {
                        target: cardTranslate
                        property: "x"
                        to: 80
                        duration: Tokens.motion.normal
                        easing.type: Tokens.motion.exitQuint
                    }
                    NumberAnimation {
                        target: toastCardRoot
                        property: "opacity"
                        to: 0.0
                        duration: Tokens.motion.fast
                        easing.type: Tokens.motion.leave
                    }
                    NumberAnimation {
                        target: toastCardRoot
                        property: "scale"
                        to: 0.94
                        duration: Tokens.motion.normal
                        easing.type: Tokens.motion.exitQuint
                    }
                    onStopped: {
                        toastWindow.removeToast(itemUid)
                    }
                }

                Timer {
                    id: autoDismissTimer
                    interval: Math.max(1, (itemIsCritical ? 10 : (Tokens.preferences?.notifTimeout ?? 5))) * 1000
                    running: true
                    repeat: false
                    onTriggered: {
                        if (!exitAnim.running)
                            exitAnim.start()
                    }
                }

                Rectangle {
                    id: cardContainer
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    implicitHeight: contentCol.implicitHeight + Tokens.space.xxl
                    radius: Tokens.radius.panel
                    color: itemRole === "error" ? toastWindow.theme.getColor("errorContainer") : toastWindow.theme.getColor("surface")
                    border.width: itemIsCritical ? 2 : 1
                    border.color: itemIsCritical ? Qt.alpha(toastCardRoot.accentColor, 0.9) : Qt.alpha(toastWindow.theme.getColor("outlineVariant"), 0.55)
                    clip: true

                    Behavior on border.color {
                        ColorAnimation {
                            duration: Tokens.motion.fast
                        }
                    }

                    layer.enabled: Tokens.shadowsEnabled
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: Tokens.menuShadow
                        shadowBlur: 0.8
                        shadowVerticalOffset: Tokens.space.tight
                    }

                    MouseArea {
                        id: cardMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onEntered: {
                            autoDismissTimer.stop()
                        }

                        onExited: {
                            if (!exitAnim.running) {
                                autoDismissTimer.restart()
                            }
                        }

                        onClicked: {
                            toastWindow.redirectToApp(itemUid)
                            if (!exitAnim.running)
                                exitAnim.start()
                        }
                    }

                    ColumnLayout {
                        id: contentCol
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.topMargin: Tokens.space.md
                        anchors.bottomMargin: Tokens.space.md
                        anchors.leftMargin: Tokens.space.lg
                        anchors.rightMargin: Tokens.space.lg
                        spacing: Tokens.space.tight

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Tokens.space.sm

                            Rectangle {
                                width: Tokens.control.compact
                                height: Tokens.control.compact
                                radius: height / 2
                                color: itemRole === "error" ? Qt.alpha(toastWindow.theme.getColor("error"), 0.28) : Qt.alpha(toastWindow.theme.getColor("primaryContainer"), 0.45)
                                Layout.alignment: Qt.AlignVCenter
                                clip: true

                                UI.Typography {
                                    anchors.centerIn: parent
                                    text: itemEmojiChar
                                    font.pixelSize: Tokens.typeScale.bodyMedium
                                    visible: itemIsEmoji
                                }

                                Image {
                                    anchors.centerIn: parent
                                    width: Tokens.icon.md
                                    height: Tokens.icon.md
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    asynchronous: true
                                    visible: !itemIsEmoji
                                    source: toastWindow.resolveIcon(itemAppIcon, itemAppName, itemSummary)
                                }
                            }

                            UI.Typography {
                                text: itemAppName || "Notification"
                                font.pixelSize: Tokens.typeScale.bodySmall
                                font.weight: Font.Medium
                                color: toastWindow.theme.getColor("onSurfaceVariant")
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                Layout.alignment: Qt.AlignVCenter
                            }

                            UI.Typography {
                                text: "now"
                                font.pixelSize: Tokens.typeScale.bodySmall
                                color: Qt.alpha(toastWindow.theme.getColor("onSurfaceVariant"), 0.85)
                                Layout.alignment: Qt.AlignVCenter
                            }

                            MouseArea {
                                id: closeBtn
                                width: Tokens.icon.largePlus
                                height: Tokens.icon.largePlus
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                Layout.alignment: Qt.AlignVCenter

                                Rectangle {
                                    anchors.fill: parent
                                    radius: height / 2
                                    color: closeBtn.containsMouse ? Qt.alpha(toastWindow.theme.getColor("onSurface"), 0.12) : "transparent"
                                    Behavior on color {
                                        ColorAnimation {
                                            duration: Tokens.motion.instant
                                        }
                                    }

                                    UI.Icon {
                                        anchors.centerIn: parent
                                        size: Tokens.icon.tiny
                                        icon: "actions/dismiss.svg"
                                        color: closeBtn.containsMouse ? toastWindow.theme.getColor("primary") : toastWindow.theme.getColor("onSurfaceVariant")
                                    }
                                }

                                onClicked: {
                                    if (!exitAnim.running)
                                        exitAnim.start()
                                }
                            }
                        }

                        UI.Typography {
                            text: itemSummary
                            font.pixelSize: Tokens.typeScale.bodyLarge
                            font.weight: Font.DemiBold
                            color: toastWindow.theme.getColor("onSurface")
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }

                        UI.Typography {
                            text: itemBody
                            font.pixelSize: Tokens.typeScale.labelMedium
                            color: Qt.alpha(toastWindow.theme.getColor("onSurface"), 0.92)
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            lineHeight: Tokens.notification.bodyLeading
                            visible: itemBody !== ""
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Tokens.space.sm
                            visible: itemHasActions && notifActions.length > 0

                            Repeater {
                                model: notifActions

                                delegate: Rectangle {
                                    id: actionBtn
                                    implicitHeight: Tokens.control.compact
                                    implicitWidth: actionText.implicitWidth + Tokens.space.xl
                                    radius: Tokens.radius.sm
                                    color: actionMouse.containsMouse ? Qt.alpha(toastWindow.theme.getColor("primary"), 0.25) : Qt.alpha(toastWindow.theme.getColor("surfaceVariant"), 0.65)
                                    border.width: Tokens.space.hairline
                                    border.color: Qt.alpha(toastWindow.theme.getColor("outlineVariant"), 0.25)

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: Tokens.motion.instant
                                        }
                                    }

                                    UI.Typography {
                                        id: actionText
                                        anchors.centerIn: parent
                                        text: modelData.text || "Action"
                                        font.pixelSize: Tokens.typeScale.labelMedium
                                        font.weight: Font.Medium
                                        color: actionMouse.containsMouse ? toastWindow.theme.getColor("primary") : toastWindow.theme.getColor("onSurface")
                                    }

                                    MouseArea {
                                        id: actionMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            try {
                                                modelData.invoke()
                                            } catch (e) {}
                                            if (!exitAnim.running)
                                                exitAnim.start()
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
