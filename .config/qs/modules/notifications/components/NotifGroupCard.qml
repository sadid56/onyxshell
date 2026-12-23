import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "./"
import "../../../components/ui" as UI
import "../../../design"

Rectangle {
    id: groupCardRoot
    width: ListView.view ? ListView.view.width : (parent ? parent.width : Tokens.panel.width)
    implicitHeight: groupMainCol.implicitHeight + Tokens.space.xl
    height: implicitHeight
    radius: Tokens.radius.panel
    color: Qt.alpha(groupCardRoot.theme.getColor("surfaceVariant"), 0.45)
    clip: true

    property var theme: UiDefaults.theme
    property var groupData: modelData
    property var parentList
    property bool isExpanded: parentList ? parentList.isGroupExpanded(groupName) : false

    function toggleGroup() {
        var nextState = !isExpanded
        if (parentList)
            parentList.setGroupExpanded(groupName, nextState)
        else
            isExpanded = nextState
    }

    readonly property string groupName: groupData ? (groupData.appName || "Application") : "Application"
    readonly property string groupIcon: groupData ? (groupData.appIcon || "") : ""
    readonly property var groupItems: (groupData && groupData.items) ? groupData.items : []
    readonly property int groupCount: groupItems.length

    function getGroupAppIcon() {
        var raw = groupIcon
        if (!raw && groupItems && groupItems.length > 0) {
            for (var i = 0; i < groupItems.length; i++) {
                var it = groupItems[i]
                if (!it)
                    continue
                if (it.appIcon) {
                    raw = String(it.appIcon)
                    break
                }
                if (it.image) {
                    raw = String(it.image)
                    break
                }
            }
        }
        if (!raw)
            return UiIcons.defaultAppIcon
        if (raw.indexOf("file://") === 0 || raw.indexOf("image://") === 0 || raw.indexOf("http") === 0)
            return raw
        if (raw.indexOf("/") === 0)
            return "file://" + raw
        var resolved = Quickshell.iconPath(raw, true)
        return resolved ? resolved : raw
    }

    Behavior on height {
        NumberAnimation {
            duration: Tokens.motion.normal
            easing.type: Tokens.motion.enter
        }
    }

    ColumnLayout {
        id: groupMainCol
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.space.compact
        spacing: Tokens.space.sm

        // Header row (circular icon badge + app title + collapsed preview + count/chevron pill)
        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.compact

            Rectangle {
                width: Tokens.notification.avatar
                height: Tokens.notification.avatar
                radius: height / 2
                color: Qt.alpha(groupCardRoot.theme.getColor("primaryContainer"), 0.55)
                Layout.alignment: Qt.AlignTop

                Image {
                    anchors.centerIn: parent
                    width: Tokens.icon.lg
                    height: Tokens.icon.lg
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    asynchronous: true
                    source: groupCardRoot.getGroupAppIcon()
                    onStatusChanged: {
                        if (status === Image.Error && source !== UiIcons.defaultAppIcon)
                            source = UiIcons.defaultAppIcon
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.space.micro

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.space.tight

                    UI.Typography {
                        Layout.fillWidth: true
                        theme: groupCardRoot.theme
                        text: groupCardRoot.groupName
                        variant: "labelMedium"
                        font.bold: true
                        colorRole: groupCardRoot.isExpanded ? "onSurface" : "onSurfaceVariant"
                        elide: Text.ElideRight
                    }

                    // end-4 style combined count + rotating chevron pill
                    Rectangle {
                        height: Tokens.control.tiny
                        implicitWidth: Math.max(Tokens.control.button, expandPillRow.implicitWidth + Tokens.space.md)
                        radius: height / 2
                        color: expandPillMouse.containsMouse ? Qt.alpha(groupCardRoot.theme.getColor("surfaceVariant"), 0.95) : Qt.alpha(groupCardRoot.theme.getColor("surface"), 0.65)

                        Behavior on color {
                            ColorAnimation {
                                duration: Tokens.motion.instant
                            }
                        }

                        RowLayout {
                            id: expandPillRow
                            anchors.centerIn: parent
                            spacing: Tokens.space.xs

                            UI.Typography {
                                visible: groupCardRoot.groupCount > 1
                                theme: groupCardRoot.theme
                                text: String(groupCardRoot.groupCount)
                                variant: "labelSmall"
                                font.bold: true
                                colorRole: "onSurface"
                            }

                            UI.Icon {
                                size: Tokens.icon.sm
                                icon: "actions/chevron-down.svg"
                                color: groupCardRoot.theme.getColor("onSurface")
                                rotation: groupCardRoot.isExpanded ? 180 : 0
                                Behavior on rotation {
                                    NumberAnimation {
                                        duration: Tokens.motion.normal
                                        easing.type: Tokens.motion.enter
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: expandPillMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: groupCardRoot.toggleGroup()
                        }
                    }
                }

                // Collapsed inline preview of up to 2 notifications (end-4 style)
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: !groupCardRoot.isExpanded
                    spacing: Tokens.space.micro

                    Repeater {
                        model: groupCardRoot.groupItems.slice(0, 2)

                        delegate: UI.Typography {
                            Layout.fillWidth: true
                            theme: groupCardRoot.theme
                            text: (modelData.summary || "Notification") + (modelData.body ? (" — " + modelData.body.replace(/\n/g, " ")) : "")
                            variant: "bodySmall"
                            colorRole: "onSurface"
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }
                    }
                }
            }
        }

        // Expanded notification cards
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.tight
            visible: groupCardRoot.isExpanded
            opacity: groupCardRoot.isExpanded ? 1.0 : 0.0
            Behavior on opacity {
                NumberAnimation {
                    duration: Tokens.motion.fast
                }
            }

            Repeater {
                model: groupCardRoot.groupItems

                delegate: NotifCard {
                    Layout.fillWidth: true
                    theme: groupCardRoot.theme
                    notifItem: modelData
                    parentList: groupCardRoot.parentList
                    onDismissRequested: {
                        if (modelData.rawNotif && typeof modelData.rawNotif.dismiss === "function") {
                            modelData.rawNotif.dismiss()
                        }
                    }
                }
            }
        }
    }
}
