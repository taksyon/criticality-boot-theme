// criticality-boot/qml/scenes/Bullet.qml
import QtQuick
import "../Draw.js" as D
import "../Pal.js" as P

// One typed character = one fuel rod (10x30 body, 30x50 image).
Canvas {
    width: 30; height: 50
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        ctx.beginPath();
        ctx.rect(10, 10, 10, 30);
        D.glowFill(ctx, P.amber, D.rgba(P.amber, 0.85), 10);
        ctx.fillStyle = D.rgba("#ffffff", 0.3);
        ctx.fillRect(10, 10, 10, 4);
    }
}
