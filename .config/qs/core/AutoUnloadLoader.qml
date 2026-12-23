import QtQuick

Loader {
    id: loaderRoot

    property bool loaded: false
    active: loaded
    property int unloadDelay: 20000
    property bool autoUnloadEnabled: true

    property bool isPopupActive: Boolean(item && item.active)

    signal itemInitialized(var item)

    onLoaded: {
        if (item) {
            loaderRoot.itemInitialized(item)
            loaderRoot.isPopupActive = Boolean(item.active)
        } else {
            loaderRoot.isPopupActive = false
        }
    }

    onLoadedChanged: {
        if (!loaded)
            loaderRoot.isPopupActive = false
    }

    Connections {
        target: (loaderRoot.item && typeof loaderRoot.item.activeChanged !== "undefined") ? loaderRoot.item : null

        function onActiveChanged() {
            loaderRoot.isPopupActive = Boolean(loaderRoot.item && loaderRoot.item.active)
            if (!loaderRoot.item)
                return
            if (!loaderRoot.item.active) {
                if (loaderRoot.autoUnloadEnabled)
                    unloadTimer.restart()
            } else {
                unloadTimer.stop()
            }
        }
    }

    Timer {
        id: unloadTimer
        interval: loaderRoot.unloadDelay
        repeat: false
        onTriggered: {
            if (loaderRoot.autoUnloadEnabled && (!loaderRoot.item || !loaderRoot.item.active)) {
                loaderRoot.loaded = false
                if (typeof gc === "function")
                    gc()
            }
        }
    }
}
