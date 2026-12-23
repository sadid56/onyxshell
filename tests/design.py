"""Headless Qt smoke test for shell controls. Requires PySide6."""
import os
import shutil
from pathlib import Path
from tempfile import TemporaryDirectory

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
os.environ.setdefault("QSG_RHI_BACKEND", "software")

from PySide6.QtCore import QObject, QPointF, QUrl, Qt
from PySide6.QtGui import QGuiApplication, QFontDatabase
from PySide6.QtQml import QQmlApplicationEngine, QQmlComponent
from PySide6.QtQuick import QQuickWindow
from PySide6.QtTest import QTest

ROOT = Path(__file__).resolve().parents[1] / ".config/qs"

SCENE = b"""
import QtQuick
import "design"
import "modules/settings"
import "modules/overview"
import "services"
import Quickshell.Wayland
import Quickshell
import "components/ui" as UI
import "modules/settings/components" as Settings

Window {
    id: test
    width: 560
    height: 600
    visible: true
    property int count: 0
    property bool available: true
    property int level: 10
    property bool animated: true
    property int base: 12
    property int rounding: 20
    readonly property int timing: Tokens.motion.normal
    readonly property int cardRadius: Tokens.radius.card
    readonly property int labelSize: label.font.pixelSize
    property QtObject settings: QtObject {
        property bool animationsEnabled: test.animated
        property int fontSize: test.base
        property int cornerRadius: test.rounding
    }
    Binding { target: Tokens; property: "preferences"; value: test.settings }
    UiPalette { id: customTheme; colors: ({primary: test.animated ? "#234567" : "#654321"}) }
    Binding { target: UiDefaults; property: "theme"; value: customTheme }
    readonly property string accent: label.theme.getColor("primary")
    readonly property string iconPath: UiIcons.getAppIcon("terminal")
    Column {
        width: parent.width
        UI.Typography { id: label; variant: "labelLarge"; text: "Sample" }
        UI.Button { enabled: test.available; text: "Press"; onClicked: test.count++ }
        UI.IconButton { accessibleName: "Test" }
        UI.Slider { id: slider; width: parent.width; value: test.level; onMoved: val => test.level = val }
        UI.Input { width: parent.width }
        Settings.SettingSwitchRow { width: parent.width; title: "Enabled" }
        Settings.SettingStepperRow { width: parent.width; title: "Level" }
        Settings.SettingSegmentRow {
            width: parent.width
            options: [{ label: "A", value: 1 }, { label: "B", value: 2 }]
        }
    }
    SettingsWindow {
        id: panel
        anchors.fill: parent
        visible: active
        settingsService: null
    }
    readonly property bool compact: panel.compact
    function openTab(index: int) { panel.active = true; panel.activeTab = index; }
    property int chosen: -1
    property int closed: -1
    readonly property int captures: Quickshell.captures
    readonly property int results: overview.matches.length
    readonly property bool showing: overview.active

    Overview {
        id: overview
        anchors.fill: parent
        theme: UiDefaults.theme
        appService: QtObject { function findApp(id) { return { name: id }; } }
        windowService: WindowService { id: sharedWindows }
    }
    Component.onCompleted: {
        const rows = [];
        for (let i = 0; i < 25; i++) {
            rows.push({
                client: { address: (i + 1).toString(16), handle: { workspace: { id: i === 24 ? -1 : i + 1 } } },
                title: "Editor " + i, appId: i === 3 ? "Music" : "Code",
                activate: () => test.chosen = i, close: () => test.closed = i
            });
        }
        ToplevelManager.toplevels = { values: rows };
    }
    readonly property int localCount: sharedWindows.windows(true).length
    function showOverview(mode) { panel.active = false; overview.mode = mode || "all"; overview.active = true; }
    function focusSlider() { slider.forceActiveFocus(); }
}
"""


def find_control(item, label):
    if item.property("accessibleName") == label:
        return item
    for child in item.childItems():
        result = find_control(child, label)
        if result is not None:
            return result


def check_components(app, path, scene):
    """Create controls without a ShellRoot, global ids or application services."""
    isolated = Path(path) / "isolated"
    for folder in ("components", "design", "modules/bar", "modules/power_menu", "utils", "theme"):
        shutil.copytree(ROOT / folder, isolated / folder)
    (isolated / "core").mkdir()
    shutil.copy(ROOT / "core/DistroLogo.qml", isolated / "core")
    (isolated / "assets").symlink_to(scene / "assets", target_is_directory=True)
    # Replace the compositor window while exercising the actual popup contents.
    (isolated / "components/containers/LayerWindow.qml").write_text("""
        import QtQuick
        Window {
            property bool fillScreen: true
            property string exclusionPolicy
            property int exclusiveZone
            property string focusPolicy
            property int implicitWidth
            property int implicitHeight
            component Edges: QtObject {
                property bool top
                property bool bottom
                property bool left
                property bool right
            }
            component Insets: QtObject { property int top; property int bottom; property int left; property int right }
            property Edges anchors: Edges {}
            property Insets margins: Insets {}
            width: implicitWidth || 640
            height: implicitHeight || 480
        }
    """)
    engine = QQmlApplicationEngine()
    engine.addImportPath(path)
    warnings = []
    engine.warnings.connect(lambda errors: warnings.extend(e.toString() for e in errors))
    props = {
        "ActionArea": {"label": "Activate"},
        "Button": {"text": "Open", "icon": "actions/search.svg"},
        "Icon": {"icon": "actions/check.svg"},
        "ScreenCorners": {"isFullscreen": True},
        "Theme": {"colorsJsonPath": "colors.json"},
    }
    files = sorted((isolated / "components").rglob("*.qml"))
    files.extend(sorted((isolated / "modules/bar/widgets").glob("*.qml")))
    files.append(isolated / "theme/Theme.qml")
    files.append(isolated / "modules/power_menu/PowerMenuPopup.qml")
    bar_scene = isolated / "TestBar.qml"
    bar_scene.write_text("""
        import QtQuick
        import "modules/bar"
        import "modules/bar/widgets" as Widgets
        Bar {
            id: bar
            width: 1440
            property bool recording: false
            property int opens: 0
            onCalendarRequested: opens++
            statusIndicators: Widgets.BarStatusIndicators {
                objectName: "indicators"
                showRecording: bar.recording
            }
        }
    """)
    files.append(bar_scene)
    for file in files:
        if file.stem == "LayerWindow":
            continue
        component = QQmlComponent(engine, QUrl.fromLocalFile(str(file)))
        assert component.isReady(), (file.name, component.errorString())
        obj = component.createWithInitialProperties(props.get(file.stem, {}))
        assert obj is not None, (file.name, component.errorString())
        app.processEvents()
        if file.stem == "Icon":
            assert obj.property("resolvedSource").endswith("/assets/icons/actions/check.svg")
            for source in ("image://icon/sample", "file:///tmp/test.svg", "qrc:/icons/test.svg"):
                obj.setProperty("icon", source)
                assert obj.property("resolvedSource") == source
        elif file.stem == "Clock":
            obj.setProperty("use24h", False)
            assert obj.property("implicitWidth") > 0
        elif file.stem == "OsdPopup":
            obj.showVolume(75, False)
            assert obj.property("ratio") == 0.5
            obj.showBrightness(60)
            assert obj.property("ratio") == 0.6
            obj.showNightLight(45, False)
            assert obj.property("ratio") == 0
        elif file.stem == "ConfirmationModal":
            results = []
            obj.confirmed.connect(lambda: results.append(True))
            obj.cancelled.connect(lambda: results.append(False))
            obj.ask({"title": "Test"})
            obj.confirm()
            obj.cancel()
            obj.ask({"title": "Test again"})
            obj.cancel()
            assert results == [True, False]
        elif file.stem == "PowerMenuPopup":
            # The view only emits a signal. No system service is connected here.
            actions = []
            obj.actionRequested.connect(actions.append)
            obj.setProperty("suspendSupported", False)
            obj.executePowerAction("suspend")
            obj.executePowerAction("unknown")
            obj.executePowerAction("lock")
            assert actions == ["lock"]
        elif file.stem == "TestBar":
            indicators = obj.findChild(QObject, "indicators")
            assert indicators and not indicators.property("visible")
            obj.setProperty("recording", True)
            QTest.qWait(40)
            assert indicators.property("visible")
            QTest.mouseClick(obj, Qt.LeftButton, Qt.NoModifier, QPointF(obj.width()/2, 20).toPoint())
            assert obj.property("opens") == 1
        elif file.stem == "Theme":
            assert obj.getColor("primary")
            obj.setProperty("colors", {"primary": "#123456"})
            assert obj.getColor("primary") == "#123456"
        app.processEvents()
        assert not warnings, (file.name, warnings)
        obj.deleteLater()
        QTest.qWait(1)
    assert not warnings, warnings


def run():
    app = QGuiApplication([])
    with TemporaryDirectory() as path:
        widgets = Path(path) / "Quickshell/Widgets"
        widgets.mkdir(parents=True)
        (widgets / "qmldir").write_text("module Quickshell.Widgets\nIconImage 1.0 IconImage.qml\n")
        (widgets / "IconImage.qml").write_text("import QtQuick\nImage {}\n")

        scene = Path(path) / "qs"
        scene.mkdir()
        (scene / "assets").symlink_to(ROOT / "assets", target_is_directory=True)
        for folder in ("components", "core", "design", "modules/settings", "modules/overview"):
            shutil.copytree(ROOT / folder, scene / folder)
        (scene / "services").mkdir()
        service = (ROOT / "services/WindowService.qml").read_text()
        (scene / "services/WindowService.qml").write_text(service.replace("top.HyprlandToplevel", "top.client"))
        # A Qt Item already has an enum focusPolicy, unlike a Quickshell panel.
        for panel in (scene / "modules/settings/SettingsWindow.qml", scene / "modules/overview/Overview.qml"):
            panel.write_text(panel.read_text().replace("focusPolicy:", "panelFocus:"))
        (scene / "components/containers/LayerWindow.qml").write_text(
            "import QtQuick\nItem { property string panelFocus; property string layerRole; property var screen }\n"
        )
        (widgets.parent / "qmldir").write_text("module Quickshell\nsingleton Quickshell 1.0 Quickshell.qml\n")
        (widgets.parent / "Quickshell.qml").write_text(
            "pragma Singleton\nimport QtQuick\nQtObject { property var screens: []; property int captures: 0; function env(k) { return ''; } function execDetached(cmd) {} }\n"
        )
        with (widgets / "qmldir").open("a") as types:
            types.write("ClippingRectangle 1.0 ClippingRectangle.qml\n")
        (widgets / "ClippingRectangle.qml").write_text("import QtQuick\nRectangle {}\n")
        for module, name, source in (
            ("Hyprland", "Hyprland", "QtObject { property var focusedMonitor; property var focusedWorkspace: ({id: 1}) }"),
            ("Io", "FileView", "QtObject { property string path; property bool watchChanges; signal loaded(); signal fileChanged(); function text() { return ''; } }"),
            ("Wayland", "ScreencopyView", """Item {
                property bool live
                property var captureSource
                property bool hasContent: !!captureSource
                onHasContentChanged: Quickshell.captures += hasContent ? 1 : -1
                Component.onDestruction: if (hasContent) Quickshell.captures--
            }"""),
        ):
            directory = widgets.parent / module
            directory.mkdir()
            singleton = name == "Hyprland"
            kind = "singleton " if singleton else ""
            (directory / "qmldir").write_text(f"module Quickshell.{module}\n{kind}{name} 1.0 {name}.qml\n")
            pragma = "pragma Singleton\n" if singleton else ""
            (directory / f"{name}.qml").write_text(pragma + "import QtQuick\nimport Quickshell\n" + source)
        wayland = widgets.parent / "Wayland"
        with (wayland / "qmldir").open("a") as types:
            types.write("singleton ToplevelManager 1.0 ToplevelManager.qml\n")
        (wayland / "ToplevelManager.qml").write_text(
            "pragma Singleton\nimport QtQuick\nQtObject { property var activeToplevel; property var toplevels: ({values: []}) }\n"
        )

        families = QFontDatabase.families()
        family = next((f for f in ("Noto Sans", "DejaVu Sans", "Arial", "Helvetica") if f in families), families[0])
        font = app.font()
        font.setFamily(family)
        app.setFont(font)
        check_components(app, path, scene)
        engine = QQmlApplicationEngine()
        engine.addImportPath(path)
        warnings = []
        engine.warnings.connect(lambda errors: warnings.extend(e.toString() for e in errors))
        engine.loadData(SCENE, QUrl.fromLocalFile(str(scene / "DesignTest.qml")))
        assert engine.rootObjects(), warnings
        window = engine.rootObjects()[0]
        assert isinstance(window, QQuickWindow)
        app.processEvents()
        if os.environ["QT_QPA_PLATFORM"] == "offscreen":
            assert abs(window.devicePixelRatio() - float(os.getenv("QT_SCALE_FACTOR", "1"))) < 0.01
        assert window.property("accent") == "#234567"
        assert window.property("iconPath") == "image://icon/terminal"
        assert window.property("timing") == 200
        assert window.property("labelSize") == 13
        assert window.property("cardRadius") == 14
        window.setProperty("animated", False)
        window.setProperty("base", 16)
        window.setProperty("rounding", 0)
        app.processEvents()
        assert window.property("accent") == "#654321"
        assert window.property("timing") == 0
        assert window.property("labelSize") == 17
        assert window.property("cardRadius") == 0
        QTest.keyClick(window, Qt.Key_Tab)
        QTest.keyClick(window, Qt.Key_Space)
        assert window.property("count") == 1
        window.setProperty("available", False)
        QTest.keyClick(window, Qt.Key_Return)
        assert window.property("count") == 1
        window.focusSlider()
        QTest.keyClick(window, Qt.Key_Right)
        assert window.property("level") == 11
        QTest.keyClick(window, Qt.Key_End)
        assert window.property("level") == 100
        for width, height in ((820, 610), (580, 490)):
            window.resize(width, height)
            for index in range(7):
                window.openTab(index)
                app.processEvents()
                assert window.property("compact") == (width < 680)
        window.setProperty("animated", True)
        window.resize(1200, 800)
        window.showOverview("current")
        QTest.qWait(150)
        assert window.property("localCount") == 1
        assert window.property("results") == 1
        assert find_control(window.contentItem(), "Move Editor 0 to another workspace") is not None
        window.showOverview("all")
        QTest.qWait(250)
        assert window.property("results") == 24
        assert find_control(window.contentItem(), "Move Editor 0 to another workspace") is None
        close = find_control(window.contentItem(), "Close Editor 0")
        assert close is not None
        center = close.mapToScene(QPointF(close.width() / 2, close.height() / 2))
        QTest.mouseClick(window, Qt.LeftButton, Qt.NoModifier, center.toPoint())
        assert window.property("closed") == 0 and window.property("chosen") == -1
        assert 0 < window.property("captures") < 24, window.property("captures")
        QTest.keyClick(window, Qt.Key_M)
        QTest.qWait(40)
        assert window.property("results") == 1
        QTest.keyClick(window, Qt.Key_Return)
        QTest.qWait(40)
        assert window.property("chosen") == 3
        assert not window.property("showing")
        assert window.property("captures") == 0
        window.showOverview("all")
        QTest.qWait(80)
        QTest.keyClick(window, Qt.Key_Right)
        QTest.keyClick(window, Qt.Key_Return)
        assert window.property("chosen") == 1
        window.showOverview("all")
        QTest.qWait(40)
        QTest.keyClick(window, Qt.Key_Z)
        assert window.property("results") == 0
        QTest.keyClick(window, Qt.Key_Escape)
        assert not window.property("showing")
        assert not warnings, warnings
        window.close()
    print("Component and design tests passed")


if __name__ == "__main__":
    run()
