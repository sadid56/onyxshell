pragma Singleton
import QtQuick

QtObject {
    id: design

    property var preferences: null
    property bool reduceMotionOverride: false
    property bool shadowsEnabled: true
    readonly property int defaultFontSize: 12
    readonly property int defaultRadius: 20
    readonly property bool animated: Boolean(design.preferences?.animationsEnabled ?? true) && !design.reduceMotionOverride

    readonly property int baseSize: Math.max(10, Math.min(16, Math.round(Number(design.preferences?.fontSize ?? design.defaultFontSize))))
    readonly property real disabledOpacity: 0.48
    readonly property int focusWidth: 2
    readonly property color popupShadow: "#60000000"
    readonly property color softShadow: "#40000000"
    readonly property color strongShadow: "#75000000"
    readonly property color menuShadow: "#65000000"
    readonly property int targetSize: 32

    readonly property QtObject space: QtObject {
        readonly property int roomy: 18
        readonly property int track: 5
        readonly property int thumb: 3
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
        readonly property int panelDefault: 16
        readonly property int base: Math.max(0, Math.min(28, Math.round(Number(design.preferences?.cornerRadius ?? design.defaultRadius))))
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
        readonly property int networkArrow: 11
        readonly property int compact: 15
        readonly property int mediumPlus: 17
        readonly property int largePlus: 22
        readonly property int launcher: 34
        readonly property int preview: 48
        readonly property int tiny: 12
        readonly property int sm: 14
        readonly property int md: 16
        readonly property int action: 18
        readonly property int lg: 20
        readonly property int xl: 24
        readonly property int display: 32
    }

    readonly property QtObject motion: QtObject {
        readonly property int emphasized: Easing.OutQuint
        readonly property int exitQuint: Easing.InQuint
        readonly property int oscillate: Easing.InOutQuad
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
        readonly property real errorLeading: 1.2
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

    readonly property QtObject control: QtObject {
        readonly property int switchOn: 18
        readonly property int switchOff: 14
        readonly property real switchBorder: 1.5
        readonly property int switchRow: 42
        readonly property int switchWithSubtitle: 52
        readonly property int sliderLabel: 40
        readonly property int actionWidth: 100
        readonly property int sliderGap: 5
        readonly property int sliderHeight: 38
        readonly property int sliderWithTitle: 58
        readonly property int tiny: 22
        readonly property int small: 24
        readonly property int compact: 26
        readonly property int button: 28
        readonly property int chip: 30
        readonly property int standard: 34
        readonly property int field: 36
        readonly property int input: 40
        readonly property int switchWidth: 44
        readonly property int switchHeight: 24
        readonly property int dialogButton: 42
        readonly property int swatchWidth: 68
        readonly property int stepperValue: 38
        readonly property int dropdownWidth: 160
        readonly property int menuLimit: 240
    }

    readonly property QtObject list: QtObject {
        readonly property int skeletonShort: 80
        readonly property int skeletonMedium: 110
        readonly property int skeletonLong: 130
        readonly property int fallbackWidth: 200
        readonly property int skeletonCaption: 7
        readonly property int skeletonText: 60
        readonly property int skeletonBadge: 38
        readonly property int row: 52
        readonly property int chrome: 140
        readonly property int emptyHeight: 310
        readonly property int avatar: 38
        readonly property int placeholder: 44
        readonly property int largePlaceholder: 48
        readonly property int wifiRow: 46
        readonly property int trayRow: 38
        readonly property int settingRow: 44
        readonly property int sectionRow: 48
        readonly property int deviceRow: 40
    }

    readonly property QtObject panel: QtObject {
        readonly property int keysWidth: 700
        readonly property int keysHeight: 560
        readonly property int errorLimit: 300
        readonly property int submenuLimit: 420
        readonly property int submenuMin: 40
        readonly property int wifiPrompt: 230
        readonly property int wifiError: 260
        readonly property int wifiEmpty: 100
        readonly property int usbWidth: 360
        readonly property int usbEmpty: 96
        readonly property int usbMin: 220
        readonly property int usbLimit: 340
        readonly property int osdInset: 38
        readonly property int width: 380
        readonly property int height: 420
        readonly property int wide: 480
        readonly property int launcherWidth: 580
        readonly property int calendarHeight: 470
        readonly property int emojiHeight: 460
        readonly property int confirmWidth: 360
        readonly property int errorWidth: 420
        readonly property int mediaHeight: 136
        readonly property int wifiWidth: 320
        readonly property int wifiCollapsed: 140
        readonly property int trayWidth: 244
        readonly property int trayCollapsed: 34
        readonly property int submenuWidth: 224
        readonly property int powerHeight: 185
        readonly property int wallpaperHeight: 250
        readonly property int osdWidth: 244
        readonly property int osdHeight: 58
    }

    readonly property QtObject bar: QtObject {
        readonly property int mediaWidth: 240
        readonly property int workspaceActive: 48
        readonly property int workspaceInset: 18
        readonly property int height: 40
        readonly property int minWindowHeight: 56
        readonly property int rightIsland: 230
        readonly property int chip: 30
        readonly property int compactChip: 28
        readonly property int network: 38
        readonly property int stat: 28
        readonly property int mediaLimit: 170
        readonly property int indicator: 8
    }

    readonly property QtObject calendar: QtObject {
        readonly property int row: 46
        readonly property int day: 44
    }

    readonly property QtObject artwork: QtObject {
        readonly property int edgeFade: 180
        readonly property int album: 78
        readonly property int cover: 46
        readonly property int mediaHeight: 120
        readonly property int wallpaperWidth: 280
        readonly property int wallpaperHeight: 180
        readonly property int wallpaperCaption: 42
        readonly property int emojiCell: 56
        readonly property int aboutRow: 78
        readonly property int dialogBadge: 58
    }

    readonly property QtObject notification: QtObject {
        readonly property int mixerLimit: 200
        readonly property int cardWidth: 360
        readonly property int width: 440
        readonly property int height: 670
        readonly property int expandedMin: 160
        readonly property real bodyLeading: 1.32
        readonly property int header: 38
        readonly property int avatar: 36
        readonly property int row: 52
        readonly property int action: 36
        readonly property int compactAction: 26
        readonly property int actionInset: 38
    }

    readonly property QtObject fallback: QtObject {
        readonly property color black: "#000000"
        readonly property color white: "#ffffff"
        readonly property color surface: "#1b1b1b"
        readonly property color variant: "#24232a"
        readonly property color primary: "#ffb3b4"
        readonly property color errorText: "#ffb4ab"
        readonly property color outline: "#ffffff50"
        readonly property color captionShade: "#d0000000"
        readonly property color overdrive: "#ff5252"
        readonly property color networkPeak: "#ff1744"
        readonly property color networkLow: "#8be9fd"
    }

    readonly property QtObject settings: QtObject {
        readonly property int compactAt: 680
        readonly property int width: 820
        readonly property int height: 580
        readonly property int compactRail: 52
        readonly property int rail: 185
        readonly property int aboutAction: 96
        readonly property int displayAction: 156
    }

    readonly property QtObject power: QtObject {
        readonly property int tileWidth: 114
        readonly property int tileHeight: 160
        readonly property int activeWidth: 134
        readonly property int activeHeight: 184
        readonly property int inset: 22
        readonly property int activeInset: 26
        readonly property int badge: 58
        readonly property int activeBadge: 64
        readonly property int icon: 26
        readonly property int activeIcon: 30
        readonly property int width: 920
        readonly property int wideAt: 1100
    }

    readonly property QtObject overview: QtObject {
        readonly property int width: 1560
        readonly property int searchWidth: 420
        readonly property int emptyWidth: 340
        readonly property int minCell: 260
        readonly property int maxCell: 600
        readonly property int minHeight: 128
        readonly property int captureLimit: 1920
        readonly property int selectorWidth: 294
        readonly property int narrowAt: 290
        readonly property int narrowWidth: 180
        readonly property int narrowHeight: 74
    }
}
