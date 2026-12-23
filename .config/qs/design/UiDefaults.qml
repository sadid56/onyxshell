pragma Singleton
import QtQuick

QtObject {
    // A host can supply one live palette. Individual controls can override theme.
    property QtObject theme: UiPalette {}
}
