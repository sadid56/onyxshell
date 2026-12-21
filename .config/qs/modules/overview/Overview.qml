import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../../components/containers"
import "../../components/ui" as UI
import "../../design"

LayerWindow {
    id: overview

    layerRole: "top"
    required property var theme
    required property var windowService
    required property var appService
    property bool active: false
    visible: active
    focusPolicy: active ? "exclusive" : "none"

    readonly property int gap: Design.space.lg
    readonly property int barInset: (Design.preferences?.barHeight ?? 40) + gap
    readonly property bool bottomBar: Design.preferences?.barPosition === "bottom"
    readonly property string query: search.text.trim().toLowerCase()
    readonly property var windows: active ? windowService.windows(false) : []

    readonly property var matches: {
        if (!query) return windows;
        return windows.filter(item => {
            if (!item.top) return false;
            const app = appService?.findApp(item.top.appId);
            return [item.top.title, item.top.appId, app?.name, String(item.workspace)]
                .some(field => field?.toLowerCase().includes(query));
        });
    }

    property int previewBudget: 0
    property string wallpaperUrl: ""

    onMatchesChanged: {
        previewBudget = 0;
    }

    onActiveChanged: {
        previewBudget = 0;
        if (!active) return;
        const output = Array.from(Quickshell.screens).find(s => s.name === Hyprland.focusedMonitor?.name);
        if (output) screen = output;
        search.text = "";
        grid.currentIndex = matches.length ? 0 : -1;
        grid.positionViewAtBeginning();
        Qt.callLater(() => { if (overview.active) search.forceFocus(); });
    }

    function moveSelection(delta) {
        if (!grid.count) return;
        grid.currentIndex = (grid.currentIndex + (delta % grid.count) + grid.count) % grid.count;
        grid.positionViewAtIndex(grid.currentIndex, GridView.Contain);
    }

    function activateWindow(top) {
        if (!top) return;
        active = false;
        top.activate();
    }

    // Spread capture setup across frames instead of opening every stream at once.
    FrameAnimation {
        running: overview.active && overview.previewBudget < grid.count
        onTriggered: overview.previewBudget += 2
    }

    FileView {
        id: wallpaper
        path: shellConfig.quickshellDir + "/current_wallpaper"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const path = text().trim();
            overview.wallpaperUrl = path ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "";
        }
    }

    Rectangle {
        anchors.fill: parent
        color: overview.theme.getColor("background")

        Image {
            anchors.fill: parent
            source: overview.active ? overview.wallpaperUrl : ""
            sourceSize.width: Math.min(1920, overview.width)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            opacity: status === Image.Ready ? 0.78 : 0
            Behavior on opacity { NumberAnimation { duration: Design.motion.fast } }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: overview.active = false
        }
    }

    Item {
        id: content
        anchors.fill: parent
        anchors.topMargin: overview.bottomBar ? overview.gap : overview.barInset
        anchors.bottomMargin: overview.bottomBar ? overview.barInset : overview.gap
        opacity: overview.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Design.motion.instant } }

        UI.Input {
            id: search
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Design.space.sm
            width: Math.min(380, parent.width - 2 * overview.gap)
            theme: overview.theme
            placeholder: "Search all windows…"
            onTextChanged: grid.currentIndex = overview.matches.length ? 0 : -1
            onEscapePressed: overview.active = false
            onReturnPressed: overview.activateWindow(overview.matches[grid.currentIndex]?.top)
            onLeftPressed: overview.moveSelection(-1)
            onRightPressed: overview.moveSelection(1)
            onUpPressed: overview.moveSelection(-grid.columns)
            onDownPressed: overview.moveSelection(grid.columns)
        }

        Item {
            id: viewport
            anchors.top: search.bottom
            anchors.topMargin: overview.gap
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(1, Math.min(1560, parent.width - 2 * overview.gap, parent.width * 0.84))

            GridView {
                id: grid
                anchors.centerIn: parent
                readonly property int capacity: Math.max(1, Math.min(5, Math.floor(viewport.width / 260)))
                readonly property int columns: Math.min(capacity, Math.max(1, Math.ceil(Math.sqrt(count))))
                readonly property int rows: Math.ceil(count / columns)
                cellWidth: Math.max(1, Math.floor(Math.min(600, viewport.width / columns)))
                cellHeight: Math.max(128, Math.floor(Math.min(cellWidth * 0.64, viewport.height / Math.max(1, Math.min(2, rows)))))
                width: columns * cellWidth
                height: Math.min(viewport.height, rows * cellHeight)
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                cacheBuffer: 0
                keyNavigationEnabled: false
                model: overview.matches
                onCountChanged: {
                    if (!count) currentIndex = -1;
                    else currentIndex = Math.max(0, Math.min(count - 1, currentIndex));
                }

                delegate: OverviewCard {
                    width: grid.cellWidth
                    height: grid.cellHeight
                    theme: overview.theme
                    app: overview.appService?.findApp(modelData.top?.appId)
                    selected: grid.currentIndex === index
                    ready: overview.active && (selected || index < overview.previewBudget)
                        && y + height > grid.contentY && y < grid.contentY + grid.height
                    onHovered: grid.currentIndex = index
                    onChosen: overview.activateWindow(modelData.top)
                }
            }

            UI.Typography {
                anchors.centerIn: parent
                visible: !grid.count
                theme: overview.theme
                variant: "titleMedium"
                text: overview.query ? "No matching windows" : "No open windows"
                style: Text.Outline
                styleColor: overview.theme.getColor("shadow")
            }
        }
    }

    Shortcut { sequence: "Escape"; enabled: overview.active; onActivated: overview.active = false }
    Shortcut { sequence: "Tab"; enabled: overview.active; onActivated: overview.moveSelection(1) }
    Shortcut { sequence: "Shift+Tab"; enabled: overview.active; onActivated: overview.moveSelection(-1) }
}
