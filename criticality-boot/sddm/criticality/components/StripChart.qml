import QtQuick
import "../Pal.js" as P

// Chart recorder: a trace scrolls left as new samples arrive.
Item {
    id: chart
    property real u: 1
    property string label: ""
    property int capacity: 150
    property real lo: 0.9
    property real hi: 1.1
    property var samples: []
    property color color: P.teal

    function push(v) {
        var s = samples;
        s.push(v);
        if (s.length > capacity) s.shift();
        samples = s;
        cv.requestPaint();
    }

    Text {
        id: title
        text: chart.label
        color: P.overlay0
        font { family: "JetBrains Mono"; pixelSize: 11 * chart.u; letterSpacing: 2 * chart.u }
    }
    Text {
        anchors.right: parent.right
        text: chart.samples.length ? chart.samples[chart.samples.length - 1].toFixed(3) : ""
        color: chart.color
        font { family: "JetBrains Mono"; pixelSize: 12 * chart.u; weight: Font.Bold }
    }

    Canvas {
        id: cv
        anchors { left: parent.left; right: parent.right; top: title.bottom; topMargin: 6 * chart.u; bottom: parent.bottom }
        onWidthChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var w = width, h = height, u = chart.u;
            ctx.fillStyle = "#050505";
            ctx.fillRect(0, 0, w, h);

            // paper grid
            ctx.strokeStyle = P.mantle;
            ctx.lineWidth = 1;
            for (var gx = 0; gx <= 10; gx++) {
                ctx.beginPath(); ctx.moveTo(gx * w / 10, 0); ctx.lineTo(gx * w / 10, h); ctx.stroke();
            }
            for (var gy = 0; gy <= 4; gy++) {
                ctx.beginPath(); ctx.moveTo(0, gy * h / 4); ctx.lineTo(w, gy * h / 4); ctx.stroke();
            }
            // nominal line
            ctx.strokeStyle = "rgba(255,71,76,0.35)";
            ctx.beginPath(); ctx.moveTo(0, h / 2); ctx.lineTo(w, h / 2); ctx.stroke();

            var s = chart.samples, n = s.length;
            if (n < 2) return;
            var step = w / (chart.capacity - 1), x0 = w - (n - 1) * step;
            function yOf(v) { return h - (v - chart.lo) / (chart.hi - chart.lo) * h; }

            ctx.save();
            ctx.shadowColor = chart.color; ctx.shadowBlur = 8 * u;
            ctx.strokeStyle = chart.color.toString();
            ctx.lineWidth = 1.6 * u;
            ctx.beginPath();
            for (var i = 0; i < n; i++) {
                var x = x0 + i * step, y = yOf(s[i]);
                if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
            }
            ctx.stroke();
            ctx.restore();

            // pen
            ctx.fillStyle = P.amber;
            ctx.beginPath(); ctx.arc(w - 1, yOf(s[n - 1]), 3 * u, 0, Math.PI * 2); ctx.fill();

            ctx.strokeStyle = P.surface1;
            ctx.strokeRect(0.5, 0.5, w - 1, h - 1);
        }
    }
}
