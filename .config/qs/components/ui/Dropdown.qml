import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../design"

Item {
    id: dropdownRoot
    implicitWidth: Tokens.control.dropdownWidth
    implicitHeight: Tokens.control.field
    height: Tokens.control.field
    z: expanded ? 100 : 0
    opacity: enabled ? 1.0 : Tokens.disabledOpacity

    property var theme: UiDefaults.theme
    property string placeholder: "Select..."
    property string accessibleName: placeholder
    property var options: [] // [{ label: "60 Hz", value: "..." }]
    property var currentValue: null
    property bool expanded: false
    property int maxMenuHeight: Tokens.control.menuLimit
    property int itemHeight: Tokens.control.standard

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
        radius: dropdownRoot.expanded ? Tokens.radius.md : height / 2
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
            anchors.leftMargin: Tokens.space.md
            anchors.rightMargin: Tokens.space.compact
            spacing: Tokens.space.sm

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
                size: Tokens.icon.sm
                icon: "actions/chevron-down.svg"
                color: dropdownRoot.expanded
                    ? dropdownRoot.theme.getColor("primary")
                    : dropdownRoot.theme.getColor("onSurfaceVariant")
                rotation: dropdownRoot.expanded ? 180 : 0
                Behavior on rotation { NumberAnimation { duration: Tokens.motion.fast; easing.type: Tokens.motion.enter } }
            }
        }

        ActionArea {
            id: triggerArea
            highlight: dropdownRoot.theme.getColor("primary")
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
        y: triggerRect.height + Tokens.space.xs
        width: triggerRect.width
        height: Math.min(dropdownRoot.maxMenuHeight, menuList.contentHeight + Tokens.space.xs * 2)
        z: 101
        radius: Tokens.radius.card
        color: dropdownRoot.theme.getColor("surface")
        border.width: Tokens.space.hairline
        border.color: Qt.alpha(dropdownRoot.theme.getColor("outlineVariant"), 0.45)
        clip: true

        layer.enabled: Tokens.shadowsEnabled && menuPanel.visible
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.alpha(dropdownRoot.theme.getColor("shadow"), 0.4)
            shadowBlur: 0.75
            shadowVerticalOffset: Tokens.space.tight
        }

        ListView {
            id: menuList
            anchors.fill: parent
            anchors.margins: Tokens.space.xs
            model: dropdownRoot.options || []
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            spacing: Tokens.space.micro

            delegate: Rectangle {
                id: optionItem
                width: menuList.width
                height: dropdownRoot.itemHeight
                radius: Tokens.radius.control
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
                    anchors.leftMargin: Tokens.space.md
                    anchors.rightMargin: Tokens.space.md
                    spacing: Tokens.space.sm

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
                        size: Tokens.icon.sm
                        icon: "actions/check.svg"
                        color: dropdownRoot.theme.getColor("onPrimary")
                    }
                }

                ActionArea {
                    id: optionArea
                    highlight: dropdownRoot.theme.getColor("primary")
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
