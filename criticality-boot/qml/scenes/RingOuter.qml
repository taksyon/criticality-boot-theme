// criticality-boot/qml/scenes/RingOuter.qml
import QtQuick
import "../Draw.js" as D
import "../Pal.js" as P

// Instrument dial around the core. Drawn once; the script rotates it.
Canvas {
    width: 760; height: 760
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var TAU = D.TAU, cx = 380, cy = 380;

        ctx.strokeStyle = P.surface1; ctx.lineWidth = 2;
        ctx.beginPath(); ctx.arc(cx, cy, 358, 0, TAU); ctx.stroke();
        ctx.strokeStyle = D.rgba(P.surface1, 0.7); ctx.lineWidth = 1;
        ctx.beginPath(); ctx.arc(cx, cy, 326, 0, TAU); ctx.stroke();

        // ticks every 2°, majors every 20°
        for (var i = 0; i < 180; i++) {
            var a = TAU * i / 180, major = (i % 10 === 0), mid = (i % 5 === 0);
            var r0 = major ? 330 : (mid ? 338 : 343), r1 = major ? 356 : 352;
            ctx.strokeStyle = major ? P.outline : (mid ? P.overlay0 : P.surface2);
            ctx.lineWidth = major ? 2.5 : 1.5;
            ctx.beginPath();
            ctx.moveTo(cx + r0 * Math.cos(a), cy + r0 * Math.sin(a));
            ctx.lineTo(cx + r1 * Math.cos(a), cy + r1 * Math.sin(a));
            ctx.stroke();
        }

        // bearing numerals
        ctx.font = "15px 'Hack'";
        ctx.fillStyle = P.overlay0;
        ctx.textAlign = "center";
        for (var n = 0; n < 6; n++) {
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(TAU * n / 6);
            var lbl = ("00" + (n * 60)).slice(-3);
            ctx.fillText(lbl, 0, -306);
            ctx.restore();
        }

        // red index marks at 0 / 120 / 240
        for (var m = 0; m < 3; m++) {
            var am = TAU * m / 3 - Math.PI / 2;
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(am + Math.PI / 2);
            ctx.beginPath();
            ctx.moveTo(0, -362); ctx.lineTo(-9, -376); ctx.lineTo(9, -376); ctx.closePath();
            D.glowFill(ctx, P.red, D.rgba(P.red, 0.8), 10);
            ctx.restore();
        }

        // one long red arc segment (reads as "rotation" even at low speed)
        ctx.save();
        ctx.shadowColor = D.rgba(P.red, 0.8); ctx.shadowBlur = 8;
        ctx.strokeStyle = P.red; ctx.lineWidth = 3;
        ctx.beginPath(); ctx.arc(cx, cy, 366, -Math.PI / 2 + 0.25, -Math.PI / 2 + 0.95); ctx.stroke();
        ctx.restore();
        ctx.strokeStyle = D.rgba(P.red, 0.35); ctx.lineWidth = 3;
        ctx.beginPath(); ctx.arc(cx, cy, 366, Math.PI / 2 + 0.25, Math.PI / 2 + 0.5); ctx.stroke();
    }
}
