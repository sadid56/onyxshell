pragma Singleton
import QtQuick

QtObject {
    id: design

    property var preferences: null
    property bool reduceMotionOverride: false
    property bool shadowsEnabled: true
    readonly property bool animated: Boolean(design.preferences?.animationsEnabled ?? true) && !design.reduceMotionOverride
    readonly property int baseSize: Math.max(10, Math.min(16, Math.round(Number(design.preferences?.fontSize ?? 12))))
    readonly property real disabledOpacity: 0.48
    readonly property int focusWidth: 2
    readonly property int targetSize: 32

    readonly property QtObject space: QtObject {
        readonly property int hairline: 1
        readonly property int micro: 2
        readonly property int xs: 4
        readonly property int tight: 6
        readonly property int sm: 8
        readonly property int compact: 10
        readonly property int md: 12
        readonly property int inset: 14
        readonly property int lg: 16
        readonly property int xl: 20
        readonly property int xxl: 24
        readonly property int section: 32
    }

    readonly property QtObject radius: QtObject {
        readonly property int base: Math.max(0, Math.min(28, Math.round(Number(design.preferences?.cornerRadius ?? 20))))
        readonly property int xs: Math.min(base, 4)
        readonly property int sm: Math.round(base * 0.4)
        readonly property int control: Math.round(base * 0.5)
        readonly property int md: Math.round(base * 0.6)
        readonly property int card: Math.round(base * 0.7)
        readonly property int panel: Math.round(base * 0.8)
        readonly property int lg: Math.round(base * 0.9)
        readonly property int dialog: Math.round(base * 1.2)
    }

    readonly property QtObject icon: QtObject {
        readonly property int tiny: 12
        readonly property int sm: 14
        readonly property int md: 16
        readonly property int action: 18
        readonly property int lg: 20
        readonly property int xl: 24
        readonly property int display: 32
    }

    readonly property QtObject motion: QtObject {
        readonly property int instant: design.animated ? 100 : 0
        readonly property int fast: design.animated ? 150 : 0
        readonly property int normal: design.animated ? 200 : 0
        readonly property int slow: design.animated ? 300 : 0
        readonly property int enter: Easing.OutCubic
        readonly property int leave: Easing.InQuad
        readonly property int standard: Easing.OutQuad
        readonly property int spring: Easing.OutBack
        readonly property int pulse: 700
        readonly property int spin: 1000
    }

    readonly property QtObject typeScale: QtObject {
        readonly property int caption: design.baseSize - 2
        readonly property int bodySmall: design.baseSize - 1
        readonly property int labelMedium: design.baseSize
        readonly property int labelLarge: design.baseSize + 1
        readonly property int labelSmall: caption
        readonly property int bodyMedium: design.baseSize + 1
        readonly property int bodyLarge: design.baseSize + 2
        readonly property int titleSmall: bodyLarge
        readonly property int titleMedium: design.baseSize + 6
        readonly property int titleLarge: design.baseSize + 10
        readonly property int headlineLarge: design.baseSize + 14
        readonly property int displayMedium: headlineLarge
        readonly property int displayLarge: design.baseSize + 20
        readonly property int hero: design.baseSize + 30
        readonly property int mono: design.baseSize
    }
}
