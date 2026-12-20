// criticality-boot/qml/scenes/RingHazard.qml
import QtQuick
import "../Draw.js" as D
import "../Pal.js" as P

// Hazard-striped band. Drawn once; the script counter-rotates it.
Canvas {
    width: 640; height: 640
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var TAU = D.TAU, cx = 320, cy = 320, rin = 268, rout = 284;
        var deg = Math.PI / 180;

        ctx.strokeStyle = P.surface2; ctx.lineWidth = 1.5;
        ctx.beginPath(); ctx.arc(cx, cy, (rin + rout) / 2, 0, TAU); ctx.stroke();

        function pt(r, a) { return [cx + r * Math.cos(a), cy + r * Math.sin(a)]; }

        for (var s = 0; s < 3; s++) {
            var start = (s * 120 + 10) * deg, sweep = 55 * deg;
            // dark backing for the band
            ctx.beginPath();
            ctx.arc(cx, cy, rout, start, start + sweep);
            ctx.arc(cx, cy, rin, start + sweep, start, true);
            ctx.closePath();
            ctx.fillStyle = P.base; ctx.fill();

            // stripes, clipped to the band
            ctx.save();
            ctx.clip();
            var w = 2.4 * deg, skew = 2.4 * deg;
            ctx.fillStyle = P.amber;
            for (var a = start - skew; a < start + sweep; a += 2 * w) {
                var p0 = pt(rin - 2, a), p1 = pt(rin - 2, a + w),
                    p2 = pt(rout + 2, a + w + skew), p3 = pt(rout + 2, a + skew);
                ctx.beginPath();
                ctx.moveTo(p0[0], p0[1]); ctx.lineTo(p1[0], p1[1]);
                ctx.lineTo(p2[0], p2[1]); ctx.lineTo(p3[0], p3[1]);
                ctx.closePath();
                ctx.fill();
            }
            ctx.restore();

            // outline
            ctx.beginPath();
            ctx.arc(cx, cy, rout, start, start + sweep);
            ctx.arc(cx, cy, rin, start + sweep, start, true);
            ctx.closePath();
            ctx.strokeStyle = D.rgba(P.amber, 0.9); ctx.lineWidth = 1.5;
            ctx.stroke();
        }

        // small amber pips between bands
        for (var k = 0; k < 3; k++) {
            var ak = (k * 120 + 95) * deg;
            var c = pt((rin + rout) / 2, ak);
            ctx.beginPath(); ctx.arc(c[0], c[1], 3.5, 0, TAU);
            D.glowFill(ctx, P.amber, D.rgba(P.amber, 0.8), 8);
        }
    }
}
