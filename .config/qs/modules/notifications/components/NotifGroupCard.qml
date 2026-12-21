import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "./"
import "../../../components/ui" as UI

Rectangle {
    id: groupCardRoot
    width: ListView.view ? ListView.view.width : (parent ? parent.width : 380)
    implicitHeight: groupMainCol.implicitHeight + 20
    height: implicitHeight
    radius: 16
    color: groupCardRoot.theme ? Qt.alpha(groupCardRoot.theme.getColor("surfaceVariant"), 0.45) : "#262528"
    clip: true

    property var theme
    property var groupData: modelData
    property var parentList
    property bool isExpanded: parentList ? parentList.isGroupExpanded(groupName) : false

    function toggleGroup() {
        var nextState = !isExpanded;
        if (parentList) parentList.setGroupExpanded(groupName, nextState);
        else isExpanded = nextState;
    }

    readonly property string groupName: groupData ? (groupData.appName || "Application") : "Application"
    readonly property string groupIcon: groupData ? (groupData.appIcon || "") : ""
    readonly property var groupItems: (groupData && groupData.items) ? groupData.items : []
    readonly property int groupCount: groupItems.length

    function getGroupAppIcon() {
        if (!groupIcon) return "file://" + shellConfig.defaultAppIcon;
        return groupIcon.indexOf("/") === 0 ? ("file://" + groupIcon) : groupIcon;
    }

    Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    ColumnLayout {
        id: groupMainCol
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 10
        spacing: 8

        // Header row (circular icon badge + app title + collapsed preview + count/chevron pill)
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                width: 36
                height: 36
                radius: 18
                color: groupCardRoot.theme ? Qt.alpha(groupCardRoot.theme.getColor("primaryContainer"), 0.55) : "#343238"
                Layout.alignment: Qt.AlignTop

                IconImage {
                    anchors.centerIn: parent
                    width: 20
                    height: 20
                    source: groupCardRoot.getGroupAppIcon()
                    onStatusChanged: {
                        if (status === Image.Error) source = "file://" + shellConfig.defaultAppIcon;
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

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
                        height: 22
                        implicitWidth: Math.max(28, expandPillRow.implicitWidth + 12)
                        radius: 11
                        color: expandPillMouse.containsMouse
                            ? (groupCardRoot.theme ? Qt.alpha(groupCardRoot.theme.getColor("surfaceVariant"), 0.95) : "#444248")
                            : (groupCardRoot.theme ? Qt.alpha(groupCardRoot.theme.getColor("surface"), 0.65) : "#1d1c1f")

                        Behavior on color { ColorAnimation { duration: 120 } }

                        RowLayout {
                            id: expandPillRow
                            anchors.centerIn: parent
                            spacing: 3

                            UI.Typography {
                                visible: groupCardRoot.groupCount > 1
                                theme: groupCardRoot.theme
                                text: String(groupCardRoot.groupCount)
                                variant: "labelSmall"
                                font.bold: true
                                colorRole: "onSurface"
                            }

                            UI.Icon {
                                size: 13
                                icon: "actions/chevron-down.svg"
                                color: groupCardRoot.theme ? groupCardRoot.theme.getColor("onSurface") : "#e5e1e3"
                                rotation: groupCardRoot.isExpanded ? 180 : 0
                                Behavior on rotation { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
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
                    spacing: 2

                    Repeater {
                        model: groupCardRoot.groupItems.slice(0, 2)

                        delegate: UI.Typography {
                            Layout.fillWidth: true
                            theme: groupCardRoot.theme
                            text: (modelData.summary || "Notification") + (modelData.body ? ("  " + modelData.body.replace(/\n/g, " ")) : "")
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
            spacing: 6
            visible: groupCardRoot.isExpanded
            opacity: groupCardRoot.isExpanded ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 160 } }

            Repeater {
                model: groupCardRoot.groupItems

                delegate: NotifCard {
                    Layout.fillWidth: true
                    theme: groupCardRoot.theme
                    notifItem: modelData
                    parentList: groupCardRoot.parentList
                    onDismissRequested: {
                        if (modelData.rawNotif && typeof modelData.rawNotif.dismiss === "function") {
                            modelData.rawNotif.dismiss();
                        }
                    }
                }
            }
        }
    }
}
