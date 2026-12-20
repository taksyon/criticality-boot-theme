// criticality-boot/sddm/criticality/components/EngageButton.qml
import QtQuick
import "../Pal.js" as P

// The login button. While authenticating, hazard stripes slide across it.
Item {
    id: btn
    property real u: 1
    property bool busy: false
    signal clicked()

    height: 76 * u

    Rectangle {
        anchors.fill: parent
        color: ma.pressed ? P.red : (ma.containsMouse ? Qt.rgba(1, 0.28, 0.3, 0.16) : "transparent")
        border.color: btn.busy ? P.amber : P.red
        border.width: Math.max(1, 2 * btn.u)
    }

    // moving hazard stripes while busy
    Item {
        anchors { fill: parent; margins: 2 * btn.u }
        clip: true
        visible: btn.busy
        Canvas {
            id: stripes
            width: parent.width + 80 * btn.u; height: parent.height
            onWidthChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset();
                var w = 20 * btn.u;
                ctx.fillStyle = "rgba(255,181,71,0.22)";
                for (var x = -height; x < width; x += 2 * w) {
                    ctx.beginPath();
                    ctx.moveTo(x, height); ctx.lineTo(x + w, height);
                    ctx.lineTo(x + w + height, 0); ctx.lineTo(x + height, 0);
                    ctx.closePath(); ctx.fill();
                }
            }
            NumberAnimation on x { from: -40 * btn.u; to: 0; duration: 600; loops: Animation.Infinite; running: btn.busy }
        }
    }

    Text {
        anchors.centerIn: parent
        text: btn.busy ? "AUTHENTICATING" : "ENGAGE"
        color: ma.pressed ? P.black : (btn.busy ? P.amber : P.bright)
        font { family: "Hack"; pixelSize: 22 * btn.u; weight: Font.Bold; letterSpacing: 10 * btn.u }
    }
    Text {
        anchors { right: parent.right; rightMargin: 22 * btn.u; verticalCenter: parent.verticalCenter }
        visible: !btn.busy
        text: "ENTER"
        color: ma.pressed ? P.black : P.overlay0
        font { family: "Hack"; pixelSize: 12 * btn.u; letterSpacing: 3 * btn.u }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        enabled: !btn.busy
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
}
