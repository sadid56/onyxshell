import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../../components/containers"
import "../../components/ui" as UI
import "../../core/SearchUtils.js" as SearchUtils
import "../../design"

LayerWindow {
    id: overview

    layerRole: "top"
    required property var theme
    required property var windowService
    required property var appService
    property bool active: false
    property string mode: "current" // "current" | "all"
    property int expandedMoveIndex: -1
    property bool keyboardNavigating: false
    visible: active
    focusPolicy: active ? "exclusive" : "none"

    readonly property bool isCurrentMode: mode !== "all"
    readonly property int gap: Design.space.lg
    readonly property int barInset: (Design.preferences?.barHeight ?? 40) + gap
    readonly property bool bottomBar: Design.preferences?.barPosition === "bottom"
    readonly property string query: search.text.trim().toLowerCase()
    readonly property var windows: active ? windowService.windows(isCurrentMode) : []

    readonly property var matches: SearchUtils.filterByFields(windows, query, item => {
        if (!item.top) return null;
        const app = appService?.findApp(item.top.appId);
        const fields = [item.top.title, item.top.appId, app?.name];
        if (!isCurrentMode) fields.push(item.workspace);
        return fields;
    })

    property int previewBudget: 0
    property string wallpaperUrl: ""

    onModeChanged: {
        expandedMoveIndex = -1;
        previewBudget = 0;
        search.text = "";
        grid.currentIndex = matches.length ? 0 : -1;
        grid.positionViewAtBeginning();
        if (active) Qt.callLater(() => { if (overview.active) search.forceFocus(); });
    }

    onMatchesChanged: {
        previewBudget = 0;
        if (expandedMoveIndex >= matches.length) expandedMoveIndex = -1;
    }

    onActiveChanged: {
        previewBudget = 0;
        expandedMoveIndex = -1;
        keyboardNavigating = false;
        if (!active) {
            windowService.clearPendingMoves();
            return;
        }
        const output = Array.from(Quickshell.screens).find(s => s.name === Hyprland.focusedMonitor?.name);
        if (output) screen = output;
        search.text = "";
        grid.currentIndex = matches.length ? 0 : -1;
        grid.positionViewAtBeginning();
        Qt.callLater(() => { if (overview.active) search.forceFocus(); });
    }

    function handleEscape() {
        if (expandedMoveIndex !== -1) {
            expandedMoveIndex = -1;
            return;
        }
        active = false;
    }

    function moveSelection(delta) {
        if (!grid.count) return;
        keyboardNavigating = true;
        expandedMoveIndex = -1;
        grid.currentIndex = (grid.currentIndex + (delta % grid.count) + grid.count) % grid.count;
        grid.positionViewAtIndex(grid.currentIndex, GridView.Contain);
    }

    function activateWindow(top) {
        if (!top) return;
        expandedMoveIndex = -1;
        active = false;
        top.activate();
    }

    function moveCardWindow(item, targetWorkspace) {
        if (!isCurrentMode || !item) return;
        const prevIndex = grid.currentIndex;
        expandedMoveIndex = -1;
        if (windowService.moveWindowToWorkspace(item.address, targetWorkspace)) {
            Qt.callLater(() => {
                if (!grid.count) grid.currentIndex = -1;
                else grid.currentIndex = Math.max(0, Math.min(grid.count - 1, prevIndex));
            });
        }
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
        clip: true

        Image {
            id: wallpaperBg
            anchors.fill: parent
            source: overview.wallpaperUrl
            cache: true
            sourceSize.width: Math.min(1920, overview.width > 0 ? overview.width : 1920)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
            layer.enabled: status === Image.Ready
        }

        MultiEffect {
            anchors.fill: wallpaperBg
            source: wallpaperBg
            visible: wallpaperBg.status === Image.Ready
            blurEnabled: true
            blur: 0.65
            blurMax: 48
            autoPaddingEnabled: false
            opacity: 0.92
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.alpha("#000000", 0.25)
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

        ColumnLayout {
            id: topControls
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Design.space.sm
            width: Math.min(420, parent.width - 2 * overview.gap)
            spacing: Design.space.xs

            UI.Input {
                id: search
                Layout.fillWidth: true
                theme: overview.theme
                placeholder: overview.isCurrentMode ? "Search current workspace…" : "Search all workspaces…"
                onTextChanged: {
                    overview.expandedMoveIndex = -1;
                    grid.currentIndex = overview.matches.length ? 0 : -1;
                }
                onEscapePressed: overview.handleEscape()
                onReturnPressed: overview.activateWindow(overview.matches[grid.currentIndex]?.top)
                onLeftPressed: overview.moveSelection(-1)
                onRightPressed: overview.moveSelection(1)
                onUpPressed: overview.moveSelection(-grid.columns)
                onDownPressed: overview.moveSelection(grid.columns)
            }

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                height: 26
                implicitWidth: hintText.implicitWidth + 20
                radius: height / 2
                color: Qt.alpha(overview.theme.getColor("surface"), 0.92)
                border.width: 1
                border.color: Qt.alpha(overview.theme.getColor("outlineVariant"), 0.35)

                UI.Typography {
                    id: hintText
                    anchors.centerIn: parent
                    theme: overview.theme
                    variant: "labelSmall"
                    font.weight: Font.Medium
                    colorRole: "onSurfaceVariant"
                    text: overview.isCurrentMode
                        ? "Workspace " + (Hyprland.focusedWorkspace?.id ?? 1) + " • Super+A for all workspaces"
                        : "All Workspaces • Super for current workspace"
                }
            }
        }

        Item {
            id: viewport
            anchors.top: topControls.bottom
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
                    z: overview.expandedMoveIndex === index ? 10 : 0
                    theme: overview.theme
                    app: overview.appService?.findApp(modelData.top?.appId)
                    selected: grid.currentIndex === index
                    ready: overview.active && (selected || index < overview.previewBudget)
                        && y + height > grid.contentY && y < grid.contentY + grid.height
                    allowMove: overview.isCurrentMode
                    showWorkspaceBadge: !overview.isCurrentMode
                    moveExpanded: overview.isCurrentMode && overview.expandedMoveIndex === index
                    onHovered: {
                        if (overview.keyboardNavigating) {
                            overview.keyboardNavigating = false;
                            return;
                        }
                        grid.currentIndex = index;
                    }
                    onChosen: overview.activateWindow(modelData.top)
                    onCloseRequested: {
                        if (overview.expandedMoveIndex === index) overview.expandedMoveIndex = -1;
                        modelData.top?.close();
                    }
                    onMoveExpandRequested: {
                        if (overview.isCurrentMode) overview.expandedMoveIndex = index;
                    }
                    onMoveCollapseRequested: {
                        if (overview.expandedMoveIndex === index) overview.expandedMoveIndex = -1;
                    }
                    onMoveToWorkspace: wsId => overview.moveCardWindow(modelData, wsId)
                }
            }

            UI.EmptyState {
                anchors.centerIn: parent
                width: Math.min(340, parent.width)
                visible: !grid.count
                theme: overview.theme
                searchQuery: overview.query
                defaultIcon: "system/app-window.svg"
                title: overview.query
                    ? "No matching windows"
                    : (overview.isCurrentMode ? "Workspace is empty" : "No open windows")
                subtitle: overview.query ? "Try a different keyword" : ""
            }
        }
    }

    Shortcut { sequence: "Escape"; enabled: overview.active; onActivated: overview.handleEscape() }
    Shortcut { sequence: "Tab"; enabled: overview.active; onActivated: overview.moveSelection(1) }
    Shortcut { sequence: "Shift+Tab"; enabled: overview.active; onActivated: overview.moveSelection(-1) }
}
