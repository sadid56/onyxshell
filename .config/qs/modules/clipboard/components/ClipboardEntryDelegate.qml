import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: delegateWrapper

    property var theme: rootTheme
    property var clipService
    property var rawEntryData: ""
    property bool isSelected: false

    width: parent ? parent.width : 480
    height: 52
    z: 1

    readonly property string entryText: (rawEntryData !== undefined && rawEntryData !== null) ? String(rawEntryData) : ""
    property bool isImage: (clipService && clipService.isImageEntry(entryText)) || entryText.indexOf("[[ binary data") !== -1
    property string imageSource: (isImage && clipService) ? clipService.getImagePreview(entryText) : ""
    property string cleanDisplay: {
        var t = entryText.indexOf("\t") !== -1 ? entryText.substring(entryText.indexOf("\t") + 1) : entryText;
        t = t.replace(/\r?\n|\r/g, " ").trim();
        if (t.indexOf("[[ binary data") !== -1) {
            var match = t.match(/\[\[ binary data (?:[\d.]+\s*\w+)?\s*(\w+)?\s*([\dx]+)? \]\]/);
            var res = match && match[2] ? match[2] : "";
            var fmt = match && match[1] ? match[1].toUpperCase() : "PNG";
            return res ? ("Image • " + fmt + " (" + res + ")") : ("Image • " + fmt);
        }
        return t;
    }
    property bool isPinned: clipService ? clipService.isPinned(entryText) : false

    readonly property bool isHovered: mouseArea.containsMouse || (typeof pinMouse !== "undefined" && pinMouse.containsMouse) || (typeof deleteMouse !== "undefined" && deleteMouse.containsMouse)

    signal itemClicked()
    signal hovered(real yPos, real itemHeight)
    signal unhovered()
    signal pinRequested()
    signal deleteRequested()

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        z: 1
        onEntered: delegateWrapper.hovered(delegateWrapper.y, delegateWrapper.height)
        onExited: {
            if (!pinMouse.containsMouse && !deleteMouse.containsMouse) {
                delegateWrapper.unhovered();
            }
        }
        onClicked: delegateWrapper.itemClicked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Design.space.inset
        anchors.rightMargin: Design.space.inset
        spacing: Design.space.md
        z: 2

        ClippingRectangle {
            id: imgContainer
            width: 38
            height: 38
            radius: Design.radius.sm
            color: delegateWrapper.isSelected
                ? Qt.alpha(delegateWrapper.theme.getColor("onSecondaryContainer"), 0.15)
                : Qt.alpha(delegateWrapper.theme.getColor("surfaceVariant"), 0.70)
            Layout.alignment: Qt.AlignVCenter

            Image {
                id: clipImg
                anchors.fill: parent
                source: delegateWrapper.imageSource
                visible: delegateWrapper.isImage && delegateWrapper.imageSource !== ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
            }

            IconImage {
                anchors.centerIn: parent
                width: 18
                height: 18
                source: shellConfig.getIcon(delegateWrapper.isImage ? "actions/image.svg" : "actions/image-copy.svg")
                visible: !delegateWrapper.isImage || delegateWrapper.imageSource === ""
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: delegateWrapper.isSelected
                        ? delegateWrapper.theme.getColor("onSecondaryContainer")
                        : delegateWrapper.theme.getColor("onSurfaceVariant")
                }
            }
        }

        UI.Typography {
            theme: delegateWrapper.theme
            Layout.fillWidth: true
            text: delegateWrapper.cleanDisplay
            variant: "bodyMedium"
            colorRole: delegateWrapper.isSelected ? "onSecondaryContainer" : "onSurface"
            elide: Text.ElideRight
            maximumLineCount: 1
            Layout.alignment: Qt.AlignVCenter
        }

        RowLayout {
            spacing: (delegateWrapper.isSelected || delegateWrapper.isHovered) ? 4 : 0
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
                id: pinBtn
                Layout.preferredWidth: (delegateWrapper.isPinned || delegateWrapper.isSelected || delegateWrapper.isHovered) ? 28 : 0
                Layout.preferredHeight: 28
                width: Layout.preferredWidth
                height: 28
                radius: height / 2
                clip: true
                z: 10
                color: {
                    if (pinMouse.containsMouse)
                        return Qt.alpha(delegateWrapper.theme.getColor("primary"), 0.25);
                    if (delegateWrapper.isPinned)
                        return Qt.alpha(delegateWrapper.theme.getColor("primary"), 0.15);
                    return "transparent";
                }
                opacity: (delegateWrapper.isPinned || delegateWrapper.isSelected || delegateWrapper.isHovered) ? 1.0 : 0.0
                Layout.alignment: Qt.AlignVCenter

                Behavior on Layout.preferredWidth { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
                Behavior on opacity { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.standard } }
                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                IconImage {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    source: shellConfig.getIcon(delegateWrapper.isPinned ? "actions/pin-filled.svg" : "actions/pin.svg")
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: delegateWrapper.isPinned
                            ? delegateWrapper.theme.getColor("primary")
                            : delegateWrapper.theme.getColor("onSurfaceVariant")
                    }
                }

                MouseArea {
                    id: pinMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: delegateWrapper.hovered(delegateWrapper.y, delegateWrapper.height)
                    onExited: {
                        if (!mouseArea.containsMouse && !deleteMouse.containsMouse) {
                            delegateWrapper.unhovered();
                        }
                    }
                    onClicked: mouse => {
                        mouse.accepted = true;
                        delegateWrapper.pinRequested();
                    }
                }
            }

            Rectangle {
                id: deleteBtn
                Layout.preferredWidth: (delegateWrapper.isSelected || delegateWrapper.isHovered) ? 28 : 0
                Layout.preferredHeight: 28
                width: Layout.preferredWidth
                height: 28
                radius: height / 2
                clip: true
                z: 10
                color: deleteMouse.containsMouse
                    ? Qt.alpha(delegateWrapper.theme.getColor("error"), 0.25)
                    : "transparent"
                opacity: (delegateWrapper.isSelected || delegateWrapper.isHovered) ? 1.0 : 0.0
                Layout.alignment: Qt.AlignVCenter

                Behavior on Layout.preferredWidth { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
                Behavior on opacity { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.standard } }
                Behavior on color { ColorAnimation { duration: Design.motion.instant } }

                IconImage {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    source: shellConfig.getIcon("system/trash.svg")
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: deleteMouse.containsMouse
                            ? delegateWrapper.theme.getColor("error")
                            : delegateWrapper.theme.getColor("onSurfaceVariant")
                    }
                }

                MouseArea {
                    id: deleteMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: delegateWrapper.hovered(delegateWrapper.y, delegateWrapper.height)
                    onExited: {
                        if (!mouseArea.containsMouse && !pinMouse.containsMouse) {
                            delegateWrapper.unhovered();
                        }
                    }
                    onClicked: mouse => {
                        mouse.accepted = true;
                        delegateWrapper.deleteRequested();
                    }
                }
            }
        }
    }
}
