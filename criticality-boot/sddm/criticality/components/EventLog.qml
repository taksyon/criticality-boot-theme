// criticality-boot/sddm/criticality/components/EventLog.qml
import QtQuick
import "../Pal.js" as P

// Sequence-of-events recorder: timestamped lines, newest at the bottom.
// `add(source, text, level)` appends one; level is "info", "ok", "warn"
// or "alarm". Routine plant chatter fills in while nothing else happens.
// Under the newest line a prompt waits, its cursor blinking with `t` (the
// board's time, ms).
Item {
    id: log
    property real u: 1
    property bool running: true
    property int capacity: 11
    property real t: 0
    clip: true

    ListModel { id: lines }

    function stamp(d) { return Qt.formatTime(d, "HH:mm:ss"); }
    function add(source, text, level, when) {
        lines.append({ t: stamp(when || new Date()), src: source, msg: text, level: level || "info" });
        while (lines.count > capacity) lines.remove(0);
    }
    function colorOf(level) {
        return level === "alarm" ? P.red : level === "warn" ? P.amber : level === "ok" ? P.teal : P.text;
    }

    readonly property var chatter: [
        ["CHEM", "BORON 1204 PPM  ·  SAMPLE NORMAL", "info"],
        ["ROD", "BANK D STEP  ·  TAVG ON PROGRAM", "info"],
        ["FW", "HTR 5A IN SERVICE  ·  DT 14 °C", "info"],
        ["TURB", "GOVERNOR VALVES 82 %  ·  STEADY", "info"],
        ["RAD", "STACK MONITOR  ·  BACKGROUND", "ok"],
        ["CW", "TOWER FANS 3/4  ·  APPROACH 6 °C", "info"],
        ["GRID", "DISPATCH  ·  HOLD 1180 MWe", "info"],
        ["PZR", "SPRAY VALVE MODULATING", "info"],
        ["NIS", "POWER RANGE N41-44 TRACKING", "ok"],
        ["CVCS", "LETDOWN 12 m3/h  ·  NORMAL", "info"]
    ]

    Timer {
        interval: 9000; repeat: true; running: log.running
        onTriggered: {
            var c = log.chatter[Math.floor(Math.random() * log.chatter.length)];
            log.add(c[0], c[1], c[2]);
            interval = 7000 + Math.random() * 9000;
        }
    }

    Column {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        spacing: 6 * log.u
        Repeater {
            model: lines
            Row {
                spacing: 14 * log.u
                Text {
                    text: model.t
                    color: P.overlay0
                    font { family: "Hack"; pixelSize: 12 * log.u }
                }
                Text {
                    width: 52 * log.u
                    text: model.src
                    color: log.colorOf(model.level)
                    font { family: "Hack"; pixelSize: 12 * log.u; weight: Font.Bold; letterSpacing: 1 * log.u }
                }
                Text {
                    text: model.msg
                    color: model.level === "info" ? P.subtext0 : log.colorOf(model.level)
                    font { family: "Hack"; pixelSize: 12 * log.u; letterSpacing: 1 * log.u }
                }
            }
        }
        Row {
            spacing: 14 * log.u
            Text {
                text: "SOE>"
                color: P.overlay0
                font { family: "Hack"; pixelSize: 12 * log.u; weight: Font.Bold }
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 8 * log.u; height: 14 * log.u
                color: P.teal
                visible: Math.floor(log.t / 500) % 2 === 0
            }
        }
    }
}
