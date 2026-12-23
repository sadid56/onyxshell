import QtQuick
import Quickshell.Io
import "../design"

UiPalette {
    id: theme
    required property string colorsJsonPath

    readonly property FileView colorsFile: FileView {
        path: theme.colorsJsonPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const palette = JSON.parse(text());
                if (palette && typeof palette === "object" && !Array.isArray(palette))
                    theme.colors = palette;
            } catch (error) {
                console.warn("Ignoring invalid palette", error);
            }
        }
    }

    function reloadColors() {
        colorsFile.reload();
    }
}
