import QtQuick
import "../Pal.js" as P

// Plant log ticker scrolling along the bottom edge.
Item {
    id: t
    property real u: 1
    property string text: ""
    clip: true
    height: 24 * u

    Text {
        id: line
        anchors.verticalCenter: parent.verticalCenter
        text: t.text + "          " + t.text
        color: P.overlay0
        font { family: "JetBrains Mono"; pixelSize: 13 * t.u; letterSpacing: 3 * t.u }
        textFormat: Text.StyledText
        NumberAnimation on x {
            id: scroll
            from: 0; to: -line.implicitWidth / 2
            duration: Math.max(1, line.implicitWidth / 2 / (60 * t.u) * 1000)
            loops: Animation.Infinite
        }
    }
}
