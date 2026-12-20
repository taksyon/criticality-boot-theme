// criticality-boot/sddm/criticality/components/ArcGauge.qml
import QtQuick
import QtQuick.Shapes
import "../Pal.js" as P

// 270° analogue gauge with a needle, a coloured value arc and a digital readout.
// The dial (track, warn band, ticks) is painted once; the arc and needle are
// GPU geometry, so a new value eases in without repainting anything. The
// easing steps on `beat` (the board's clock), a third of the way each beat.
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

    property int beat: 0
    property real shown: value
    onBeatChanged: {
        var d = value - shown;
        shown = Math.abs(d) < (max - min) * 0.002 ? value : shown + d / 3;
    }
    readonly property real frac: Math.max(0, Math.min(1, (shown - min) / (max - min)))
    readonly property bool hot: value > warn
    readonly property color arcColor: hot ? P.amber : color

    width: 160 * u
    height: 170 * u

    Item {
        id: dial
        width: parent.width
        height: parent.width * 0.86
        readonly property real cx: width / 2
        readonly property real cy: height * 0.56
        readonly property real r: width * 0.40

        Canvas {
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                var cx = dial.cx, cy = dial.cy, r = dial.r;
                var a0 = Math.PI * 0.75, sweep = Math.PI * 1.5;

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
            }
        }

        // value arc, over a wide faint stroke that stands in for a glow
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Qt.rgba(g.arcColor.r, g.arcColor.g, g.arcColor.b, 0.18)
                strokeWidth: 14 * g.u
                fillColor: "transparent"
                capStyle: ShapePath.FlatCap
                PathAngleArc {
                    centerX: dial.cx; centerY: dial.cy
                    radiusX: dial.r; radiusY: dial.r
                    startAngle: 135; sweepAngle: 270 * g.frac
                }
            }
            ShapePath {
                strokeColor: g.arcColor
                strokeWidth: 6 * g.u
                fillColor: "transparent"
                capStyle: ShapePath.FlatCap
                PathAngleArc {
                    centerX: dial.cx; centerY: dial.cy
                    radiusX: dial.r; radiusY: dial.r
                    startAngle: 135; sweepAngle: 270 * g.frac
                }
            }
        }

        // needle, turning about the hub
        Item {
            x: dial.cx; y: dial.cy
            rotation: 135 + 270 * g.frac
            Rectangle {
                x: -8 * g.u; y: -g.u
                width: dial.r - 6 * g.u; height: 2 * g.u
                color: P.bright
                antialiasing: true
            }
        }
        Rectangle {
            x: dial.cx - width / 2; y: dial.cy - height / 2
            width: 10 * g.u; height: width; radius: width / 2
            color: P.red
        }
    }

    Text {
        id: readout
        anchors { horizontalCenter: parent.horizontalCenter; top: dial.bottom; topMargin: -22 * g.u }
        text: g.value.toFixed(g.decimals)
        color: g.hot ? P.amber : P.bright
        font { family: "Hack"; pixelSize: 22 * g.u; weight: Font.Bold }
        Text {
            anchors { left: parent.right; leftMargin: 4 * g.u; baseline: parent.baseline }
            text: g.unit
            color: P.subtext0
            font { family: "Hack"; pixelSize: 12 * g.u }
        }
    }
    Text {
        anchors { horizontalCenter: parent.horizontalCenter; top: readout.bottom; topMargin: 4 * g.u }
        text: g.label
        color: P.overlay0
        font { family: "Hack"; pixelSize: 11 * g.u; letterSpacing: 2 * g.u }
    }
}
