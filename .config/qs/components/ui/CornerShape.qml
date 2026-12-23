import QtQuick
import "../../design"

Canvas {
    property int cornerRadius: Tokens.radius.base
    property bool alignRight: false
    property bool alignBottom: false
    property color color: Tokens.fallback.black

    implicitWidth: cornerRadius
    implicitHeight: cornerRadius
    antialiasing: true
    onColorChanged: requestPaint()
    onAlignRightChanged: requestPaint()
    onAlignBottomChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.clearRect(0, 0, width, height);
        const r = Math.min(width, height);
        if (r <= 0) return;
        ctx.translate(alignRight ? width : 0, alignBottom ? height : 0);
        ctx.scale(alignRight ? -1 : 1, alignBottom ? -1 : 1);
        ctx.fillStyle = color;
        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.lineTo(r, 0);
        ctx.arc(r, r, r, Math.PI * 1.5, Math.PI, true);
        ctx.closePath();
        ctx.fill();
    }
}
