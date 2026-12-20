// criticality-boot/sddm/criticality/components/SmallButton.qml
import QtQuick
import "../Pal.js" as P

Rectangle {
    id: b
    property real u: 1
    property string label: ""
    property color accent: P.outline
    property bool active: false
    signal held(bool down)
    signal clicked()

    height: 40 * u
    width: txt.implicitWidth + 36 * u
    color: ma.pressed || active ? Qt.rgba(accent.r, accent.g, accent.b, 0.25) : (ma.containsMouse ? P.mantle : "transparent")
    border.color: ma.containsMouse || active ? accent : P.surface2
    border.width: Math.max(1, u)
    Text {
        id: txt
        anchors.centerIn: parent
        text: b.label
        color: ma.containsMouse || b.active ? P.bright : P.subtext0
        font { family: "Hack"; pixelSize: 13 * b.u; weight: Font.Medium; letterSpacing: 3 * b.u }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: b.clicked()
        onPressedChanged: b.held(pressed)
    }
}
