// criticality-boot/qml/scenes/Glow.qml
import QtQuick
import "../Draw.js" as D

// Soft radial bloom behind the core. The script pulses its opacity.
Canvas {
    width: 900; height: 900
    property color color: "#4fd8c4"
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var hex = "#" + color.toString().substr(-6);
        var g = ctx.createRadialGradient(450, 450, 0, 450, 450, 450);
        g.addColorStop(0.00, D.rgba(hex, 0.46));
        g.addColorStop(0.30, D.rgba(hex, 0.22));
        g.addColorStop(0.60, D.rgba(hex, 0.07));
        g.addColorStop(1.00, D.rgba(hex, 0.0));
        ctx.fillStyle = g;
        ctx.fillRect(0, 0, width, height);
    }
}
