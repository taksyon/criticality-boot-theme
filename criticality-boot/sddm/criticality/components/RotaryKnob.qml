// criticality-boot/sddm/criticality/components/RotaryKnob.qml
import QtQuick
import "../Pal.js" as P

// Rotary selector switch. Click to step clockwise, scroll to turn either way.
// Detent marks are numbered; the pointer springs onto the selected one.
Item {
    id: knob
    property real u: 1
    property int count: 1
    property int currentIndex: 0
    signal selected(int index)

    width: 180 * u
    height: 180 * u

    readonly property real span: count <= 1 ? 0 : Math.min(270, 60 * (count - 1))
    function angleFor(i) { return count <= 1 ? 0 : -span / 2 + span * i / (count - 1); }

    onCountChanged: dial.requestPaint()

    // detents + numbers
    Canvas {
        id: dial
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); ctx.reset();
            var cx = width / 2, cy = height / 2, r = width * 0.47;
            ctx.strokeStyle = P.surface1; ctx.lineWidth = 1.5 * knob.u;
            ctx.beginPath(); ctx.arc(cx, cy, r - 18 * knob.u, 0, Math.PI * 2); ctx.stroke();
            ctx.font = "500 " + Math.round(12 * knob.u) + "px 'Hack'";
            ctx.textAlign = "center";
            for (var i = 0; i < knob.count; i++) {
                var a = (knob.angleFor(i) - 90) * Math.PI / 180;
                ctx.strokeStyle = P.outline; ctx.lineWidth = 2 * knob.u;
                ctx.beginPath();
                ctx.moveTo(cx + (r - 18 * knob.u) * Math.cos(a), cy + (r - 18 * knob.u) * Math.sin(a));
                ctx.lineTo(cx + (r - 8 * knob.u) * Math.cos(a), cy + (r - 8 * knob.u) * Math.sin(a));
                ctx.stroke();
                ctx.fillStyle = P.overlay0;
                ctx.fillText(String(i + 1), cx + r * Math.cos(a), cy + r * Math.sin(a) + 4 * knob.u);
            }
        }
    }

    // the knob itself
    Item {
        id: cap
        anchors.centerIn: parent
        width: parent.width * 0.62; height: width
        rotation: knob.angleFor(knob.currentIndex)
        Behavior on rotation { SpringAnimation { spring: 4; damping: 0.28; epsilon: 0.2 } }
        Canvas {
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset();
                var cx = width / 2, cy = height / 2, r = width / 2 - 2;
                // knurled rim
                for (var i = 0; i < 48; i++) {
                    var a = Math.PI * 2 * i / 48;
                    ctx.strokeStyle = i % 2 ? P.surface2 : P.surface1;
                    ctx.lineWidth = 3 * knob.u;
                    ctx.beginPath();
                    ctx.moveTo(cx + (r - 7 * knob.u) * Math.cos(a), cy + (r - 7 * knob.u) * Math.sin(a));
                    ctx.lineTo(cx + r * Math.cos(a), cy + r * Math.sin(a));
                    ctx.stroke();
                }
                var g = ctx.createRadialGradient(cx - r * 0.3, cy - r * 0.35, r * 0.1, cx, cy, r);
                g.addColorStop(0, "#2a2f36"); g.addColorStop(1, "#0b0c0e");
                ctx.fillStyle = g;
                ctx.beginPath(); ctx.arc(cx, cy, r - 7 * knob.u, 0, Math.PI * 2); ctx.fill();
                // pointer bar
                ctx.save();
                ctx.shadowColor = P.red; ctx.shadowBlur = 10 * knob.u;
                ctx.fillStyle = P.red;
                ctx.fillRect(cx - 3 * knob.u, cy - r + 12 * knob.u, 6 * knob.u, r * 0.55);
                ctx.restore();
                ctx.fillStyle = "#050505";
                ctx.beginPath(); ctx.arc(cx, cy, 9 * knob.u, 0, Math.PI * 2); ctx.fill();
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: if (knob.count > 0) knob.selected((knob.currentIndex + 1) % knob.count)
        onWheel: function (wheel) {
            if (knob.count < 2) return;
            var d = wheel.angleDelta.y > 0 ? -1 : 1;
            knob.selected(Math.max(0, Math.min(knob.count - 1, knob.currentIndex + d)));
        }
    }
}
