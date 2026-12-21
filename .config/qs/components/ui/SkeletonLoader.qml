import QtQuick
import QtQuick.Layouts
import "../../design"

Item {
    id: skeletonRoot

    property var theme: rootTheme
    property int count: 4
    property int itemHeight: 44
    property int itemRadius: 10
    property bool showIcon: true
    property bool showRank: false
    property bool showSubtitle: true
    property bool showStats: false
    property int iconSize: Design.icon.display
    property int iconRadius: 8
    property int spacing: Design.space.xs
    property bool running: visible

    implicitHeight: columnLayout.implicitHeight
    implicitWidth: parent ? parent.width : 200

    SequentialAnimation on opacity {
        loops: Animation.Infinite
        running: Design.animated && skeletonRoot.running && skeletonRoot.visible
        NumberAnimation { from: 0.35; to: 0.85; duration: Design.motion.pulse; easing.type: Easing.InOutQuad }
        NumberAnimation { from: 0.85; to: 0.35; duration: Design.motion.pulse; easing.type: Easing.InOutQuad }
    }

    Column {
        id: columnLayout
        anchors.fill: parent
        spacing: skeletonRoot.spacing

        Repeater {
            model: skeletonRoot.count

            Rectangle {
                width: skeletonRoot.width
                height: skeletonRoot.itemHeight
                radius: skeletonRoot.itemRadius
                color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.3)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Design.space.compact
                    anchors.rightMargin: Design.space.compact
                    spacing: Design.space.sm

                    Rectangle {
                        visible: skeletonRoot.showRank
                        width: 14
                        height: 10
                        radius: Design.radius.xs
                        color: Qt.alpha(skeletonRoot.theme.getColor("outline"), 0.4)
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Rectangle {
                        visible: skeletonRoot.showIcon
                        width: skeletonRoot.iconSize
                        height: skeletonRoot.iconSize
                        radius: skeletonRoot.iconRadius
                        color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.85)
                        Layout.alignment: Qt.AlignVCenter
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: Design.space.xs

                        Rectangle {
                            height: 10
                            width: (index % 3 === 0) ? 110 : ((index % 2 === 0) ? 80 : 130)
                            radius: Design.radius.xs
                            color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.9)
                        }

                        Rectangle {
                            visible: skeletonRoot.showSubtitle
                            height: 7
                            width: 60
                            radius: Design.radius.xs
                            color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.5)
                        }
                    }

                    Rectangle {
                        visible: skeletonRoot.showStats
                        height: 10
                        width: 38
                        radius: Design.radius.xs
                        color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.7)
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Rectangle {
                        visible: skeletonRoot.showStats
                        height: 10
                        width: 48
                        radius: Design.radius.xs
                        color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.7)
                        Layout.alignment: Qt.AlignVCenter
                    }
                }
            }
        }
    }
}
