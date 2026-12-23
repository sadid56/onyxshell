import QtQuick
import "../../design"

Text {
    id: typoRoot

    property var theme: UiDefaults.theme
    property string colorRole: ""
    property bool mono: false
    property string variant: ""

    font.family: (mono || variant === "mono") ? (theme?.fontMono ?? "") : (theme?.fontFamily ?? "")
    font.pixelSize: Tokens.typeScale[variant] ?? Tokens.baseSize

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
