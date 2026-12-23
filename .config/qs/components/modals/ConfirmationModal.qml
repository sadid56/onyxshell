import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../containers"
import "../ui" as UI
import "../../design"

LayerWindow {
    id: confirmModalRoot

    focusPolicy: active ? "exclusive" : "none"

    property bool active: false
    visible: active

    property var theme: UiDefaults.theme
    property string title: "Confirm Action"
    property string message: "Are you sure you want to proceed?"
    property string icon: "system/power.svg"
    property string confirmText: "Confirm"
    property string cancelText: "Cancel"
    property bool isDanger: false
    signal confirmed()
    signal cancelled()
    property var onConfirmCallback: null
    property var onCancelCallback: null

    function ask(options) {
        if (!options) return;
        confirmModalRoot.title = options.title || "Confirm Action";
        confirmModalRoot.message = options.message || "Are you sure you want to proceed?";
        confirmModalRoot.icon = options.icon || "system/power.svg";
        confirmModalRoot.confirmText = options.confirmText || "Confirm";
        confirmModalRoot.cancelText = options.cancelText || "Cancel";
        confirmModalRoot.isDanger = (options.isDanger === true);
        confirmModalRoot.onConfirmCallback = options.onConfirm || null;
        confirmModalRoot.onCancelCallback = options.onCancel || null;
        confirmModalRoot.active = true;
        Qt.callLater(() => modalFocusScope.forceActiveFocus());
    }

    function finish(accepted) {
        if (!active) return;
        const callback = accepted ? onConfirmCallback : onCancelCallback;
        onConfirmCallback = null;
        onCancelCallback = null;
        active = false;
        if (accepted) confirmed();
        else cancelled();
        if (typeof callback === "function") callback();
    }

    function confirm() { finish(true); }
    function cancel() { finish(false); }

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: "transparent"

        MouseArea {
            anchors.fill: parent
            onClicked: confirmModalRoot.cancel()
        }
    }

    FocusScope {
        id: modalFocusScope
        anchors.fill: parent
        focus: true
        Keys.priority: Keys.BeforeItem

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Escape) {
                confirmModalRoot.cancel();
                event.accepted = true;
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Space) {
                confirmModalRoot.confirm();
                event.accepted = true;
            }
        }

        Rectangle {
            id: modalDialog
            anchors.centerIn: parent
            width: Tokens.panel.confirmWidth
            height: modalContentCol.implicitHeight + 2 * Tokens.space.xxl
            radius: Tokens.radius.dialog
            color: confirmModalRoot.theme.getColor("surface")
            border.width: 0

            scale: confirmModalRoot.active ? 1.0 : 0.92
            opacity: confirmModalRoot.active ? 1.0 : 0.0

            Behavior on scale {
                NumberAnimation { duration: Tokens.motion.normal; easing.type: Tokens.motion.spring; easing.overshoot: 1.1 }
            }
            Behavior on opacity {
                NumberAnimation { duration: Tokens.motion.normal; easing.type: Tokens.motion.enter }
            }

            layer.enabled: Tokens.shadowsEnabled && confirmModalRoot.active
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Tokens.softShadow
                shadowBlur: 1.0
                shadowVerticalOffset: Tokens.space.md
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {}
            }

            ColumnLayout {
                id: modalContentCol
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Tokens.space.xxl
                spacing: Tokens.space.lg

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: Tokens.artwork.dialogBadge
                    height: Tokens.artwork.dialogBadge
                    radius: height / 2
                    border.width: 0
                    color: confirmModalRoot.isDanger
                           ? Qt.alpha(confirmModalRoot.theme.getColor("error"), 0.16)
                           : Qt.alpha(confirmModalRoot.theme.getColor("primary"), 0.16)

                    UI.Icon {
                        anchors.centerIn: parent
                        size: Tokens.control.button
                        icon: confirmModalRoot.icon
                        color: confirmModalRoot.theme.getColor(confirmModalRoot.isDanger ? "error" : "primary")
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.space.tight

                    UI.Typography {
                        Layout.fillWidth: true
                        theme: confirmModalRoot.theme
                        text: confirmModalRoot.title
                        variant: "titleMedium"
                        font.pixelSize: Tokens.typeScale.titleMedium
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        colorRole: "onSurface"
                    }

                    UI.Typography {
                        Layout.fillWidth: true
                        theme: confirmModalRoot.theme
                        text: confirmModalRoot.message
                        variant: "bodyMedium"
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        colorRole: "outline"
                    }
                }

                Item { Layout.preferredHeight: Tokens.space.xs }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.space.md

                    Rectangle {
                        id: cancelBtn
                        Layout.fillWidth: true
                        height: Tokens.control.dialogButton
                        radius: Tokens.radius.md
                        border.width: 0
                        color: cancelMouse.containsMouse
                               ? Qt.lighter(confirmModalRoot.theme.getColor("surfaceVariant"), 1.08)
                               : confirmModalRoot.theme.getColor("surfaceVariant")

                        Behavior on color { ColorAnimation { duration: Tokens.motion.fast } }

                        UI.Typography {
                            anchors.centerIn: parent
                            theme: confirmModalRoot.theme
                            text: confirmModalRoot.cancelText
                            variant: "labelMedium"
                            font.pixelSize: Tokens.typeScale.bodyMedium
                            font.bold: true
                            colorRole: "onSurface"
                        }

                        MouseArea {
                            id: cancelMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: confirmModalRoot.cancel()
                        }
                    }

                    Rectangle {
                        id: confirmActionBtn
                        Layout.fillWidth: true
                        height: Tokens.control.dialogButton
                        radius: Tokens.radius.md
                        border.width: 0
                        color: confirmModalRoot.isDanger
                               ? (confirmActionMouse.containsMouse
                                  ? Qt.darker(confirmModalRoot.theme.getColor("error"), 1.12)
                                  : confirmModalRoot.theme.getColor("error"))
                               : (confirmActionMouse.containsMouse
                                  ? Qt.darker(confirmModalRoot.theme.getColor("primary"), 1.1)
                                  : confirmModalRoot.theme.getColor("primary"))

                        Behavior on color { ColorAnimation { duration: Tokens.motion.fast } }

                        UI.Typography {
                            anchors.centerIn: parent
                            theme: confirmModalRoot.theme
                            text: confirmModalRoot.confirmText
                            variant: "labelMedium"
                            font.pixelSize: Tokens.typeScale.bodyMedium
                            font.bold: true
                            color: confirmModalRoot.isDanger
                                   ? confirmModalRoot.theme.getColor("onError")
                                   : confirmModalRoot.theme.getColor("onPrimary")
                        }

                        MouseArea {
                            id: confirmActionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: confirmModalRoot.confirm()
                        }
                    }
                }
            }
        }
    }
}
