import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: listRoot

    property var wifiWindow
    property var theme: UiDefaults.theme
    spacing: Tokens.space.sm
    Layout.fillWidth: true
    Layout.fillHeight: true

    UI.SkeletonLoader {
        Layout.fillWidth: true
        theme: listRoot.theme
        count: 3
        itemHeight: Tokens.list.placeholder
        itemRadius: Tokens.radius.control
        iconSize: Tokens.icon.xl
        iconRadius: Tokens.radius.sm
        visible: wifiWindow && wifiWindow.wifiList.length === 0 && wifiWindow.isScanning
    }

    ColumnLayout {
        Layout.fillWidth: true
        visible: wifiWindow && wifiWindow.wifiList.length === 0 && !wifiWindow.isScanning
        spacing: Tokens.space.sm
        Layout.topMargin: Tokens.space.md

        IconImage {
            width: Tokens.icon.display
            height: Tokens.icon.display
            source: UiIcons.getIcon("wifi/wifi-off.svg")
            Layout.alignment: Qt.AlignHCenter
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: listRoot.theme.getColor("outline")
            }
        }

        UI.Typography {
            theme: listRoot.theme
            text: "No networks found"
            variant: "bodyMedium"
            font.bold: true
            colorRole: "outline"
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
        }
    }

    UI.AnimatedListView {
        id: wifiListView
        theme: listRoot.theme
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: wifiWindow && wifiWindow.wifiList.length > 0
        clip: true
        pillColor: listRoot.theme.getColor("surfaceVariant")
        pillRadius: Tokens.radius.card
        pillMargin: Tokens.space.xs
        defaultItemHeight: Tokens.list.wifiRow
        showPillOnlyOnHover: true
        spacing: Tokens.space.xs
        model: wifiWindow ? wifiWindow.wifiList : []
        delegate: WifiItemDelegate {
            parentListView: wifiListView
            wifiWindow: listRoot.wifiWindow
            theme: listRoot.theme
            onItemClicked: info => {
                if (info.active || !wifiWindow || wifiWindow.connectingSsid !== "")
                    return
                wifiWindow.connectTo(info.network)
            }
        }
    }
}
