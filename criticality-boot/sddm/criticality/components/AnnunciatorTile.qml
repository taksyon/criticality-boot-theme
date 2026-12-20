// criticality-boot/sddm/criticality/components/AnnunciatorTile.qml
import QtQuick
import "../Pal.js" as P

// One annunciator window. `on` lights it; `alarm` makes it flash until
// acknowledged (classic first-out behaviour); `test` lights it for lamp test.
Rectangle {
    id: tile
    property real u: 1
    property string label: ""
    property color lamp: P.amber
    property bool on: false
    property bool alarm: false
    property bool acked: false
    property bool flashPhase: true
    property bool test: false

    readonly property bool flashing: on && alarm && !acked
    readonly property bool lit: test || (on && (!flashing || flashPhase))

    onOnChanged: if (!on) acked = false

    color: lit ? Qt.rgba(lamp.r, lamp.g, lamp.b, 0.22) : "#0a0a0a"
    border.color: lit ? lamp : P.surface1
    border.width: Math.max(1, 1.5 * u)

    // inner bevel
    Rectangle {
        anchors { fill: parent; margins: 4 * tile.u }
        color: "transparent"
        border.color: tile.lit ? Qt.rgba(tile.lamp.r, tile.lamp.g, tile.lamp.b, 0.35) : "#121212"
        border.width: Math.max(1, tile.u)
    }
    Text {
        anchors { fill: parent; margins: 8 * tile.u }
        text: tile.label
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: tile.lit ? Qt.lighter(tile.lamp, 1.25) : P.surface2
        font { family: "Hack"; pixelSize: 12 * tile.u; weight: Font.Bold; letterSpacing: 1.5 * tile.u }
        lineHeight: 1.1
    }
    MouseArea {
        anchors.fill: parent
        onClicked: if (tile.flashing) tile.acked = true
    }
}
