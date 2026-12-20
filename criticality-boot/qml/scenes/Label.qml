// criticality-boot/qml/scenes/Label.qml
import QtQuick
import "../Draw.js" as D

// Letter-spaced status line. Text is baked into the PNG so the theme
// never depends on which fonts made it into the initramfs.
Canvas {
    property string text: ""
    property color color: "#8b949e"
    property int px: 28
    property int spacing: 9
    property real glow: 0
    property string align: "center"
    property int w: 1300
    property int h: 64
    width: w; height: h

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var hex = "#" + color.toString().substr(-6);
        ctx.font = "500 " + px + "px 'Hack'";
        var x = align === "left" ? 4 : (align === "right" ? width - 4 : width / 2);
        var y = Math.round(height * 0.5 + px * 0.36);
        if (glow > 0) {
            ctx.save();
            ctx.shadowColor = D.rgba(hex, 0.75 * glow);
            ctx.shadowBlur = 16;
            ctx.fillStyle = hex;
            D.spacedText(ctx, text, x, y, spacing, align);
            ctx.restore();
        }
        ctx.fillStyle = hex;
        D.spacedText(ctx, text, x, y, spacing, align);
    }
}
