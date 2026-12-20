// criticality-boot/qml/scenes/Core.qml
import QtQuick
import "../Draw.js" as D
import "../Pal.js" as P

// Top-down reactor core: hex fuel lattice, control rods, Cherenkov glow
// and a neutron-flux sweep. `t` runs 0 → 1 over one seamless loop, so
// every time-based term uses an integer frequency of t.
Canvas {
    id: c
    width: 480; height: 480
    property real t: 0
    onTChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var TAU = D.TAU, cx = width / 2, cy = height / 2;
        var pulse = 0.78 + 0.14 * Math.sin(TAU * t) + 0.08 * Math.sin(TAU * 3 * t + 1.3);

        // --- Cherenkov backdrop
        var g = ctx.createRadialGradient(cx, cy, 0, cx, cy, 226);
        g.addColorStop(0.0, D.rgba(P.teal, 0.26 * pulse));
        g.addColorStop(0.55, D.rgba(P.teal, 0.09 * pulse));
        g.addColorStop(1.0, D.rgba(P.teal, 0.0));
        ctx.fillStyle = g;
        ctx.beginPath(); ctx.arc(cx, cy, 226, 0, TAU); ctx.fill();

        // --- crosshair + rim ticks
        ctx.strokeStyle = D.rgba(P.surface1, 0.9);
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.moveTo(cx - 222, cy); ctx.lineTo(cx + 222, cy);
        ctx.moveTo(cx, cy - 222); ctx.lineTo(cx, cy + 222);
        ctx.stroke();
        ctx.strokeStyle = P.surface2;
        for (var k = 0; k < 72; k++) {
            var a = TAU * k / 72, r0 = (k % 6 === 0) ? 214 : 219;
            ctx.beginPath();
            ctx.moveTo(cx + r0 * Math.cos(a), cy + r0 * Math.sin(a));
            ctx.lineTo(cx + 223 * Math.cos(a), cy + 223 * Math.sin(a));
            ctx.stroke();
        }

        // --- lattice
        var s = 16, N = 7, rh = 14.2, sq3 = Math.sqrt(3);
        var rods = {"3,0":1, "0,3":1, "-3,3":1, "-3,0":1, "0,-3":1, "3,-3":1,
                    "6,-3":1, "3,3":1, "-3,6":1, "-6,3":1, "-3,-3":1, "3,-6":1};
        for (var q = -N; q <= N; q++) {
            for (var r = -N; r <= N; r++) {
                if (Math.abs(q + r) > N) continue;
                var x = cx + s * sq3 * (q + r / 2);
                var y = cy + s * 1.5 * r;
                var dist = (Math.abs(q) + Math.abs(r) + Math.abs(q + r)) / 2;
                var id = (q + 20) * 41 + (r + 20);

                if (dist === N) {                         // reflector ring
                    D.hexPath(ctx, x, y, rh);
                    ctx.fillStyle = P.surface0; ctx.fill();
                    ctx.strokeStyle = P.surface1; ctx.lineWidth = 1; ctx.stroke();
                    continue;
                }
                if (rods[q + "," + r]) {                  // control rod channel
                    D.hexPath(ctx, x, y, rh);
                    ctx.fillStyle = P.base; ctx.fill();
                    ctx.strokeStyle = P.red; ctx.lineWidth = 2; ctx.stroke();
                    ctx.beginPath(); ctx.arc(x, y, 4.2, 0, TAU);
                    D.glowFill(ctx, P.red, D.rgba(P.red, 0.9), 10);
                    continue;
                }
                if (dist === 0) {                         // instrument thimble
                    D.hexPath(ctx, x, y, rh);
                    ctx.fillStyle = P.base; ctx.fill();
                    ctx.strokeStyle = P.amber; ctx.lineWidth = 2; ctx.stroke();
                    var ip = 0.6 + 0.4 * Math.sin(TAU * 2 * t);
                    ctx.beginPath(); ctx.arc(x, y, 4.5, 0, TAU);
                    D.glowFill(ctx, D.rgba(P.amber, ip), D.rgba(P.amber, ip), 12);
                    continue;
                }

                // fuel assembly
                var radial = 1 - dist / N * 0.55;
                var freq = 1 + Math.floor(D.hash(id) * 3);
                var f = 0.5 + 0.5 * Math.sin(TAU * (freq * t + D.hash(id + 17)));
                var b = radial * (0.45 + 0.55 * f) * pulse;
                var hot = D.hash(id + 5) < 0.06 && f > 0.82;

                // assembly can: dark housing with a teal rim
                D.hexPath(ctx, x, y, rh);
                ctx.fillStyle = D.mix(P.base, P.teal, 0.10 + 0.18 * b, 1);
                ctx.fill();
                ctx.strokeStyle = D.rgba(P.teal, 0.20 + 0.35 * b);
                ctx.lineWidth = 1.2;
                ctx.stroke();
                // fuel bundle glowing inside
                D.hexPath(ctx, x, y, 6 + 3.5 * b);
                if (hot)
                    D.glowFill(ctx, D.rgba(P.amber, 0.95), D.rgba(P.amber, 1), 16);
                else
                    D.glowFill(ctx, D.mix(P.teal, P.sky, f * radial, 0.25 + 0.75 * b),
                               D.rgba(P.teal, 0.9 * b), 14 * b);
            }
        }

        // --- neutron-flux sweep (one full turn per loop)
        ctx.save();
        ctx.beginPath(); ctx.arc(cx, cy, 222, 0, TAU); ctx.clip();
        // built from thin wedges so the trailing fade is identical on every backend
        var lead = TAU * t - Math.PI / 2, slices = 48, span = Math.PI / 2.4;
        for (var w = 0; w < slices; w++) {
            var a1 = lead - span * w / slices, a0 = lead - span * (w + 1) / slices;
            var fade = Math.pow(1 - w / slices, 2.2);
            ctx.beginPath();
            ctx.moveTo(cx, cy);
            ctx.arc(cx, cy, 222, a0, a1 + 0.004);
            ctx.closePath();
            ctx.fillStyle = D.rgba(P.sky, 0.16 * fade);
            ctx.fill();
        }
        // leading edge line
        ctx.strokeStyle = D.rgba(P.sky, 0.45);
        ctx.lineWidth = 1.5;
        ctx.beginPath();
        ctx.moveTo(cx, cy);
        ctx.lineTo(cx + 222 * Math.cos(lead), cy + 222 * Math.sin(lead));
        ctx.stroke();
        ctx.restore();

        // --- pressure vessel walls
        ctx.lineWidth = 3; ctx.strokeStyle = P.surface2;
        ctx.beginPath(); ctx.arc(cx, cy, 233, 0, TAU); ctx.stroke();
        ctx.lineWidth = 1.5; ctx.strokeStyle = P.surface1;
        ctx.beginPath(); ctx.arc(cx, cy, 226, 0, TAU); ctx.stroke();
    }
}
