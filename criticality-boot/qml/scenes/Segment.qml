// criticality-boot/qml/scenes/Segment.qml
import QtQuick
import "../Draw.js" as D
import "../Pal.js" as P

// One cell of the rod-withdrawal bar: 34x14 body inside a 54x34 image.
Canvas {
    width: 54; height: 34
    property color fill: "#141414"
    property bool lit: false
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var hex = "#" + fill.toString().substr(-6);
        ctx.beginPath();
        ctx.rect(10, 10, 34, 14);
        if (lit) {
            D.glowFill(ctx, hex, D.rgba(hex, 0.85), 12);
            ctx.fillStyle = D.rgba("#ffffff", 0.22);       // specular strip
            ctx.fillRect(10, 10, 34, 3);
        } else {
            ctx.fillStyle = P.surface0; ctx.fill();
            ctx.strokeStyle = P.surface2; ctx.lineWidth = 1.5;
            ctx.strokeRect(10.75, 10.75, 32.5, 12.5);
        }
    }
}
