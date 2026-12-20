// criticality-boot/qml/scenes/Corner.qml
import QtQuick
import "../Draw.js" as D
import "../Pal.js" as P

// Top-left HUD bracket. The script rotates copies for the other corners,
// so the shape must sit symmetrically about the image diagonal.
Canvas {
    width: 96; height: 96
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        ctx.fillStyle = P.surface2;
        ctx.fillRect(14, 14, 66, 3);
        ctx.fillRect(14, 14, 3, 66);
        ctx.fillStyle = P.surface1;
        ctx.fillRect(24, 24, 24, 2);
        ctx.fillRect(24, 24, 2, 24);
        ctx.beginPath(); ctx.rect(14, 14, 9, 9);
        D.glowFill(ctx, P.red, D.rgba(P.red, 0.8), 8);
    }
}
