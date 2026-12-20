// criticality-boot/sddm/criticality/components/CoreMonitor.qml
import QtQuick

// The live reactor core: the same 40 QML-rendered frames Plymouth plays,
// the rings turning (42 s and 25 s a revolution) and the Cherenkov glow
// breathing.
//
// Nothing animates on its own: everything is a function of `tick`, which the
// board advances every `tickMs`. On the console that's the core's own frame
// rate (80 ms, 12.5 Hz), slow enough for the rings to look smooth while the
// screen redraws 12.5 times a second instead of at the display's rate; on
// the plant overview it's that board's refresh.
//
// The 40 frames are loaded once, at the size they're shown, and stay loaded:
// a frame change only switches which one is opaque. (Swapping one Image's
// source decoded a 480 px PNG and uploaded it again on every frame, as
// Qt's cache keeps only about 2 MB of images not on screen.)
Item {
    id: mon
    property real u: 1
    property real k: 0.6 * u            // asset scale (assets are drawn for a 2160p screen)
    property real boost: 0              // 0..1, briefly raised on login success
    property int tick: 0
    property int tickMs: 80
    property bool breathing: true

    readonly property real t: tick * tickMs     // ms of plant time
    readonly property int frame: Math.floor(t / 80) % 40

    function asset(n) { return Qt.resolvedUrl("../assets/" + n); }

    Image {
        id: glow
        anchors.centerIn: parent
        width: 900 * mon.k; height: width
        source: mon.asset("glow-teal.png")
        sourceSize: Qt.size(Math.ceil(width), Math.ceil(height))
        smooth: true
        // 0.6 .. 0.95 over 5.2 s
        readonly property real breathe: mon.breathing ? 0.775 + 0.175 * Math.sin(2 * Math.PI * mon.t / 5200) : 0.8
        opacity: Math.min(1, breathe + mon.boost)
    }
    // the rings turn, so they keep their full size and mipmaps for clean edges
    Image {
        anchors.centerIn: parent
        width: 760 * mon.k; height: width
        source: mon.asset("ring-outer.png")
        smooth: true; mipmap: true
        rotation: (mon.t / 42000 * 360) % 360
    }
    Image {
        anchors.centerIn: parent
        width: 640 * mon.k; height: width
        source: mon.asset("ring-hazard.png")
        smooth: true; mipmap: true
        rotation: -(mon.t / 25000 * 360) % 360
    }
    Item {
        anchors.centerIn: parent
        width: 480 * mon.k; height: width
        Repeater {
            model: 40
            Image {
                anchors.fill: parent
                source: mon.asset("core-" + (index < 10 ? "0" : "") + index + ".png")
                sourceSize: Qt.size(Math.ceil(width), Math.ceil(height))
                asynchronous: true
                smooth: true
                // opacity, not visible: the texture stays on the GPU
                opacity: index === mon.frame ? 1 : 0
            }
        }
    }
}
