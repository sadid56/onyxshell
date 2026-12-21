import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import "../../../components/ui" as UI
import "../../../design"

ColumnLayout {
    id: listRoot

    property var wifiWindow
    property var theme: rootTheme
    spacing: Design.space.sm
    Layout.fillWidth: true
    Layout.fillHeight: true

    UI.SkeletonLoader {
        Layout.fillWidth: true
        theme: listRoot.theme
        count: 3
        itemHeight: 44
        itemRadius: 10
        iconSize: Design.icon.xl
        iconRadius: 8
        visible: wifiWindow && wifiWindow.wifiList.length === 0 && wifiWindow.isScanning
    }

    ColumnLayout {
        Layout.fillWidth: true
        visible: wifiWindow && wifiWindow.wifiList.length === 0 && !wifiWindow.isScanning
        spacing: Design.space.sm
        Layout.topMargin: Design.space.md

        IconImage {
            width: 32
            height: 32
            source: shellConfig.getIcon("wifi/wifi-off.svg")
            Layout.alignment: Qt.AlignHCenter
            layer.enabled: true
            layer.effect: MultiEffect { colorization: 1.0; colorizationColor: listRoot.theme.getColor("outline") }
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
        pillRadius: 14
        pillMargin: 4
        defaultItemHeight: 46
        showPillOnlyOnHover: true
        spacing: Design.space.xs
        model: wifiWindow ? wifiWindow.wifiList : []
        delegate: WifiItemDelegate {
            parentListView: wifiListView
            wifiWindow: listRoot.wifiWindow
            theme: listRoot.theme
            onItemClicked: info => {
                if (info.active || !wifiWindow || wifiWindow.connectingSsid !== "") return;
                wifiWindow.connectTo(info.network);
            }
        }
    }
}
