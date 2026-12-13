import QtQuick
import "../Pal.js" as P

// Rod position indication: four shutdown banks parked fully out, four
// control banks with D in the core trimming power. Each column fills to
// its bank's position in steps withdrawn (0 = fully inserted).
Item {
    id: rods
    property real u: 1
    property bool running: true
    readonly property int full: 228
    property var steps: [228, 228, 228, 228, 228, 228, 228, 196]
    readonly property var names: ["SA", "SB", "SC", "SD", "A", "B", "C", "D"]

    // bank D steps in and out as the rod controller chases Tavg
    Timer {
        interval: 2600; repeat: true; running: rods.running
        onTriggered: {
            var s = rods.steps.slice();
            var d = s[7] + (Math.random() < 0.5 ? -1 : 1) * (1 + Math.floor(Math.random() * 2));
            s[7] = Math.max(188, Math.min(204, d));
            rods.steps = s;
        }
    }

    readonly property real trackTop: 44 * u
    readonly property real trackH: 210 * u

    // scale
    Repeater {
        model: [228, 114, 0]
        Text {
            x: 10 * rods.u
            y: rods.trackTop + rods.trackH * (1 - modelData / rods.full) - height / 2
            text: modelData
            color: P.surface2
            font { family: "JetBrains Mono"; pixelSize: 10 * rods.u }
        }
    }

    Row {
        x: 46 * rods.u; y: 14 * rods.u
        spacing: 13 * rods.u
        Repeater {
            model: 8
            Column {
                spacing: 8 * rods.u
                readonly property bool control: index >= 4
                readonly property int pos: rods.steps[index]
                readonly property bool moving: pos < rods.full
                readonly property color lamp: moving ? P.amber : (control ? P.teal : P.green)
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: rods.names[index]
                    color: parent.moving ? P.amber : P.subtext0
                    font { family: "JetBrains Mono"; pixelSize: 13 * rods.u; weight: Font.Bold; letterSpacing: 1 * rods.u }
                }
                Rectangle {
                    width: 46 * rods.u; height: rods.trackH
                    color: "#050505"
                    border.color: P.surface1; border.width: Math.max(1, rods.u)
                    // position bar
                    Rectangle {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 4 * rods.u }
                        height: (parent.height - 8 * rods.u) * parent.parent.pos / rods.full
                        color: Qt.rgba(parent.parent.lamp.r, parent.parent.lamp.g, parent.parent.lamp.b, 0.22)
                        border.color: parent.parent.lamp; border.width: Math.max(1, rods.u)
                        Behavior on height { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
                        // rod tip
                        Rectangle {
                            width: parent.width; height: 3 * rods.u
                            color: parent.parent.parent.lamp
                        }
                    }
                    // graduations
                    Repeater {
                        model: 5
                        Rectangle {
                            x: 0; y: parent.height * (index + 1) / 6
                            width: 6 * rods.u; height: Math.max(1, rods.u)
                            color: P.surface2
                        }
                    }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: (parent.pos < 100 ? "0" : "") + parent.pos
                    color: parent.moving ? P.amber : P.text
                    font { family: "JetBrains Mono"; pixelSize: 14 * rods.u; weight: Font.Bold }
                }
            }
        }
    }

    Text {
        x: 46 * rods.u; y: 312 * rods.u
        text: "SHUTDOWN  ·  ALL OUT"
        color: P.overlay0
        font { family: "JetBrains Mono"; pixelSize: 11 * rods.u; letterSpacing: 2 * rods.u }
    }
    Text {
        anchors.right: parent.right; anchors.rightMargin: 26 * rods.u
        y: 312 * rods.u
        text: "CONTROL  ·  AUTO"
        color: P.amber
        font { family: "JetBrains Mono"; pixelSize: 11 * rods.u; letterSpacing: 2 * rods.u; weight: Font.Bold }
    }
}
