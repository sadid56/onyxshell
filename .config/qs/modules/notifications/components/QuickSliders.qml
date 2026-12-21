import QtQuick
import QtQuick.Layouts
import "../../../components/ui" as UISliders

ColumnLayout {
    id: quickSlidersRoot
    Layout.fillWidth: true
    spacing: 8

    property var theme: rootTheme
    property int volumeValue: 50
    property int brightnessValue: 50

    signal volumeMoved(int val)
    signal brightnessMoved(int val)

    UISliders.Slider {
        theme: quickSlidersRoot.theme
        icon: shellConfig.getSpeakerIcon(quickSlidersRoot.volumeValue === 0)
        trailingIcon: shellConfig.getIcon("audio/speaker.svg")
        value: quickSlidersRoot.volumeValue
        max: 150
        onMoved: val => quickSlidersRoot.volumeMoved(val)
    }

    UISliders.Slider {
        theme: quickSlidersRoot.theme
        icon: shellConfig.getIcon("system/sun.svg")
        trailingIcon: shellConfig.getIcon("system/brightness.svg")
        value: quickSlidersRoot.brightnessValue
        onMoved: val => quickSlidersRoot.brightnessMoved(val)
    }
}
