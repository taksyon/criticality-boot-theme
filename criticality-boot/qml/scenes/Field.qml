// criticality-boot/qml/scenes/Field.qml
import QtQuick
import "../Draw.js" as D
import "../Pal.js" as P

// Passphrase field. Bullets start 190 px from the left edge of the image.
Canvas {
    width: 980; height: 100
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        ctx.fillStyle = P.base;
        ctx.fillRect(10, 10, 960, 80);
        ctx.strokeStyle = P.surface2; ctx.lineWidth = 2;
        ctx.strokeRect(11, 11, 958, 78);

        ctx.beginPath(); ctx.rect(10, 10, 6, 80);
        D.glowFill(ctx, P.amber, D.rgba(P.amber, 0.8), 12);

        ctx.font = "20px 'Hack'";
        ctx.fillStyle = P.overlay0;
        D.spacedText(ctx, "PASSKEY", 40, 58, 5, "left");
        ctx.fillStyle = P.surface2;
        ctx.fillRect(166, 26, 2, 48);

        // corner notches
        ctx.fillStyle = P.outline;
        ctx.fillRect(958, 10, 12, 2); ctx.fillRect(968, 10, 2, 12);
        ctx.fillRect(958, 88, 12, 2); ctx.fillRect(968, 78, 2, 12);
    }
}
