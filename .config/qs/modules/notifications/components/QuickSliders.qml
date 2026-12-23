import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UISliders
import "../../../design"

ColumnLayout {
    id: quickSlidersRoot
    Layout.fillWidth: true
    spacing: Tokens.space.sm

    property var theme: UiDefaults.theme
    property int volumeValue: 50
    property int brightnessValue: 50

    signal volumeMoved(int val)
    signal brightnessMoved(int val)

    UISliders.Slider {
        theme: quickSlidersRoot.theme
        icon: UiIcons.getSpeakerIcon(quickSlidersRoot.volumeValue === 0)
        trailingIcon: UiIcons.getIcon("audio/speaker.svg")
        accessibleName: "Volume"
        value: quickSlidersRoot.volumeValue
        max: 150
        onMoved: val => quickSlidersRoot.volumeMoved(val)
    }

    UISliders.Slider {
        theme: quickSlidersRoot.theme
        icon: UiIcons.getIcon("system/sun.svg")
        trailingIcon: UiIcons.getIcon("system/brightness.svg")
        accessibleName: "Brightness"
        value: quickSlidersRoot.brightnessValue
        onMoved: val => quickSlidersRoot.brightnessMoved(val)
    }
}
