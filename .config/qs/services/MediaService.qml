import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris

Item {
    id: mediaService

    property var activePlayer: null

    property string mediaStatus: "Stopped"
    property string mediaTitle: "No media playing"
    property string mediaArtist: ""
    property string mediaArtUrl: ""
    property int mediaPosition: 0
    property int mediaLength: 0

    readonly property bool isPlaying: mediaStatus === "Playing"
    readonly property bool rawHasMedia: (mediaStatus === "Playing" || mediaStatus === "Paused") && mediaTitle !== "" && mediaTitle !== "No media playing"

    property bool hasMedia: false

    function browserTitle(identity) {
        const browser = identity.match(/chrome|firefox|chromium|brave/i)?.[0];
        if (!browser) return "";

        const top = ToplevelManager.toplevels.values.find(window =>
            window.appId.toLowerCase().includes(browser.toLowerCase()));
        return top ? top.title.replace(/\s*-\s*(Brave|Google Chrome|Chromium|Firefox).*$/i, "").trim() : "";
    }

    function findActivePlayer() {
        var list = Mpris.players.values;
        if (!list || list.length === 0) return null;

        if (activePlayer && list.indexOf(activePlayer) !== -1 && activePlayer.playbackState === MprisPlaybackState.Playing) {
            return activePlayer;
        }

        for (var i = 0; i < list.length; i++) {
            var p = list[i];
            if (p && p.playbackState === MprisPlaybackState.Playing) {
                return p;
            }
        }

        for (var j = 0; j < list.length; j++) {
            var q = list[j];
            if (q && q.playbackState === MprisPlaybackState.Paused && q.trackTitle) {
                return q;
            }
        }

        if (activePlayer && list.indexOf(activePlayer) !== -1) {
            return activePlayer;
        }

        return list[0];
    }

    function updateActivePlayer() {
        activePlayer = findActivePlayer();
        syncMediaData();
    }

    function syncMediaData() {
        if (!activePlayer) {
            if (hasMedia) {
                gracePeriodTimer.restart();
            } else {
                resetMedia();
            }
            return;
        }

        var st = MprisPlaybackState.toString(activePlayer.playbackState) || "Stopped";
        var title = (activePlayer.trackTitle || "").trim();
        var artist = (activePlayer.trackArtist || "").trim();
        var artUrl = activePlayer.trackArtUrl || "";
        var len = Math.round(activePlayer.length || 0);
        var pos = (activePlayer.positionSupported && activePlayer.position !== undefined) ? Math.round(activePlayer.position || 0) : 0;

        if (!title && activePlayer.metadata) {
            var meta = activePlayer.metadata;
            title = (meta["xesam:title"] || meta["title"] || "").toString().trim();
            if (!artist) {
                var mArt = meta["xesam:artist"] || meta["artist"];
                if (Array.isArray(mArt) && mArt.length > 0) artist = mArt.join(", ").trim();
                else if (typeof mArt === "string") artist = mArt.trim();
            }
        }

        if (st === "Playing" || st === "Paused") {
            if (!title || title === "Media") {
                const identity = activePlayer.identity || "";
                title = browserTitle(identity) || identity || "Media";
            }

            gracePeriodTimer.stop();
            hasMedia = true;
            mediaStatus = st;
            mediaTitle = title;
            mediaArtist = artist;
            mediaArtUrl = artUrl;
            mediaLength = len;
            mediaPosition = pos;
        } else {
            mediaStatus = st;
            if (hasMedia) {
                gracePeriodTimer.restart();
            } else {
                resetMedia();
            }
        }
    }

    function onPlayerPositionChanged(player) {
        if (player && player === activePlayer && player.positionSupported && player.position !== undefined) {
            mediaPosition = Math.round(player.position);
        }
    }

    Instantiator {
        model: Mpris.players
        delegate: Connections {
            target: modelData

            function onPlaybackStateChanged() {
                mediaService.updateActivePlayer();
            }

            function onTrackTitleChanged() {
                mediaService.updateActivePlayer();
            }

            function onTrackArtistChanged() {
                mediaService.updateActivePlayer();
            }

            function onTrackArtUrlChanged() {
                mediaService.updateActivePlayer();
            }

            function onMetadataChanged() {
                mediaService.updateActivePlayer();
            }

            function onTrackChanged() {
                mediaService.updateActivePlayer();
            }

            function onLengthChanged() {
                mediaService.updateActivePlayer();
            }
        }
    }

    // Track position only for the active player.
    Connections {
        target: mediaService.activePlayer

        function onPlaybackStateChanged() {
            mediaService.syncMediaData();
        }

        function onTrackTitleChanged() {
            mediaService.syncMediaData();
        }

        function onTrackArtistChanged() {
            mediaService.syncMediaData();
        }

        function onTrackArtUrlChanged() {
            mediaService.syncMediaData();
        }

        function onMetadataChanged() {
            mediaService.syncMediaData();
        }

        function onTrackChanged() {
            mediaService.syncMediaData();
        }

        function onPositionChanged() {
            if (mediaService.activePlayer && mediaService.activePlayer.positionSupported) {
                mediaService.onPlayerPositionChanged(mediaService.activePlayer);
            }
        }
    }

    Connections {
        target: Mpris.players

        function onValuesChanged() {
            mediaService.updateActivePlayer();
        }
    }

    Timer {
        id: gracePeriodTimer
        interval: 2800
        repeat: false
        onTriggered: {
            if (!mediaService.rawHasMedia) {
                mediaService.resetMedia();
            }
        }
    }

    function resetMedia() {
        hasMedia = false;
        mediaStatus = "Stopped";
        mediaTitle = "No media playing";
        mediaArtist = "";
        mediaArtUrl = "";
        mediaPosition = 0;
        mediaLength = 0;
    }

    Timer {
        id: progressTicker
        interval: 1000
        running: mediaService.isPlaying && mediaService.mediaLength > 0
        repeat: true
        onTriggered: {
            if (mediaService.mediaPosition < mediaService.mediaLength) {
                mediaService.mediaPosition += 1;
            }
        }
    }

    function playPause() {
        if (activePlayer) {
            activePlayer.togglePlaying();
        }
    }

    function next() {
        if (activePlayer && activePlayer.canGoNext) {
            activePlayer.next();
        }
    }

    function previous() {
        if (activePlayer && activePlayer.canGoPrevious) {
            activePlayer.previous();
        }
    }

    function seek(seconds) {
        if (activePlayer && activePlayer.canSeek && activePlayer.positionSupported) {
            try {
                activePlayer.position = seconds;
                mediaPosition = seconds;
            } catch (e) {}
        }
    }

    function refresh() {
        updateActivePlayer();
    }

    Component.onCompleted: {
        updateActivePlayer();
    }
}
