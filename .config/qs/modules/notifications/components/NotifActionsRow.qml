import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../components/ui" as UI

Item {
    id: actionColWrapper
    Layout.fillWidth: true
    implicitHeight: cardItem.expanded ? (actionRow.implicitHeight + 6) : 0
    Layout.preferredHeight: implicitHeight
    clip: true
    opacity: cardItem.expanded ? 1.0 : 0.0

    property var cardItem
    property var theme

    Behavior on implicitHeight { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }

    // end-4 style side-by-side tonal icon action pills (Dismiss | Copy)
    RowLayout {
        id: actionRow
        anchors.top: parent.top
        anchors.topMargin: 6
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 6

        Rectangle {
            Layout.fillWidth: true
            height: 30
            radius: 10
            color: delMouse.containsMouse
                ? (actionColWrapper.theme ? Qt.alpha(actionColWrapper.theme.getColor("error"), 0.22) : "#4a2525")
                : (actionColWrapper.theme ? Qt.alpha(actionColWrapper.theme.getColor("surfaceVariant"), 0.72) : "#302d32")

            Behavior on color { ColorAnimation { duration: 120 } }

            UI.Icon {
                anchors.centerIn: parent
                size: 14
                icon: "actions/dismiss.svg"
                color: delMouse.containsMouse
                    ? (actionColWrapper.theme ? actionColWrapper.theme.getColor("error") : "#ffb4ab")
                    : (actionColWrapper.theme ? actionColWrapper.theme.getColor("onSurface") : "#e5e1e3")
            }

            MouseArea {
                id: delMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onClicked: actionColWrapper.cardItem.startDismiss()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 30
            radius: 10
            color: copyMouse.containsMouse
                ? (actionColWrapper.theme ? Qt.alpha(actionColWrapper.theme.getColor("primary"), 0.22) : "#3b3540")
                : (actionColWrapper.theme ? Qt.alpha(actionColWrapper.theme.getColor("surfaceVariant"), 0.72) : "#302d32")

            Behavior on color { ColorAnimation { duration: 120 } }

            UI.Icon {
                anchors.centerIn: parent
                size: 14
                icon: actionColWrapper.cardItem.copiedFeedback ? "actions/check.svg" : "actions/image-copy.svg"
                color: actionColWrapper.cardItem.copiedFeedback
                    ? (actionColWrapper.theme ? actionColWrapper.theme.getColor("primary") : "#ffb3b4")
                    : (actionColWrapper.theme ? actionColWrapper.theme.getColor("onSurface") : "#e5e1e3")
            }

            MouseArea {
                id: copyMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onClicked: {
                    var toCopy = (actionColWrapper.cardItem.summaryText + (actionColWrapper.cardItem.bodyText ? "\n" + actionColWrapper.cardItem.bodyText : "")).trim();
                    Quickshell.execDetached(["wl-copy", "--", toCopy]);
                    actionColWrapper.cardItem.copiedFeedback = true;
                    actionColWrapper.cardItem.feedbackTimer.restart();
                }
            }
        }
    }
}
