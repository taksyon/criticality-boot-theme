// criticality-boot/sddm/criticality/components/SevenSeg.qml
import QtQuick
import "../Pal.js" as P

// One slanted 7-segment LED digit. Unlit segments stay faintly visible,
// like a real display.
Canvas {
    id: d
    property real u: 1
    property string ch: "8"
    property color lit: P.red
    property color unlit: "#1a0c0d"
    onChChanged: requestPaint()
    onLitChanged: requestPaint()
    onWidthChanged: requestPaint()

    readonly property var map: ({
        "0": "abcdef", "1": "bc", "2": "abged", "3": "abgcd", "4": "fgbc",
        "5": "afgcd", "6": "afgedc", "7": "abc", "8": "abcdefg", "9": "abcdfg",
        " ": "", "-": "g"
    })

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var w = width, h = height;
        var t = w * 0.16;                    // segment thickness
        var g = t * 0.18;                    // gap between segments
        var skew = 0.08;                     // italic slant
        var m = 3 * d.u;                     // keep the glow inside the canvas
        var T = m + t / 2, B = h - m - t / 2, M = h / 2;
        // x' = x - skew*y + skew*B: the bottom stays put, the top leans right
        ctx.setTransform(1, 0, -skew, 1, skew * B, 0);
        var L = m + t / 2, R = w - m - t / 2 - skew * (B - T);

        function hseg(x0, x1, y) {
            ctx.moveTo(x0 + g, y); ctx.lineTo(x0 + g + t / 2, y - t / 2);
            ctx.lineTo(x1 - g - t / 2, y - t / 2); ctx.lineTo(x1 - g, y);
            ctx.lineTo(x1 - g - t / 2, y + t / 2); ctx.lineTo(x0 + g + t / 2, y + t / 2);
            ctx.closePath();
        }
        function vseg(x, y0, y1) {
            ctx.moveTo(x, y0 + g); ctx.lineTo(x + t / 2, y0 + g + t / 2);
            ctx.lineTo(x + t / 2, y1 - g - t / 2); ctx.lineTo(x, y1 - g);
            ctx.lineTo(x - t / 2, y1 - g - t / 2); ctx.lineTo(x - t / 2, y0 + g + t / 2);
            ctx.closePath();
        }
        var segs = {
            a: function () { hseg(L, R, T); }, g: function () { hseg(L, R, M); }, d: function () { hseg(L, R, B); },
            f: function () { vseg(L, T, M); }, b: function () { vseg(R, T, M); },
            e: function () { vseg(L, M, B); }, c: function () { vseg(R, M, B); }
        };
        // segments go into two paths, unlit and lit, each filled once: the
        // glow is one blur pass a digit (Canvas blurs a whole canvas-sized
        // image per pass, and a pass per segment was most of a repaint)
        var on = d.map[d.ch] !== undefined ? d.map[d.ch] : "";
        var keys = "abcdefg";
        function pathOf(lit) {
            ctx.beginPath();
            for (var i = 0; i < 7; i++)
                if ((on.indexOf(keys[i]) >= 0) === lit) segs[keys[i]]();
        }
        pathOf(false);
        ctx.fillStyle = d.unlit.toString();
        ctx.fill();
        if (on.length === 0) return;
        pathOf(true);
        ctx.save();
        ctx.shadowColor = d.lit; ctx.shadowBlur = 14 * d.u;
        ctx.fillStyle = d.lit.toString();
        ctx.fill();
        ctx.restore();
        // restore() brought back the unlit fill colour too
        ctx.fillStyle = d.lit.toString();
        ctx.fill();
    }
}
