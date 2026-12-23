import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

Item {
    id: appItemRoot
    width: parent ? parent.width : Tokens.panel.launcherWidth - 2 * Tokens.space.xl
    height: Tokens.list.row
    opacity: 1.0

    property var appItem: model
    property bool isSelected: false
    property var theme: UiDefaults.theme
    signal clicked
    signal hovered(real yPos, real itemHeight)
    signal unhovered

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        z: 3
        onEntered: appItemRoot.hovered(appItemRoot.y, appItemRoot.height)
        onExited: appItemRoot.unhovered()
        onClicked: appItemRoot.clicked()
    }

    function getCategoriesText(cats) {
        if (!cats)
            return ""
        if (Array.isArray(cats))
            return cats.join(" • ")
        if (typeof cats === "object" && cats.count !== undefined) {
            var arr = []
            for (var i = 0; i < cats.count; i++) {
                var val = cats.get(i)
                if (typeof val === "string")
                    arr.push(val)
                else if (val && val.value)
                    arr.push(val.value)
            }
            return arr.join(" • ")
        }
        return String(cats)
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.space.inset
        anchors.rightMargin: Tokens.space.inset
        spacing: Tokens.space.inset
        z: 2

        Rectangle {
            width: Tokens.list.avatar
            height: Tokens.list.avatar
            radius: height / 2
            color: appItemRoot.isSelected ? Qt.alpha(appItemRoot.theme.getColor("onSecondaryContainer"), 0.15) : Qt.alpha(appItemRoot.theme.getColor("surfaceVariant"), 0.70)
            clip: true
            Layout.alignment: Qt.AlignVCenter
            opacity: 1.0

            Behavior on color {
                ColorAnimation {
                    duration: Tokens.motion.fast
                }
            }

            IconImage {
                anchors.centerIn: parent
                width: Tokens.icon.xl
                height: Tokens.icon.xl
                opacity: 1.0
                asynchronous: false
                source: UiIcons.getAppIcon(appItem?.icon)
                onStatusChanged: {
                    if (status === Image.Error && String(source) !== UiIcons.defaultAppIcon) {
                        source = UiIcons.defaultAppIcon
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.micro
            Layout.alignment: Qt.AlignVCenter

            UI.Typography {
                theme: appItemRoot.theme
                text: (appItem && appItem.name) ? appItem.name : ""
                variant: "bodyMedium"
                font.bold: true
                colorRole: appItemRoot.isSelected ? "onSecondaryContainer" : "onSurface"
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            UI.Typography {
                theme: appItemRoot.theme
                text: (appItem && appItem.description) ? appItem.description : getCategoriesText(appItem ? appItem.categories : null)
                variant: "labelSmall"
                colorRole: appItemRoot.isSelected ? "onSecondaryContainer" : "onSurfaceVariant"
                elide: Text.ElideRight
                Layout.fillWidth: true
                visible: text !== ""
                opacity: appItemRoot.isSelected ? 0.85 : 0.65
            }
        }
    }
}
