import QtQuick
import Quickshell.Services.Mpris

Item {
    id: mediaService

    readonly property var activePlayer: {
        const players = Mpris.players.values
        let paused = null
        for (let i = 0; i < players.length; i++) {
            const player = players[i]
            if (!player || isYoutubePreview(player))
                continue
            if (player.isPlaying)
                return player
            if (!paused && player.playbackState === MprisPlaybackState.Paused && player.trackTitle)
                paused = player
        }
        return paused
    }

    readonly property bool isPlaying: Boolean(activePlayer && activePlayer.isPlaying)
    readonly property string mediaStatus: !activePlayer ? "Stopped" : (activePlayer.isPlaying ? "Playing" : (activePlayer.playbackState === MprisPlaybackState.Paused ? "Paused" : "Stopped"))
    readonly property string mediaTitle: activePlayer ? (activePlayer.trackTitle || activePlayer.identity || "No media playing") : "No media playing"
    readonly property string mediaArtist: activePlayer ? activePlayer.trackArtist : ""
    readonly property string mediaArtUrl: {
        if (!activePlayer)
            return ""
        const direct = String(activePlayer.trackArtUrl || (activePlayer.metadata || {})["mpris:artUrl"] || "").trim()
        if (direct)
            return direct
        return youtubeThumbFromUrl((activePlayer.metadata || {})["xesam:url"] || "")
    }
    readonly property int mediaPosition: activePlayer ? Math.max(0, Math.round(activePlayer.position || 0)) : 0
    readonly property int mediaLength: activePlayer ? Math.max(0, Math.round(activePlayer.length || 0)) : 0
    readonly property bool hasMedia: Boolean(activePlayer && (isPlaying || mediaStatus === "Paused"))

    function youtubeThumbFromUrl(rawUrl) {
        if (!rawUrl)
            return ""
        const m = String(rawUrl).match(/(?:youtube\.com\/(?:watch\?.*?v=|shorts\/|embed\/|live\/)|youtu\.be\/)([A-Za-z0-9_-]{11})/)
        return (m && m[1]) ? ("https://i.ytimg.com/vi/" + m[1] + "/hqdefault.jpg") : ""
    }

    function isYoutubePreview(player) {
        if (!player || !/(firefox|chrome|chromium|brave|vivaldi|opera|edge)/i.test(player.identity || ""))
            return false
        const url = String((player.metadata || {})["xesam:url"] || "")
        const match = url.match(/^https?:\/\/(?:www\.|m\.|music\.)?youtube\.com(\/[^?#]*)?(?:[?#]|$)/i)
        if (!match)
            return false
        const path = (match[1] || "/").toLowerCase()
        return !/^\/(?:watch|shorts|live|embed|clip)(?:\/|$)/.test(path) && Number(player.length || 0) <= 0 && Number(player.position || 0) <= 0
    }

    Timer {
        interval: 1000
        repeat: true
        running: mediaService.isPlaying && Boolean(mediaService.activePlayer && mediaService.activePlayer.positionSupported)
        onTriggered: mediaService.activePlayer.positionChanged()
    }

    function playPause() {
        if (!activePlayer)
            return
        if (activePlayer.isPlaying) {
            if (activePlayer.canPause)
                activePlayer.pause()
        } else if (activePlayer.canPlay) {
            activePlayer.play()
        }
    }

    function next() {
        if (activePlayer && activePlayer.canGoNext)
            activePlayer.next()
    }

    function previous() {
        if (activePlayer && activePlayer.canGoPrevious)
            activePlayer.previous()
    }

    function seek(seconds) {
        if (!activePlayer || !activePlayer.canSeek || !activePlayer.positionSupported)
            return
        activePlayer.position = Math.max(0, seconds)
    }
}
