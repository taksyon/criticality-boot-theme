// criticality-boot/sddm/criticality/components/Ticker.qml
import QtQuick
import "../Pal.js" as P

// Plant log ticker along the bottom edge: a marquee that steps one
// character at a time (about 60 px a second), so it redraws a few times a
// second instead of every frame.
Item {
    id: t
    property real u: 1
    property string text: ""
    property bool running: true
    property int stepMs: 180
    property int steps: 0
    clip: true
    height: 24 * u

    Timer {
        interval: t.stepMs; repeat: true; running: t.running
        onTriggered: t.steps++
    }

    Text {
        id: line
        anchors.verticalCenter: parent.verticalCenter
        text: t.text + "          " + t.text
        color: P.overlay0
        font { family: "Hack"; pixelSize: 13 * t.u; letterSpacing: 3 * t.u }
        textFormat: Text.StyledText
        // one character's advance (Hack is monospaced)
        readonly property real cw: implicitWidth / Math.max(1, text.length)
        readonly property real loop: implicitWidth / 2
        x: loop > 0 ? -((t.steps * cw) % loop) : 0
    }
}
