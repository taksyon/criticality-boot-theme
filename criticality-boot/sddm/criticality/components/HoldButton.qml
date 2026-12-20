// criticality-boot/sddm/criticality/components/HoldButton.qml
import QtQuick
import "../Pal.js" as P

// Press and hold to confirm: a bar fills while held; let go early to cancel.
Item {
    id: hb
    property real u: 1
    property string label: ""
    property string detail: ""
    property color accent: P.amber
    property int holdMs: 1200
    property real progress: 0
    signal fired()

    height: 76 * u

    NumberAnimation {
        id: fill
        target: hb; property: "progress"; to: 1
        duration: hb.holdMs * (1 - hb.progress)
        onFinished: if (hb.progress >= 1) { hb.fired(); drain.start(); }
    }
    NumberAnimation { id: drain; target: hb; property: "progress"; to: 0; duration: 250; easing.type: Easing.OutCubic }

    Rectangle {
        anchors.fill: parent
        color: "#0a0a0a"
        border.color: ma.containsMouse || hb.progress > 0 ? hb.accent : P.surface2
        border.width: Math.max(1, 1.5 * hb.u)
    }
    Rectangle {
        x: 2 * hb.u; y: 2 * hb.u
        height: parent.height - 4 * hb.u
        width: (parent.width - 4 * hb.u) * hb.progress
        color: Qt.rgba(hb.accent.r, hb.accent.g, hb.accent.b, 0.28)
    }
    Rectangle { width: 4 * hb.u; height: parent.height; color: hb.accent }

    Column {
        x: 22 * hb.u
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5 * hb.u
        Text {
            text: hb.label
            color: P.bright
            font { family: "Hack"; pixelSize: 16 * hb.u; weight: Font.Bold; letterSpacing: 3 * hb.u }
        }
        Text {
            text: hb.progress > 0 && hb.progress < 1 ? "HOLD…  " + Math.round(hb.progress * 100) + "%" : hb.detail
            color: hb.progress > 0 ? hb.accent : P.overlay0
            font { family: "Hack"; pixelSize: 11 * hb.u; letterSpacing: 2 * hb.u }
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: { drain.stop(); fill.restart(); }
        onReleased: if (hb.progress < 1) { fill.stop(); drain.start(); }
        onCanceled: { fill.stop(); drain.start(); }
    }
}
