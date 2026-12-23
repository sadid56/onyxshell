import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: actionColWrapper
    Layout.fillWidth: true
    implicitHeight: cardItem.expanded ? (actionRow.implicitHeight + 6) : 0
    Layout.preferredHeight: implicitHeight
    clip: true
    enabled: cardItem.expanded
    opacity: cardItem.expanded ? 1.0 : 0.0

    property var cardItem
    property var theme: UiDefaults.theme
    Behavior on implicitHeight {
        NumberAnimation {
            duration: Tokens.motion.normal
            easing.type: Tokens.motion.enter
        }
    }
    Behavior on opacity {
        NumberAnimation {
            duration: Tokens.motion.fast
            easing.type: Tokens.motion.standard
        }
    }

    // end-4 style side-by-side tonal icon action pills (Dismiss | Copy)
    RowLayout {
        id: actionRow
        anchors.top: parent.top
        anchors.topMargin: Tokens.space.tight
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Tokens.space.tight

        Rectangle {
            Layout.fillWidth: true
            height: Tokens.control.chip
            radius: Tokens.radius.control
            color: delMouse.containsMouse ? Qt.alpha(actionColWrapper.theme.getColor("error"), 0.22) : Qt.alpha(actionColWrapper.theme.getColor("surfaceVariant"), 0.72)

            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.instant
                }
            }

            UI.Icon {
                anchors.centerIn: parent
                size: Tokens.icon.sm
                icon: "actions/dismiss.svg"
                color: delMouse.containsMouse ? actionColWrapper.theme.getColor("error") : actionColWrapper.theme.getColor("onSurface")
            }

            UI.ActionArea {
                id: delMouse
                label: "Dismiss notification"
                anchors.fill: parent
                onActivated: actionColWrapper.cardItem.startDismiss()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: Tokens.control.chip
            radius: Tokens.radius.control
            color: copyMouse.containsMouse ? Qt.alpha(actionColWrapper.theme.getColor("primary"), 0.22) : Qt.alpha(actionColWrapper.theme.getColor("surfaceVariant"), 0.72)

            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.instant
                }
            }

            UI.Icon {
                anchors.centerIn: parent
                size: Tokens.icon.sm
                icon: actionColWrapper.cardItem.copiedFeedback ? "actions/check.svg" : "actions/image-copy.svg"
                color: actionColWrapper.cardItem.copiedFeedback ? actionColWrapper.theme.getColor("primary") : actionColWrapper.theme.getColor("onSurface")
            }

            UI.ActionArea {
                id: copyMouse
                label: "Copy notification"
                anchors.fill: parent
                onActivated: {
                    var toCopy = (actionColWrapper.cardItem.summaryText + (actionColWrapper.cardItem.bodyText ? "\n" + actionColWrapper.cardItem.bodyText : "")).trim()
                    Quickshell.execDetached(["wl-copy", "--", toCopy])
                    actionColWrapper.cardItem.copiedFeedback = true
                    actionColWrapper.cardItem.feedbackTimer.restart()
                }
            }
        }
    }
}
