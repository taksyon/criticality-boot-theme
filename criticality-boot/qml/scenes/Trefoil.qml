// criticality-boot/qml/scenes/Trefoil.qml
import QtQuick
import "../Draw.js" as D

// Radiation trefoil, shown over the core when containment is sealed
// (password prompt) and during SCRAM.
Canvas {
    width: 200; height: 200
    property color color: "#ffb547"
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var hex = "#" + color.toString().substr(-6);
        var cx = 100, cy = 100, R = 76, deg = Math.PI / 180;

        ctx.save();
        ctx.shadowColor = D.rgba(hex, 0.8);
        ctx.shadowBlur = 18;
        ctx.fillStyle = hex;
        ctx.beginPath(); ctx.arc(cx, cy, R * 0.2, 0, D.TAU); ctx.fill();
        for (var i = 0; i < 3; i++) {
            var mid = (90 + 120 * i) * deg;
            ctx.beginPath();
            ctx.arc(cx, cy, R, mid - 30 * deg, mid + 30 * deg);
            ctx.arc(cx, cy, R * 0.3, mid + 30 * deg, mid - 30 * deg, true);
            ctx.closePath();
            ctx.fill();
        }
        ctx.restore();

        ctx.strokeStyle = D.rgba(hex, 0.5);
        ctx.lineWidth = 2;
        ctx.beginPath(); ctx.arc(cx, cy, R + 14, 0, D.TAU); ctx.stroke();
    }
}
