// criticality-boot/sddm/criticality/components/Synchroscope.qml
import QtQuick
import "../Pal.js" as P

// Synchroscope: the pointer shows the phase between generator and grid.
// Locked on, it hovers at twelve o'clock, nudged by `slip`; the pointer
// jumps to each new reading (the face is painted once).
Item {
    id: sync
    property real u: 1
    property real slip: 0          // degrees off twelve o'clock

    width: 210 * u
    height: 210 * u

    Canvas {
        id: face
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var cx = width / 2, cy = height / 2, r = width * 0.44, u = sync.u;

            ctx.fillStyle = "#060606";
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.fill();
            ctx.strokeStyle = P.surface2; ctx.lineWidth = 2 * u;
            ctx.stroke();

            // in-phase window at twelve o'clock
            ctx.save();
            ctx.strokeStyle = P.teal; ctx.lineWidth = 7 * u;
            ctx.shadowColor = P.teal; ctx.shadowBlur = 10 * u;
            ctx.beginPath(); ctx.arc(cx, cy, r - 10 * u, -Math.PI / 2 - 0.2, -Math.PI / 2 + 0.2); ctx.stroke();
            ctx.restore();

            // ticks every 30°
            ctx.strokeStyle = P.overlay0;
            for (var i = 0; i < 12; i++) {
                var a = i * Math.PI / 6 - Math.PI / 2, major = i % 3 === 0;
                var r0 = r - (major ? 22 : 16) * u, r1 = r - 6 * u;
                ctx.lineWidth = (major ? 2 : 1) * u;
                ctx.beginPath();
                ctx.moveTo(cx + r0 * Math.cos(a), cy + r0 * Math.sin(a));
                ctx.lineTo(cx + r1 * Math.cos(a), cy + r1 * Math.sin(a));
                ctx.stroke();
            }

            ctx.fillStyle = P.overlay0;
            ctx.font = "bold " + Math.round(11 * u) + "px 'Hack'";
            ctx.textAlign = "center"; ctx.textBaseline = "middle";
            ctx.fillText("SLOW", cx - r * 0.5, cy + r * 0.42);
            ctx.fillText("FAST", cx + r * 0.5, cy + r * 0.42);
            ctx.fillStyle = P.teal;
            ctx.fillText("SYNC", cx, cy - r * 0.48);
        }
    }

    // pointer
    Item {
        anchors.fill: parent
        rotation: sync.slip
        Rectangle {
            x: parent.width / 2 - width / 2; y: parent.height * 0.1
            width: 4 * sync.u; height: parent.height * 0.4
            radius: width / 2
            color: P.bright
        }
    }
    Rectangle { anchors.centerIn: parent; width: 14 * sync.u; height: width; radius: width / 2; color: P.red }
}
