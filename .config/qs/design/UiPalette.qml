import QtQuick

QtObject {
    property var colors: ({})

    readonly property var defaults: {
        "primary": "#c5c5d8",
        "onPrimary": "#2e2f3e",
        "primaryContainer": "#434453",
        "onPrimaryContainer": "#e1dfe7",
        "secondary": "#c7c5ce",
        "onSecondary": "#303036",
        "secondaryContainer": "#46464d",
        "onSecondaryContainer": "#e1dfe7",
        "tertiary": "#ffb875",
        "onTertiary": "#3a2510",
        "error": "#ffb4ab",
        "onError": "#690005",
        "errorContainer": "#93000a",
        "onErrorContainer": "#ffdad6",
        "background": "#131314",
        "onBackground": "#e5e1e3",
        "surface": "#131314",
        "onSurface": "#e5e1e3",
        "surfaceVariant": "#28292e",
        "onSurfaceVariant": "#c8c5cc",
        "outline": "#919096",
        "outlineVariant": "#46464c",
        "shadow": "#000000"
    }

    property string fontFamily: Qt.application.font.family
    property string fontMono: fontFamily
    property int fontSize: Tokens.baseSize

    function getFont() {
        return fontFamily;
    }

    function getFontMono() {
        return fontMono;
    }

    function getColor(key) {
        if (colors && colors[key] !== undefined) {
            return colors[key];
        }
        return defaults[key];
    }
}
