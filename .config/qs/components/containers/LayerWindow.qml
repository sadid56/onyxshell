import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: layerWindow

    property bool fillScreen: true
    property string layerRole: "overlay"
    property string focusPolicy: "none"
    property string exclusionPolicy: "ignore"

    anchors {
        top: fillScreen
        bottom: fillScreen
        left: fillScreen
        right: fillScreen
    }

    color: "transparent"

    WlrLayershell.layer: {
        if (layerRole === "background")
            return WlrLayer.Background
        if (layerRole === "bottom")
            return WlrLayer.Bottom
        if (layerRole === "top")
            return WlrLayer.Top
        return WlrLayer.Overlay
    }

    exclusionMode: {
        if (exclusionPolicy === "normal")
            return ExclusionMode.Normal
        if (exclusionPolicy === "auto")
            return ExclusionMode.Auto
        return ExclusionMode.Ignore
    }

    WlrLayershell.keyboardFocus: {
        if (focusPolicy === "exclusive")
            return WlrKeyboardFocus.Exclusive
        if (focusPolicy === "ondemand")
            return WlrKeyboardFocus.OnDemand
        return WlrKeyboardFocus.None
    }
}
