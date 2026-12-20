// criticality-boot/sddm/criticality/components/ShiftClock.qml
import QtQuick
import "../Pal.js" as P

// LED shift clock: HH:MM in red, seconds in amber, date underneath.
Item {
    id: clock
    property real u: 1
    property bool use24: true
    property date now: new Date()
    property bool running: true

    // to the second; on again it catches up at once
    Timer { interval: 1000; repeat: true; running: clock.running; triggeredOnStart: true; onTriggered: clock.now = new Date() }

    readonly property string hhmm: Qt.formatTime(now, use24 ? "HHmm" : "hhmm")
    readonly property string ss: Qt.formatTime(now, "ss")

    implicitWidth: row.width
    implicitHeight: row.height + date.height + 14 * u

    Row {
        id: row
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8 * clock.u
        SevenSeg { u: clock.u; width: 64 * clock.u; height: 112 * clock.u; ch: clock.hhmm[0] }
        SevenSeg { u: clock.u; width: 64 * clock.u; height: 112 * clock.u; ch: clock.hhmm[1] }
        Item {
            width: 22 * clock.u; height: 112 * clock.u
            Repeater {
                model: 2
                Rectangle {
                    x: 5 * clock.u; y: (index === 0 ? 34 : 70) * clock.u
                    width: 11 * clock.u; height: width
                    color: P.red
                    opacity: Number(clock.ss) % 2 === 0 ? 1 : 0.25
                }
            }
        }
        SevenSeg { u: clock.u; width: 64 * clock.u; height: 112 * clock.u; ch: clock.hhmm[2] }
        SevenSeg { u: clock.u; width: 64 * clock.u; height: 112 * clock.u; ch: clock.hhmm[3] }
        Item { width: 6 * clock.u; height: 1 }
        Column {
            anchors.bottom: parent.bottom
            spacing: 6 * clock.u
            Text {
                text: clock.use24 ? "" : Qt.formatTime(clock.now, "AP")
                color: P.amber
                font { family: "Hack"; pixelSize: 14 * clock.u; weight: Font.Bold }
            }
            Row {
                spacing: 4 * clock.u
                SevenSeg { u: clock.u; width: 30 * clock.u; height: 52 * clock.u; ch: clock.ss[0]; lit: P.amber; unlit: "#1a1408" }
                SevenSeg { u: clock.u; width: 30 * clock.u; height: 52 * clock.u; ch: clock.ss[1]; lit: P.amber; unlit: "#1a1408" }
            }
        }
    }
    Text {
        id: date
        anchors { horizontalCenter: parent.horizontalCenter; top: row.bottom; topMargin: 14 * clock.u }
        text: Qt.formatDate(clock.now, "ddd  dd  MMM  yyyy").toUpperCase()
        color: P.subtext0
        font { family: "Hack"; pixelSize: 16 * clock.u; letterSpacing: 6 * clock.u }
    }
}
