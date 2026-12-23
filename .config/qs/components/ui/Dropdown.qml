import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../design"

Item {
    id: dropdownRoot
    implicitWidth: 160
    implicitHeight: 36
    height: 36
    z: expanded ? 100 : 0
    opacity: enabled ? 1.0 : Design.disabledOpacity

    property var theme: rootTheme
    property string placeholder: "Select..."
    property string accessibleName: placeholder
    property var options: [] // [{ label: "60 Hz", value: "..." }]
    property var currentValue: null
    property bool expanded: false
    property int maxMenuHeight: 240
    property int itemHeight: 34

    signal selected(var value)

    readonly property var currentOption: {
        const list = options || [];
        for (let i = 0; i < list.length; i++) {
            const opt = list[i];
            if (opt && String(opt.value) === String(currentValue)) return opt;
        }
        return null;
    }

    readonly property string displayText: currentOption ? String(currentOption.label || "") : placeholder

    onEnabledChanged: {
        if (!enabled) expanded = false;
    }

    // Material 3 Trigger Pill
    Rectangle {
        id: triggerRect
        anchors.fill: parent
        radius: dropdownRoot.expanded ? Design.radius.md : height / 2
        color: triggerArea.containsMouse
            ? Qt.alpha(dropdownRoot.theme.getColor("surfaceVariant"), 0.92)
            : Qt.alpha(dropdownRoot.theme.getColor("surfaceVariant"), 0.58)
        border.width: dropdownRoot.expanded ? 1.5 : 1
        border.color: dropdownRoot.expanded
            ? dropdownRoot.theme.getColor("primary")
            : Qt.alpha(dropdownRoot.theme.getColor("outlineVariant"), 0.45)

        Keys.onEscapePressed: dropdownRoot.expanded = false

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Design.space.md
            anchors.rightMargin: Design.space.compact
            spacing: Design.space.sm

            Typography {
                Layout.fillWidth: true
                theme: dropdownRoot.theme
                text: dropdownRoot.displayText
                variant: "labelMedium"
                font.bold: Boolean(dropdownRoot.currentOption)
                color: dropdownRoot.currentOption
                    ? dropdownRoot.theme.getColor("onSurface")
                    : dropdownRoot.theme.getColor("onSurfaceVariant")
                elide: Text.ElideRight
            }

            Icon {
                size: Design.icon.sm
                icon: "actions/chevron-down.svg"
                color: dropdownRoot.expanded
                    ? dropdownRoot.theme.getColor("primary")
                    : dropdownRoot.theme.getColor("onSurfaceVariant")
                rotation: dropdownRoot.expanded ? 180 : 0
                Behavior on rotation { NumberAnimation { duration: Design.motion.fast; easing.type: Design.motion.enter } }
            }
        }

        ActionArea {
            id: triggerArea
            anchors.fill: parent
            label: dropdownRoot.accessibleName
            enabled: dropdownRoot.enabled && (dropdownRoot.options && dropdownRoot.options.length > 0)
            onActivated: dropdownRoot.expanded = !dropdownRoot.expanded
        }
    }

    // Absolute Floating Material 3 Menu Panel
    Rectangle {
        id: menuPanel
        visible: dropdownRoot.expanded
        x: 0
        y: triggerRect.height + Design.space.xs
        width: triggerRect.width
        height: Math.min(dropdownRoot.maxMenuHeight, menuList.contentHeight + Design.space.xs * 2)
        z: 101
        radius: Design.radius.card
        color: dropdownRoot.theme.getColor("surface")
        border.width: 1
        border.color: Qt.alpha(dropdownRoot.theme.getColor("outlineVariant"), 0.45)
        clip: true

        layer.enabled: Design.shadowsEnabled && menuPanel.visible
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.alpha(dropdownRoot.theme.getColor("shadow"), 0.4)
            shadowBlur: 0.75
            shadowVerticalOffset: 6
        }

        ListView {
            id: menuList
            anchors.fill: parent
            anchors.margins: Design.space.xs
            model: dropdownRoot.options || []
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            spacing: Design.space.micro

            delegate: Rectangle {
                id: optionItem
                width: menuList.width
                height: dropdownRoot.itemHeight
                radius: Design.radius.control
                readonly property bool isCurrent: modelData && String(modelData.value) === String(dropdownRoot.currentValue)
                color: {
                    if (isCurrent)
                        return dropdownRoot.theme.getColor("primary");
                    if (optionArea.containsMouse)
                        return Qt.alpha(dropdownRoot.theme.getColor("surfaceVariant"), 0.85);
                    return "transparent";
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Design.space.md
                    anchors.rightMargin: Design.space.md
                    spacing: Design.space.sm

                    Typography {
                        Layout.fillWidth: true
                        theme: dropdownRoot.theme
                        text: modelData ? String(modelData.label || "") : ""
                        variant: "labelMedium"
                        font.bold: optionItem.isCurrent
                        color: optionItem.isCurrent
                            ? dropdownRoot.theme.getColor("onPrimary")
                            : dropdownRoot.theme.getColor("onSurface")
                        elide: Text.ElideRight
                    }

                    Icon {
                        visible: optionItem.isCurrent
                        size: Design.icon.sm
                        icon: "actions/check.svg"
                        color: dropdownRoot.theme.getColor("onPrimary")
                    }
                }

                ActionArea {
                    id: optionArea
                    anchors.fill: parent
                    label: modelData ? String(modelData.label || "") : ""
                    onActivated: {
                        dropdownRoot.expanded = false;
                        if (modelData && !optionItem.isCurrent) {
                            dropdownRoot.selected(modelData.value);
                        }
                    }
                }
            }
        }
    }
}
