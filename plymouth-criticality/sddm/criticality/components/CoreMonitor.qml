import QtQuick

// The live reactor core: the same 40 QML-rendered frames Plymouth plays,
// with the rings spinning on the GPU and the Cherenkov glow breathing.
Item {
    id: mon
    property real u: 1
    property real k: 0.6 * u            // asset scale (assets are drawn for a 2160p screen)
    property bool running: true
    property real boost: 0              // 0..1, briefly raised on login success
    property int frame: 0

    function asset(n) { return Qt.resolvedUrl("../assets/" + n); }

    Timer {
        interval: 80; repeat: true; running: mon.running
        onTriggered: mon.frame = (mon.frame + 1) % 40
    }

    Image {
        id: glow
        anchors.centerIn: parent
        width: 900 * mon.k; height: width
        source: mon.asset("glow-teal.png")
        smooth: true; mipmap: true
        opacity: Math.min(1, breathe + mon.boost)
        property real breathe: 0.7
        SequentialAnimation on breathe {
            loops: Animation.Infinite; running: mon.running
            NumberAnimation { to: 0.95; duration: 2600; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.6;  duration: 2600; easing.type: Easing.InOutSine }
        }
    }
    Image {
        anchors.centerIn: parent
        width: 760 * mon.k; height: width
        source: mon.asset("ring-outer.png")
        smooth: true; mipmap: true
        RotationAnimator on rotation { from: 0; to: 360; duration: 42000; loops: Animation.Infinite; running: mon.running }
    }
    Image {
        anchors.centerIn: parent
        width: 640 * mon.k; height: width
        source: mon.asset("ring-hazard.png")
        smooth: true; mipmap: true
        RotationAnimator on rotation { from: 360; to: 0; duration: 25000; loops: Animation.Infinite; running: mon.running }
    }
    Image {
        anchors.centerIn: parent
        width: 480 * mon.k; height: width
        source: mon.asset("core-" + (mon.frame < 10 ? "0" : "") + mon.frame + ".png")
        smooth: true; mipmap: true
    }
}
