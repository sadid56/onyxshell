import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: layerWindow

    // Single source of truth for PanelWindow + WlrLayershell APIs across Onyxshell.
    property bool fillScreen: true
    property string layerRole: "overlay"        // "overlay" | "top" | "bottom" | "background"
    property string focusPolicy: "none"         // "none" | "ondemand" | "exclusive"
    property string exclusionPolicy: "ignore"   // "ignore" | "normal" | "auto"

    anchors {
        top: fillScreen
        bottom: fillScreen
        left: fillScreen
        right: fillScreen
    }

    color: "transparent"
    exclusiveZone: 0

    WlrLayershell.layer: {
        if (layerRole === "background") return WlrLayer.Background;
        if (layerRole === "bottom") return WlrLayer.Bottom;
        if (layerRole === "top") return WlrLayer.Top;
        return WlrLayer.Overlay;
    }

    WlrLayershell.exclusionMode: {
        if (exclusionPolicy === "normal") return ExclusionMode.Normal;
        if (exclusionPolicy === "auto") return ExclusionMode.Auto;
        return ExclusionMode.Ignore;
    }

    WlrLayershell.keyboardFocus: {
        if (focusPolicy === "exclusive") return WlrKeyboardFocus.Exclusive;
        if (focusPolicy === "ondemand") return WlrKeyboardFocus.OnDemand;
        return WlrKeyboardFocus.None;
    }
}
