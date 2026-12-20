// criticality-boot/sddm/criticality/components/GuardedScram.qml
import QtQuick
import "../Pal.js" as P

// Shutdown: a red mushroom button under a hinged safety guard.
// Click the guard to lift it, then press SCRAM. The guard drops back
// down by itself after a few seconds.
Item {
    id: s
    property real u: 1
    property bool open: false
    signal fired()

    width: 250 * u
    height: 370 * u

    Timer { id: autoClose; interval: 6000; onTriggered: s.open = false }
    onOpenChanged: if (open) autoClose.restart()

    // hazard-striped mounting plate
    Canvas {
        id: plate
        y: 40 * s.u                       // headroom for the lifted guard
        width: parent.width; height: parent.width
        onWidthChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); ctx.reset();
            var w = width, b = 18 * s.u;
            ctx.fillStyle = P.amber;
            ctx.fillRect(0, 0, w, w);
            ctx.save();
            ctx.beginPath(); ctx.rect(0, 0, w, w); ctx.clip();
            ctx.fillStyle = "#0a0a0a";
            for (var x = -w; x < 2 * w; x += 28 * s.u) {
                ctx.beginPath();
                ctx.moveTo(x, w); ctx.lineTo(x + 14 * s.u, w); ctx.lineTo(x + 14 * s.u + w, 0); ctx.lineTo(x + w, 0);
                ctx.closePath(); ctx.fill();
            }
            ctx.restore();
            ctx.fillStyle = "#0a0a0a";
            ctx.fillRect(b, b, w - 2 * b, w - 2 * b);
            ctx.strokeStyle = P.surface2; ctx.lineWidth = s.u;
            ctx.strokeRect(b + 0.5, b + 0.5, w - 2 * b - 1, w - 2 * b - 1);
        }
    }

    // mushroom button
    Item {
        id: button
        width: 150 * s.u; height: width
        anchors.centerIn: plate
        scale: btnMa.pressed ? 0.94 : 1
        Behavior on scale { NumberAnimation { duration: 80 } }
        Rectangle {
            anchors { fill: parent; margins: -10 * s.u }
            radius: width / 2
            color: "transparent"
            border.color: s.open ? Qt.rgba(1, 0.28, 0.3, glowPulse) : "transparent"
            border.width: 6 * s.u
            property real glowPulse: 0.6
            SequentialAnimation on glowPulse {
                loops: Animation.Infinite; running: s.open
                NumberAnimation { to: 0.15; duration: 400 }
                NumberAnimation { to: 0.8; duration: 400 }
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#ff8a8d" }
                GradientStop { position: 0.35; color: "#ff474c" }
                GradientStop { position: 1.0; color: "#5a0507" }
            }
            border.color: "#2b0607"; border.width: 3 * s.u
        }
        Rectangle {        // specular highlight
            x: parent.width * 0.22; y: parent.height * 0.1
            width: parent.width * 0.45; height: parent.height * 0.22
            radius: height / 2
            color: Qt.rgba(1, 1, 1, 0.22)
        }
        Text {
            anchors.centerIn: parent
            text: "SCRAM"
            color: "#2b0607"
            font { family: "Hack"; pixelSize: 24 * s.u; weight: Font.ExtraBold; letterSpacing: 3 * s.u }
        }
        MouseArea {
            id: btnMa
            anchors.fill: parent
            enabled: s.open
            cursorShape: Qt.PointingHandCursor
            onClicked: s.fired()
        }
    }

    // hinged clear guard (hinge on the top edge)
    Item {
        id: guard
        width: 190 * s.u; height: 190 * s.u
        anchors.horizontalCenter: plate.horizontalCenter
        y: plate.y + (plate.height - height) / 2
        transform: Rotation {
            origin.x: guard.width / 2; origin.y: 0
            axis { x: 1; y: 0; z: 0 }
            angle: s.open ? 106 : 0
            Behavior on angle { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
        }
        Rectangle {
            anchors.fill: parent
            radius: 12 * s.u
            color: Qt.rgba(0.55, 0.91, 0.86, 0.10)
            border.color: Qt.rgba(0.55, 0.91, 0.86, 0.55)
            border.width: 2 * s.u
        }
        Rectangle {          // glare strip
            x: 18 * s.u; y: 14 * s.u
            width: parent.width * 0.55; height: 6 * s.u; radius: 3 * s.u
            color: Qt.rgba(1, 1, 1, 0.18)
        }
        Rectangle {          // hinge barrel
            width: parent.width * 0.7; height: 10 * s.u; radius: 5 * s.u
            anchors.horizontalCenter: parent.horizontalCenter
            y: -5 * s.u
            color: P.outline
        }
        Text {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 12 * s.u }
            visible: !s.open
            text: "LIFT GUARD"
            color: Qt.rgba(0.55, 0.91, 0.86, 0.8)
            font { family: "Hack"; pixelSize: 12 * s.u; weight: Font.Bold; letterSpacing: 3 * s.u }
        }
        MouseArea {
            anchors.fill: parent
            enabled: !s.open
            cursorShape: Qt.PointingHandCursor
            onClicked: s.open = true
        }
    }

    Column {
        anchors { top: plate.bottom; topMargin: 16 * s.u; horizontalCenter: plate.horizontalCenter }
        spacing: 4 * s.u
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "REACTOR TRIP"
            color: P.red
            font { family: "Hack"; pixelSize: 16 * s.u; weight: Font.Bold; letterSpacing: 4 * s.u }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: s.open ? "ARMED  ·  PRESS TO SHUT DOWN" : "SHUT DOWN"
            color: s.open ? P.amber : P.overlay0
            font { family: "Hack"; pixelSize: 11 * s.u; letterSpacing: 2 * s.u }
        }
    }
}
