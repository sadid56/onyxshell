import QtQuick
import QtQuick.Layouts
import "../../design"

Item {
    id: skeletonRoot

    property var theme: UiDefaults.theme
    property int count: 4
    property int itemHeight: Tokens.list.placeholder
    property int itemRadius: Tokens.radius.control
    property bool showIcon: true
    property bool showRank: false
    property bool showSubtitle: true
    property bool showStats: false
    property int iconSize: Tokens.icon.display
    property int iconRadius: Tokens.radius.sm
    property int spacing: Tokens.space.xs
    property bool running: visible

    implicitHeight: columnLayout.implicitHeight
    implicitWidth: parent ? parent.width : Tokens.list.fallbackWidth

    SequentialAnimation on opacity {
        loops: Animation.Infinite
        running: Tokens.animated && skeletonRoot.running && skeletonRoot.visible
        NumberAnimation {
            from: 0.35
            to: 0.85
            duration: Tokens.motion.pulse
            easing.type: Tokens.motion.oscillate
        }
        NumberAnimation {
            from: 0.85
            to: 0.35
            duration: Tokens.motion.pulse
            easing.type: Tokens.motion.oscillate
        }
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
                    anchors.leftMargin: Tokens.space.compact
                    anchors.rightMargin: Tokens.space.compact
                    spacing: Tokens.space.sm

                    Rectangle {
                        visible: skeletonRoot.showRank
                        width: Tokens.icon.sm
                        height: Tokens.space.compact
                        radius: Tokens.radius.xs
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
                        spacing: Tokens.space.xs

                        Rectangle {
                            height: Tokens.space.compact
                            width: (index % 3 === 0) ? Tokens.list.skeletonMedium : ((index % 2 === 0) ? Tokens.list.skeletonShort : Tokens.list.skeletonLong)
                            radius: Tokens.radius.xs
                            color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.9)
                        }

                        Rectangle {
                            visible: skeletonRoot.showSubtitle
                            height: Tokens.list.skeletonCaption
                            width: Tokens.list.skeletonText
                            radius: Tokens.radius.xs
                            color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.5)
                        }
                    }

                    Rectangle {
                        visible: skeletonRoot.showStats
                        height: Tokens.space.compact
                        width: Tokens.list.skeletonBadge
                        radius: Tokens.radius.xs
                        color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.7)
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Rectangle {
                        visible: skeletonRoot.showStats
                        height: Tokens.space.compact
                        width: Tokens.icon.preview
                        radius: Tokens.radius.xs
                        color: Qt.alpha(skeletonRoot.theme.getColor("surfaceVariant"), 0.7)
                        Layout.alignment: Qt.AlignVCenter
                    }
                }
            }
        }
    }
}
