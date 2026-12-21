import QtQuick
import "../../design"

Text {
    id: typoRoot

    property var theme: rootTheme
    property string colorRole: ""
    property bool mono: false
    property string variant: ""

    font.family: {
        if (mono || variant === "mono") return theme?.fontMono ?? "";
        if (typoRoot.theme && typoRoot.theme.fontFamily && typoRoot.theme.fontFamily !== "") {
            return typoRoot.theme.fontFamily;
        }
        if (root?.settingsService && root.settingsService.fontFamily) {
            return root.settingsService.fontFamily;
        }
        return "";
    }

    font.pixelSize: Design.typeScale[variant] ?? Design.baseSize

    font.weight: {
        switch (variant) {
            case "headlineLarge":
            case "displayLarge":
            case "displayMedium":
            case "titleLarge":
            case "titleMedium":
                return Font.Bold;
            case "titleSmall":
                return Font.DemiBold;
            case "bodyMedium":
            case "labelLarge":
            case "labelMedium":
            case "labelSmall":
                return Font.Medium;
            case "bodyLarge":
            case "bodySmall":
            case "caption":
            default:
                return Font.Normal;
        }
    }

    color: {
        if (colorRole !== "" && typoRoot.theme) {
            return typoRoot.theme.getColor(colorRole);
        }
        if (variant === "bodySmall" || variant === "caption" || variant === "labelSmall") {
            return typoRoot.theme.getColor("onSurfaceVariant");
        }
        if (variant === "mono") {
            return typoRoot.theme.getColor("primary");
        }
        return typoRoot.theme.getColor("onSurface");
    }

    renderType: Text.QtRendering
}
