import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.DBusMenu
import Quickshell.Wayland
import "../../../core/Activation.js" as Activation
import "../widgets"
import "../../../components/containers"
import "../../../components/ui" as UI
import "../../../design"

LayerWindow {
    id: trayMenuWindow

    focusPolicy: "none"

    property bool active: false
    visible: active || morphContainer.opacity > 0.01 || morphContainer.width > (collapsedWidth + 2)

    property var theme: UiDefaults.theme
    property real targetX: -1
    property var activeTrayItem: null

    property var activeSubMenuItem: null
    property real subMenuTargetY: 0

    Timer {
        id: subMenuCloseTimer
        interval: 350
        repeat: false
        onTriggered: activeSubMenuItem = null
    }

    readonly property alias subMenuCloseTimer: subMenuCloseTimer

    function openSubMenu(item, yCoord) {
        closeTimer.stop()
        subMenuCloseTimer.stop()
        activeSubMenuItem = item
        subMenuTargetY = yCoord
    }

    function closeSubMenu() {
        subMenuCloseTimer.restart()
    }

    property alias menuOpener: menuOpener
    property alias closeTimer: closeTimer
    property alias morphAnchorRef: morphAnchor

    function formatAppTitle(item) {
        if (!item)
            return "Application"
        var t = (item.title && item.title.trim() !== "") ? item.title : (item.id || "Application")
        t = t.replace(/_status_icon_\d+/i, "").replace(/_status_icon/i, "").replace(/_tray_\d+/i, "").replace(/_tray/i, "").replace(/[-_]/g, " ")
        t = t.split(" ").filter(Boolean).map(w => w.charAt(0).toUpperCase() + w.slice(1)).join(" ")
        return t || "Application"
    }

    readonly property int safeWidth: trayMenuWindow.width > 0 ? trayMenuWindow.width : 1920
    readonly property int expandedWidth: Tokens.panel.trayWidth
    readonly property int collapsedWidth: Tokens.panel.trayCollapsed
    readonly property int subMenuWidth: Tokens.panel.submenuWidth
    readonly property int expandedHeight: Math.min(500, (menuListView ? menuListView.contentHeight : 200) + 64)

    Timer {
        id: closeTimer
        interval: 220
        repeat: false
        onTriggered: {
            trayMenuWindow.active = false
            activeSubMenuItem = null
        }
    }

    Timer {
        id: openGuard
        interval: 20
        repeat: false
    }

    QsMenuOpener {
        id: menuOpener
        menu: trayMenuWindow.activeTrayItem ? trayMenuWindow.activeTrayItem.menu : null
    }

    QsMenuOpener {
        id: subMenuOpener
        menu: trayMenuWindow.activeSubMenuItem
    }

    function focusTrayApp(trayItem) {
        Activation.focus(ToplevelManager.toplevels.values, trayItem?.id || trayItem?.title)
    }

    onActiveChanged: {
        if (active) {
            openGuard.restart()
            closeTimer.stop()
            subMenuCloseTimer.stop()
        } else {
            activeSubMenuItem = null
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: trayMenuWindow.active
        onActivated: trayMenuWindow.active = false
    }

    MouseArea {
        id: backdropMouseArea
        anchors.fill: parent
        enabled: trayMenuWindow.active
        onClicked: {
            trayMenuWindow.active = false
            activeSubMenuItem = null
        }
    }

    readonly property int currentBarHeight: Tokens.preferences?.barHeight ?? Tokens.bar.height
    readonly property int hyprGap: Tokens.space.sm
    readonly property bool isBottomBar: Tokens.preferences?.barPosition === "bottom"

    margins {
        top: isBottomBar ? 0 : currentBarHeight
        bottom: isBottomBar ? currentBarHeight : 0
        left: 0
        right: 0
    }

    readonly property int popupTopY: isBottomBar ? Math.max(hyprGap, height - hyprGap - expandedHeight) : hyprGap

    Item {
        id: morphAnchor
        x: targetX > 0 ? Math.max(trayMenuWindow.expandedWidth + 10, Math.min(targetX, safeWidth - trayMenuWindow.subMenuWidth - hyprGap)) : (safeWidth - trayMenuWindow.subMenuWidth - hyprGap)
        y: popupTopY
        width: Tokens.space.hairline
        height: Tokens.space.hairline

        Rectangle {
            id: morphContainer
            anchors.right: parent.left
            anchors.top: parent.top
            width: trayMenuWindow.active ? trayMenuWindow.expandedWidth : trayMenuWindow.collapsedWidth
            height: trayMenuWindow.active ? trayMenuWindow.expandedHeight : collapsedWidth
            radius: trayMenuWindow.active ? Tokens.radius.panel : height / 2
            color: trayMenuWindow.theme.getColor("surface")
            clip: true
            opacity: (trayMenuWindow.active || width > (trayMenuWindow.collapsedWidth + 2)) ? 1.0 : 0.0

            Behavior on width {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.emphasized
                }
            }
            Behavior on height {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.emphasized
                }
            }
            Behavior on radius {
                NumberAnimation {
                    duration: Tokens.motion.fast
                    easing.type: Tokens.motion.emphasized
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: Tokens.motion.instant
                    easing.type: Tokens.motion.standard
                }
            }

            layer.enabled: Tokens.shadowsEnabled && trayMenuWindow.visible
            layer.effect: MultiEffect {
                shadowEnabled: trayMenuWindow.active
                shadowColor: Tokens.popupShadow
                shadowBlur: 1.0
                shadowVerticalOffset: Tokens.space.sm
            }

            MouseArea {
                id: contentMouseArea
                anchors.fill: parent
                hoverEnabled: true
                z: -1
                onEntered: {
                    trayMenuWindow.closeTimer.stop()
                }
                onPositionChanged: {
                    trayMenuWindow.closeTimer.stop()
                }
            }

            Column {
                id: contentColumn
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.topMargin: Tokens.space.compact
                anchors.bottomMargin: Tokens.space.compact
                anchors.leftMargin: Tokens.space.sm
                anchors.rightMargin: Tokens.space.sm
                spacing: Tokens.space.tight
                opacity: trayMenuWindow.active ? 1.0 : 0.0
                visible: opacity > 0.001

                Behavior on opacity {
                    NumberAnimation {
                        duration: Tokens.motion.fast
                        easing.type: Tokens.motion.standard
                    }
                }

                Item {
                    width: parent.width
                    height: Tokens.control.small

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Tokens.space.tight
                        anchors.rightMargin: Tokens.space.tight
                        spacing: Tokens.space.sm

                        IconImage {
                            width: Tokens.icon.md
                            height: Tokens.icon.md
                            Layout.alignment: Qt.AlignVCenter
                            source: {
                                if (!trayMenuWindow.activeTrayItem)
                                    return ""
                                var ic = trayMenuWindow.activeTrayItem.icon || ""
                                if (!ic)
                                    return ""
                                if (ic.startsWith("/") || ic.startsWith("file://") || ic.startsWith("image://") || ic.startsWith("qrc:/"))
                                    return ic
                                return "image://icon/" + ic
                            }
                        }

                        UI.Typography {
                            theme: trayMenuWindow.theme
                            text: trayMenuWindow.formatAppTitle(trayMenuWindow.activeTrayItem)
                            variant: "labelLarge"
                            font.bold: true
                            colorRole: "onSurface"
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: Tokens.space.hairline
                    color: trayMenuWindow.theme.getColor("outlineVariant")
                    opacity: 0.25
                }

                UI.AnimatedListView {
                    id: menuListView
                    width: parent.width
                    height: contentHeight
                    implicitHeight: contentHeight
                    spacing: Tokens.space.xs
                    defaultItemHeight: Tokens.list.trayRow
                    showPillOnlyOnHover: true
                    pillMargin: Tokens.space.micro
                    pillRadius: Tokens.radius.md
                    showBottomFade: false
                    pillColor: trayMenuWindow.theme.getColor("surfaceVariant")
                    model: menuOpener.children

                    delegate: TrayMenuItemDelegate {
                        width: menuListView.width
                        theme: trayMenuWindow.theme
                        itemModel: modelData
                        popupWindow: trayMenuWindow
                        menuOpener: menuOpener
                        isSubMenu: false
                        onHovered: (yPos, itemH) => {
                            menuListView.currentIndex = index
                            menuListView.hoverItem(index, yPos, itemH)
                        }
                        onUnhovered: menuListView.unhoverItem(index)
                    }
                }
            }
        }

        Corner {
            id: subMenuTopCorner
            cornerRadius: Tokens.radius.card
            anchors.bottom: subMenuContainer.top
            anchors.left: morphContainer.right
            anchors.leftMargin: -0.5
            alignBottom: true
            alignRight: false
            color: trayMenuWindow.theme.getColor("surface")
            visible: subMenuContainer.visible && subMenuContainer.width > 20 && subMenuContainer.y > 4
            z: 2
        }

        Corner {
            id: subMenuBottomCorner
            cornerRadius: Tokens.radius.card
            anchors.top: subMenuContainer.bottom
            anchors.left: morphContainer.right
            anchors.leftMargin: -0.5
            alignBottom: false
            alignRight: false
            color: trayMenuWindow.theme.getColor("surface")
            visible: subMenuContainer.visible && subMenuContainer.width > 20 && (subMenuContainer.y + subMenuContainer.height < morphContainer.height - 4)
            z: 2
        }

        Rectangle {
            id: subMenuContainer
            anchors.left: morphContainer.right
            anchors.leftMargin: -0.5
            y: Math.max(0, Math.min(morphContainer.height - height, trayMenuWindow.subMenuTargetY))
            width: (trayMenuWindow.active && Boolean(trayMenuWindow.activeSubMenuItem)) ? trayMenuWindow.subMenuWidth : 0
            height: (trayMenuWindow.active && Boolean(trayMenuWindow.activeSubMenuItem)) ? Math.min(Tokens.panel.submenuLimit, Math.max(Tokens.panel.submenuMin, (subMenuList ? subMenuList.contentHeight : 0) + Tokens.space.xl)) : 0
            radius: Tokens.radius.panel
            color: trayMenuWindow.theme.getColor("surface")
            clip: true
            opacity: width > 10 ? 1.0 : 0.0
            visible: opacity > 0.01
            z: 1

            Behavior on width {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.emphasized
                }
            }
            Behavior on height {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.emphasized
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: Tokens.motion.fast
                    easing.type: Tokens.motion.standard
                }
            }

            layer.enabled: Tokens.shadowsEnabled && trayMenuWindow.visible && subMenuContainer.opacity > 0.01
            layer.effect: MultiEffect {
                shadowEnabled: trayMenuWindow.active && subMenuContainer.opacity > 0.5
                shadowColor: Tokens.popupShadow
                shadowBlur: 1.0
                shadowVerticalOffset: Tokens.space.sm
            }

            Rectangle {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                width: parent.radius
                color: parent.color
                z: 0
            }

            MouseArea {
                id: subMenuMouseArea
                anchors.fill: parent
                hoverEnabled: true
                z: -1
                onEntered: {
                    trayMenuWindow.closeTimer.stop()
                    trayMenuWindow.subMenuCloseTimer.stop()
                }
                onPositionChanged: {
                    trayMenuWindow.closeTimer.stop()
                    trayMenuWindow.subMenuCloseTimer.stop()
                }
            }

            UI.AnimatedListView {
                id: subMenuList
                anchors.fill: parent
                anchors.topMargin: Tokens.space.compact
                anchors.bottomMargin: Tokens.space.compact
                anchors.leftMargin: Tokens.space.sm
                anchors.rightMargin: Tokens.space.sm
                height: contentHeight
                spacing: Tokens.space.xs
                defaultItemHeight: Tokens.list.trayRow
                showPillOnlyOnHover: true
                pillMargin: Tokens.space.micro
                pillRadius: Tokens.radius.md
                showBottomFade: false
                pillColor: trayMenuWindow.theme.getColor("surfaceVariant")
                model: subMenuOpener.children

                delegate: TrayMenuItemDelegate {
                    width: subMenuList.width
                    theme: trayMenuWindow.theme
                    itemModel: modelData
                    popupWindow: trayMenuWindow
                    menuOpener: subMenuOpener
                    isSubMenu: true
                    onHovered: (yPos, itemH) => {
                        subMenuList.currentIndex = index
                        subMenuList.hoverItem(index, yPos, itemH)
                    }
                    onUnhovered: subMenuList.unhoverItem(index)
                }
            }
        }
    }
}
