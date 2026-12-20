// criticality-boot/sddm/criticality/components/RodBanks.qml
import QtQuick
import "../Pal.js" as P

// Rod position indication: four shutdown banks parked fully out, four
// control banks with D in the core trimming power. Each column is a stack of
// 19 blocks, 12 steps each, lit up to its bank's position in steps withdrawn
// (0 = fully inserted); a move lights or darkens whole blocks, no easing.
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
    readonly property int blocks: 19            // full / 12

    // scale
    Repeater {
        model: [228, 114, 0]
        Text {
            x: 10 * rods.u
            y: rods.trackTop + rods.trackH * (1 - modelData / rods.full) - height / 2
            text: modelData
            color: P.surface2
            font { family: "Hack"; pixelSize: 10 * rods.u }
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
                    font { family: "Hack"; pixelSize: 13 * rods.u; weight: Font.Bold; letterSpacing: 1 * rods.u }
                }
                Rectangle {
                    id: track
                    readonly property color lamp: parent.lamp
                    // blocks lit: a part-withdrawn block counts as lit
                    readonly property int lit: Math.ceil(parent.pos / rods.full * rods.blocks)
                    width: 46 * rods.u; height: rods.trackH
                    color: "#020202"
                    border.color: P.surface1; border.width: Math.max(1, rods.u)
                    Column {
                        anchors { fill: parent; margins: 4 * rods.u }
                        spacing: 2 * rods.u
                        Repeater {
                            model: rods.blocks
                            Rectangle {
                                // top of the column first
                                readonly property int n: rods.blocks - 1 - index
                                readonly property bool on: n < track.lit
                                readonly property bool tip: n === track.lit - 1
                                width: parent.width
                                height: (parent.height - (rods.blocks - 1) * parent.spacing) / rods.blocks
                                color: tip ? track.lamp
                                     : on ? Qt.rgba(track.lamp.r, track.lamp.g, track.lamp.b, 0.32)
                                     : "#0b0b0b"
                            }
                        }
                    }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: (parent.pos < 100 ? "0" : "") + parent.pos
                    color: parent.moving ? P.amber : P.text
                    font { family: "Hack"; pixelSize: 14 * rods.u; weight: Font.Bold }
                }
            }
        }
    }

    Text {
        x: 46 * rods.u; y: 312 * rods.u
        text: "SHUTDOWN  ·  ALL OUT"
        color: P.overlay0
        font { family: "Hack"; pixelSize: 11 * rods.u; letterSpacing: 2 * rods.u }
    }
    Text {
        anchors.right: parent.right; anchors.rightMargin: 26 * rods.u
        y: 312 * rods.u
        text: "CONTROL  ·  AUTO"
        color: P.amber
        font { family: "Hack"; pixelSize: 11 * rods.u; letterSpacing: 2 * rods.u; weight: Font.Bold }
    }
}
