import QtQuick
import QtQuick.Layouts
import "../containers"
import "../../design"

LayerWindow {
    id: osdWindow

    fillScreen: false
    anchors {
        bottom: true
    }
    margins {
        bottom: Tokens.panel.osdInset
    }
    implicitWidth: Tokens.panel.osdWidth
    implicitHeight: Tokens.panel.osdHeight

    property var theme: UiDefaults.theme
    property bool active: false
    property string osdLabel: "Volume"
    property string osdIcon: "audio/speaker.svg"
    property int osdValue: 0
    property int osdMax: 100
    property bool osdMuted: false

    visible: active || pillCard.opacity > 0.01

    readonly property real ratio: osdMax > 0 ? Math.max(0.0, Math.min(1.0, osdValue / osdMax)) : 0.0

    Timer {
        id: hideTimer
        interval: 1600
        repeat: false
        onTriggered: osdWindow.active = false
    }

    function show(label, icon, value, maxVal, muted) {
        osdLabel = label
        osdIcon = icon
        osdValue = Math.round(value)
        osdMax = maxVal !== undefined ? maxVal : 100
        osdMuted = !!muted
        active = true
        hideTimer.restart()
    }

    function showVolume(value, muted) {
        show("Volume", muted || value === 0 ? "audio/speaker-off.svg" : "audio/speaker.svg", muted ? 0 : value, 150, muted)
    }

    function showBrightness(value) {
        show("Brightness", "system/brightness.svg", value, 100, false)
    }

    function showNightLight(value, enabled) {
        show("Night Light", "system/moon.svg", enabled ? value : 0, 100, !enabled)
    }

    Rectangle {
        id: pillCard
        anchors.centerIn: parent
        width: Tokens.panel.osdWidth - Tokens.space.sm
        height: Tokens.panel.osdHeight - Tokens.space.xs
        radius: height / 2
        color: Qt.alpha(osdWindow.theme.getColor("surface"), 0.94)
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(osdWindow.theme.getColor("outlineVariant"), 0.4)

        opacity: osdWindow.active ? 1.0 : 0.0
        scale: osdWindow.active ? 1.0 : 0.92
        transform: Translate {
            y: osdWindow.active ? 0 : 12
            
            Behavior on y {
                NumberAnimation {
                    duration: Tokens.motion.normal
                    easing.type: Tokens.motion.enter
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.fast
                easing.type: Tokens.motion.standard
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Tokens.motion.normal
                easing.type: Tokens.motion.enter
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.space.lg
            anchors.rightMargin: Tokens.space.xl
            spacing: Tokens.space.md

            Icon {
                size: Tokens.icon.xl
                icon: osdWindow.osdIcon
                color: osdWindow.osdMuted ? osdWindow.theme.getColor("onSurfaceVariant") : osdWindow.theme.getColor("onSurface")
                Layout.alignment: Qt.AlignVCenter
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Tokens.space.tight

                RowLayout {
                    Layout.fillWidth: true

                    Typography {
                        Layout.fillWidth: true
                        theme: osdWindow.theme
                        text: osdWindow.osdLabel
                        variant: "labelLarge"
                        font.bold: true
                        colorRole: "onSurface"
                        elide: Text.ElideRight
                    }

                    Typography {
                        theme: osdWindow.theme
                        text: osdWindow.osdMuted ? "Off" : String(osdWindow.osdValue)
                        variant: "labelLarge"
                        font.bold: true
                        color: osdWindow.osdValue > 100 ? Tokens.fallback.overdrive : osdWindow.theme.getColor("onSurface")
                    }
                }

                Item {
                    id: barTrack
                    Layout.fillWidth: true
                    height: Tokens.space.track

                    readonly property real gap: Tokens.space.xs
                    readonly property real activeW: Math.max(0, Math.min(width, width * osdWindow.ratio))

                    Rectangle {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        height: Tokens.space.track
                        radius: height / 2
                        width: barTrack.activeW
                        color: osdWindow.osdValue > 100 ? Tokens.fallback.overdrive : osdWindow.theme.getColor("primary")

                        Behavior on width {
                            NumberAnimation {
                                duration: Tokens.motion.instant
                                easing.type: Tokens.motion.enter
                            }
                        }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        height: Tokens.space.track
                        radius: height / 2
                        width: Math.max(0, barTrack.width - barTrack.activeW - (barTrack.activeW > 0 ? barTrack.gap : 0))
                        color: Qt.alpha(osdWindow.theme.getColor("surfaceVariant"), 0.85)

                        Rectangle {
                            width: Tokens.space.thumb
                            height: Tokens.space.thumb
                            radius: height / 2
                            anchors.right: parent.right
                            anchors.rightMargin: Tokens.space.thumb / 2
                            anchors.verticalCenter: parent.verticalCenter
                            visible: parent.width > 10
                            color: osdWindow.theme.getColor("primary")
                        }
                    }
                }
            }
        }
    }
}
