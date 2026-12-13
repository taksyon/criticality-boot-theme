import QtQuick
import "../Pal.js" as P

// 270° analogue gauge with a needle, a coloured value arc and a digital readout.
Item {
    id: g
    property real u: 1
    property real value: 0
    property real min: 0
    property real max: 100
    property real warn: 1e9             // above this the arc turns amber
    property string label: ""
    property string unit: ""
    property int decimals: 0
    property color color: P.teal

    property real shown: value
    Behavior on shown { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
    onShownChanged: dial.requestPaint()

    width: 160 * u
    height: 170 * u

    Canvas {
        id: dial
        width: parent.width
        height: parent.width * 0.86
        onWidthChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var cx = width / 2, cy = height * 0.56, r = width * 0.40;
            var a0 = Math.PI * 0.75, sweep = Math.PI * 1.5;
            var f = Math.max(0, Math.min(1, (g.shown - g.min) / (g.max - g.min)));
            var hot = g.shown > g.warn;
            var col = hot ? P.amber : g.color.toString();

            ctx.lineCap = "butt";
            ctx.lineWidth = 6 * g.u;
            ctx.strokeStyle = P.surface1;
            ctx.beginPath(); ctx.arc(cx, cy, r, a0, a0 + sweep); ctx.stroke();

            // warn band
            if (g.warn < g.max) {
                var fw = (g.warn - g.min) / (g.max - g.min);
                ctx.strokeStyle = "rgba(255,181,71,0.35)";
                ctx.beginPath(); ctx.arc(cx, cy, r, a0 + sweep * fw, a0 + sweep); ctx.stroke();
            }

            // value arc
            ctx.save();
            ctx.shadowColor = col; ctx.shadowBlur = 10 * g.u;
            ctx.strokeStyle = col;
            ctx.beginPath(); ctx.arc(cx, cy, r, a0, a0 + sweep * f); ctx.stroke();
            ctx.restore();

            // ticks
            ctx.strokeStyle = P.overlay0;
            for (var i = 0; i <= 10; i++) {
                var a = a0 + sweep * i / 10, major = i % 5 === 0;
                var r0 = r - (major ? 16 : 11) * g.u, r1 = r - 7 * g.u;
                ctx.lineWidth = (major ? 2 : 1) * g.u;
                ctx.beginPath();
                ctx.moveTo(cx + r0 * Math.cos(a), cy + r0 * Math.sin(a));
                ctx.lineTo(cx + r1 * Math.cos(a), cy + r1 * Math.sin(a));
                ctx.stroke();
            }

            // needle
            var an = a0 + sweep * f;
            ctx.strokeStyle = P.bright;
            ctx.lineWidth = 2 * g.u;
            ctx.beginPath();
            ctx.moveTo(cx - 8 * g.u * Math.cos(an), cy - 8 * g.u * Math.sin(an));
            ctx.lineTo(cx + (r - 14 * g.u) * Math.cos(an), cy + (r - 14 * g.u) * Math.sin(an));
            ctx.stroke();
            ctx.fillStyle = P.red;
            ctx.beginPath(); ctx.arc(cx, cy, 5 * g.u, 0, Math.PI * 2); ctx.fill();
        }
    }

    Text {
        id: readout
        anchors { horizontalCenter: parent.horizontalCenter; top: dial.bottom; topMargin: -22 * g.u }
        text: g.shown.toFixed(g.decimals)
        color: g.shown > g.warn ? P.amber : P.bright
        font { family: "JetBrains Mono"; pixelSize: 22 * g.u; weight: Font.Bold }
        Text {
            anchors { left: parent.right; leftMargin: 4 * g.u; baseline: parent.baseline }
            text: g.unit
            color: P.subtext0
            font { family: "JetBrains Mono"; pixelSize: 12 * g.u }
        }
    }
    Text {
        anchors { horizontalCenter: parent.horizontalCenter; top: readout.bottom; topMargin: 4 * g.u }
        text: g.label
        color: P.overlay0
        font { family: "JetBrains Mono"; pixelSize: 11 * g.u; letterSpacing: 2 * g.u }
    }
}
