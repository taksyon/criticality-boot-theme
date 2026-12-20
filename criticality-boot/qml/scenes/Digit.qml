// criticality-boot/qml/scenes/Digit.qml
import QtQuick
import "../Draw.js" as D

// One glyph of the k_eff readout. 48x72 image; the script advances
// 34 px per glyph, so the glow padding overlaps harmlessly.
Canvas {
    width: 48; height: 72
    property string ch: "0"
    property color color: "#f9f9f7"
    property real glow: 0
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var hex = "#" + color.toString().substr(-6);
        ctx.font = "700 54px 'Hack'";
        ctx.textAlign = "center";
        if (glow > 0) {
            ctx.save();
            ctx.shadowColor = D.rgba(hex, 0.8 * glow);
            ctx.shadowBlur = 14;
            ctx.fillStyle = hex;
            ctx.fillText(ch, 24, 55);
            ctx.restore();
        }
        ctx.fillStyle = hex;
        ctx.fillText(ch, 24, 55);
    }
}
