import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import "../components/containers"
import "../components/ui" as UI
import "../design"

LayerWindow {
    id: confirmModalRoot

    focusPolicy: active ? "exclusive" : "none"

    property bool active: false
    visible: active

    property var theme: rootTheme
    property string title: "Confirm Action"
    property string message: "Are you sure you want to proceed?"
    property string icon: "system/power.svg"
    property string confirmText: "Confirm"
    property string cancelText: "Cancel"
    property bool isDanger: false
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

    function confirm() {
        var cb = confirmModalRoot.onConfirmCallback;
        confirmModalRoot.active = false;
        if (typeof cb === "function") {
            cb();
        }
    }

    function cancel() {
        var cb = confirmModalRoot.onCancelCallback;
        confirmModalRoot.active = false;
        if (typeof cb === "function") {
            cb();
        }
    }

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
            width: 360
            height: modalContentCol.implicitHeight + 48
            radius: Design.radius.dialog
            color: confirmModalRoot.theme.getColor("surface")
            border.width: 0

            scale: confirmModalRoot.active ? 1.0 : 0.92
            opacity: confirmModalRoot.active ? 1.0 : 0.0

            Behavior on scale {
                NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.spring; easing.overshoot: 1.1 }
            }
            Behavior on opacity {
                NumberAnimation { duration: Design.motion.normal; easing.type: Design.motion.enter }
            }

            layer.enabled: Design.shadowsEnabled && confirmModalRoot.active
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#40000000"
                shadowBlur: 1.0
                shadowVerticalOffset: 12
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
                anchors.margins: Design.space.xxl
                spacing: Design.space.lg

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: 58
                    height: 58
                    radius: height / 2
                    border.width: 0
                    color: confirmModalRoot.isDanger
                           ? Qt.alpha(confirmModalRoot.theme.getColor("error"), 0.16)
                           : Qt.alpha(confirmModalRoot.theme.getColor("primary"), 0.16)

                    IconImage {
                        anchors.centerIn: parent
                        width: 28
                        height: 28
                        source: shellConfig.getIcon(confirmModalRoot.icon)
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            colorization: 1.0
                            colorizationColor: confirmModalRoot.isDanger
                                               ? confirmModalRoot.theme.getColor("error")
                                               : confirmModalRoot.theme.getColor("primary")
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Design.space.tight

                    UI.Typography {
                        Layout.fillWidth: true
                        theme: confirmModalRoot.theme
                        text: confirmModalRoot.title
                        variant: "titleMedium"
                        font.pixelSize: Design.typeScale.titleMedium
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

                Item { Layout.preferredHeight: 4 }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Design.space.md

                    Rectangle {
                        id: cancelBtn
                        Layout.fillWidth: true
                        height: 42
                        radius: Design.radius.md
                        border.width: 0
                        color: cancelMouse.containsMouse
                               ? Qt.lighter(confirmModalRoot.theme.getColor("surfaceVariant"), 1.08)
                               : confirmModalRoot.theme.getColor("surfaceVariant")

                        Behavior on color { ColorAnimation { duration: Design.motion.fast } }

                        UI.Typography {
                            anchors.centerIn: parent
                            theme: confirmModalRoot.theme
                            text: confirmModalRoot.cancelText
                            variant: "labelMedium"
                            font.pixelSize: Design.typeScale.bodyMedium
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
                        height: 42
                        radius: Design.radius.md
                        border.width: 0
                        color: confirmModalRoot.isDanger
                               ? (confirmActionMouse.containsMouse
                                  ? Qt.darker(confirmModalRoot.theme.getColor("error"), 1.12)
                                  : confirmModalRoot.theme.getColor("error"))
                               : (confirmActionMouse.containsMouse
                                  ? Qt.darker(confirmModalRoot.theme.getColor("primary"), 1.1)
                                  : confirmModalRoot.theme.getColor("primary"))

                        Behavior on color { ColorAnimation { duration: Design.motion.fast } }

                        UI.Typography {
                            anchors.centerIn: parent
                            theme: confirmModalRoot.theme
                            text: confirmModalRoot.confirmText
                            variant: "labelMedium"
                            font.pixelSize: Design.typeScale.bodyMedium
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
