// criticality-boot/sddm/criticality/components/PlantMimic.qml
import QtQuick
import QtQuick.Shapes
import "../Pal.js" as P

// Plant mimic: the primary loop (vessel, pressuriser, steam generator,
// coolant pump), the steam cycle (turbine, condenser, feedwater) and the
// way out to the grid, with coolant, steam and power flowing through it.
// Laid out on a 1824×556 board (a Panel body), scaled by `u`.
//
// Nothing here animates: every moving part is a function of `t`, the
// board's time in ms, which only changes on its refresh ticks, so the screen
// redraws once a tick and holds still in between, like a display scanned by
// the plant computer. Rates are in ms, so the refresh rate doesn't change
// them.
Item {
    id: mimic
    property real u: 1
    property real power: 100       // %
    property real outletTemp: 324  // °C
    property real pressure: 15.51  // MPa
    property real freq: 60.0       // Hz
    property bool running: true
    property int tick: 0
    property int tickMs: 100
    readonly property real t: tick * tickMs

    readonly property real coldTemp: outletTemp - 33
    readonly property real mwe: power * 11.8

    function s(v) { return v * mimic.u; }

    // ---- inline parts ------------------------------------------------------

    // equipment outline: dark fill, engraved edge
    component Casing: Rectangle {
        color: P.plate
        border.color: P.overlay0
        border.width: Math.max(1, 1.5 * mimic.u)
    }

    // value readout: grey label, bright value, dim unit
    component Tag: Row {
        property string label: ""
        property string value: ""
        property string unit: ""
        property color accent: P.bright
        spacing: 8 * mimic.u
        Text {
            text: parent.label
            color: P.overlay0
            font { family: "Hack"; pixelSize: 11 * mimic.u; letterSpacing: 2 * mimic.u }
            anchors.baseline: val.baseline
        }
        Text {
            id: val
            text: parent.value
            color: parent.accent
            font { family: "Hack"; pixelSize: 15 * mimic.u; weight: Font.Bold }
        }
        Text {
            text: parent.unit
            color: P.subtext0
            font { family: "Hack"; pixelSize: 11 * mimic.u }
            anchors.baseline: val.baseline
        }
    }

    // pump: a ring with a turning three-blade impeller
    component Pump: Item {
        id: pump
        property real cx: 0
        property real cy: 0
        property color accent: P.teal
        property int period: 900        // ms a turn
        x: mimic.s(cx) - width / 2; y: mimic.s(cy) - height / 2
        width: mimic.s(52); height: width
        Rectangle {
            anchors.fill: parent; radius: width / 2
            color: P.plate
            border.color: pump.accent; border.width: Math.max(1, 2 * mimic.u)
        }
        Item {
            anchors.fill: parent
            Repeater {
                model: 3
                Rectangle {
                    x: pump.width / 2 - width / 2; y: pump.height * 0.16
                    width: 5 * mimic.u; height: pump.height * 0.34
                    radius: width / 2
                    color: pump.accent
                    transform: Rotation { origin.x: 2.5 * mimic.u; origin.y: pump.height * 0.34; angle: index * 120 }
                }
            }
            rotation: (mimic.t / pump.period * 360) % 360
        }
        Rectangle { anchors.centerIn: parent; width: 8 * mimic.u; height: width; radius: width / 2; color: P.bright }
    }

    // ---- pipes (drawn first, equipment sits on top) ------------------------

    // primary loop: hot leg out of the vessel, cold leg back in
    Pipe { u: mimic.u; color: P.red;  speed: 1.4; time: mimic.t; bore: 10
           points: [[310, 200], [540, 200]] }
    Pipe { u: mimic.u; color: P.teal; speed: 1.4; time: mimic.t; bore: 10
           points: [[540, 400], [310, 400]] }
    // pressuriser surge line
    Pipe { u: mimic.u; color: P.red; speed: 0.3; time: mimic.t; bore: 5
           points: [[420, 200], [420, 140]] }
    // main steam to the HP turbine, crossover to the LP
    Pipe { u: mimic.u; color: P.text; speed: 2.2; time: mimic.t; bore: 10
           points: [[590, 64], [590, 30], [890, 30], [890, 190]] }
    Pipe { u: mimic.u; color: P.text; speed: 2.2; time: mimic.t; bore: 6
           points: [[940, 176], [940, 118], [1040, 118], [1040, 158]] }
    // LP exhaust into the condenser
    Pipe { u: mimic.u; color: P.subtext0; speed: 1.6; time: mimic.t; bore: 14
           points: [[1110, 406], [1110, 442]] }
    // feedwater back to the steam generator
    Pipe { u: mimic.u; color: P.sky; speed: 1.2; time: mimic.t; bore: 8
           points: [[990, 490], [760, 490], [760, 330], [640, 330]] }
    // circulating water out to the cooling tower and back
    Pipe { u: mimic.u; color: P.teal; speed: 0.9; time: mimic.t; bore: 6
           points: [[1230, 462], [1470, 462]] }
    Pipe { u: mimic.u; color: P.sky; speed: 0.9; time: mimic.t; bore: 6
           points: [[1470, 500], [1230, 500]] }
    // power: generator, step-up transformer, out to the line
    Pipe { u: mimic.u; color: P.amber; speed: 3; time: mimic.t; bore: 4
           points: [[1440, 250], [1518, 250]] }
    Pipe { u: mimic.u; color: P.amber; speed: 3; time: mimic.t; bore: 4
           points: [[1596, 250], [1680, 250], [1680, 150], [1740, 150]] }

    // turbine shaft
    Rectangle { x: mimic.s(820); y: mimic.s(247); width: mimic.s(480); height: mimic.s(6); color: P.surface2 }

    // ---- primary loop ------------------------------------------------------

    // reactor vessel with the live core inside
    Casing {
        id: vessel
        x: mimic.s(90); y: mimic.s(70); width: mimic.s(220); height: mimic.s(400)
        radius: mimic.s(100)
        border.color: P.teal
        clip: true
        Item {
            anchors.centerIn: parent
            CoreMonitor { u: mimic.u; k: 0.27 * mimic.u; tick: mimic.tick; tickMs: mimic.tickMs }
        }
    }
    // pressuriser
    Casing {
        x: mimic.s(395); y: mimic.s(34); width: mimic.s(50); height: mimic.s(106)
        radius: mimic.s(25)
        // heater glow
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 5 * mimic.u }
            height: parent.height * 0.45; radius: parent.radius - 5 * mimic.u
            color: Qt.rgba(1, 0.28, 0.3, 0.22)
            // heaters cycling, 1.7 s on, 1.7 s low
            opacity: Math.floor(mimic.t / 1700) % 2 ? 0.55 : 1
        }
    }
    // steam generator with its U-tube bundle
    Casing {
        x: mimic.s(540); y: mimic.s(64); width: mimic.s(100); height: mimic.s(406)
        radius: mimic.s(50)
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Qt.rgba(1, 0.28, 0.3, 0.55); strokeWidth: 2 * mimic.u; fillColor: "transparent"
                startX: mimic.s(22); startY: mimic.s(380)
                PathLine { x: mimic.s(22); y: mimic.s(150) }
                PathArc { x: mimic.s(78); y: mimic.s(150); radiusX: mimic.s(28); radiusY: mimic.s(28) }
                PathLine { x: mimic.s(78); y: mimic.s(380) }
            }
            ShapePath {
                strokeColor: Qt.rgba(1, 0.56, 0.29, 0.5); strokeWidth: 2 * mimic.u; fillColor: "transparent"
                startX: mimic.s(34); startY: mimic.s(380)
                PathLine { x: mimic.s(34); y: mimic.s(158) }
                PathArc { x: mimic.s(66); y: mimic.s(158); radiusX: mimic.s(16); radiusY: mimic.s(16) }
                PathLine { x: mimic.s(66); y: mimic.s(380) }
            }
            ShapePath {
                strokeColor: Qt.rgba(0.31, 0.85, 0.77, 0.45); strokeWidth: 2 * mimic.u; fillColor: "transparent"
                startX: mimic.s(46); startY: mimic.s(380)
                PathLine { x: mimic.s(46); y: mimic.s(166) }
                PathArc { x: mimic.s(54); y: mimic.s(166); radiusX: mimic.s(4); radiusY: mimic.s(4) }
                PathLine { x: mimic.s(54); y: mimic.s(380) }
            }
        }
        // tube sheet
        Rectangle { x: mimic.s(8); y: mimic.s(380); width: parent.width - mimic.s(16); height: mimic.s(3); color: P.overlay0 }
    }
    Pump { cx: 425; cy: 400; accent: P.teal; period: 700 }

    // ---- steam cycle -------------------------------------------------------

    // HP and LP turbine casings, widening as the steam expands
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: P.plate; strokeColor: P.overlay0; strokeWidth: 1.5 * mimic.u
            joinStyle: ShapePath.MiterJoin
            startX: mimic.s(850); startY: mimic.s(190)
            PathLine { x: mimic.s(960); y: mimic.s(160) }
            PathLine { x: mimic.s(960); y: mimic.s(340) }
            PathLine { x: mimic.s(850); y: mimic.s(310) }
            PathLine { x: mimic.s(850); y: mimic.s(190) }
        }
        ShapePath {
            fillColor: P.plate; strokeColor: P.overlay0; strokeWidth: 1.5 * mimic.u
            joinStyle: ShapePath.MiterJoin
            startX: mimic.s(990); startY: mimic.s(160)
            PathLine { x: mimic.s(1230); y: mimic.s(92) }
            PathLine { x: mimic.s(1230); y: mimic.s(408) }
            PathLine { x: mimic.s(990); y: mimic.s(340) }
            PathLine { x: mimic.s(990); y: mimic.s(160) }
        }
    }
    // blade rows: a light stepping through them HP to LP (one row each
    // 100 ms, then a pause), the row behind it fading
    Repeater {
        model: 9
        Rectangle {
            readonly property real bx: index < 3 ? 870 + index * 34 : 1012 + (index - 3) * 36
            readonly property real rowTop: index < 3 ? 190 - (bx - 850) * 30 / 110 + 10 : 160 - (bx - 990) * 68 / 240 + 10
            x: mimic.s(bx); y: mimic.s(rowTop)
            width: mimic.s(3); height: mimic.s(2 * (250 - rowTop))
            color: P.text
            readonly property int lit: Math.floor(mimic.t / 100) % 13
            opacity: index === lit ? 0.75 : index === lit - 1 ? 0.4 : 0.18
        }
    }
    // condenser with its cooling-water tube passes
    Casing {
        x: mimic.s(990); y: mimic.s(442); width: mimic.s(240); height: mimic.s(78)
        radius: mimic.s(6)
        Repeater {
            model: 3
            Rectangle {
                x: mimic.s(14); y: mimic.s(20 + index * 18)
                width: parent.width - mimic.s(28); height: Math.max(1, 1.5 * mimic.u)
                color: Qt.rgba(0.55, 0.91, 0.86, 0.4)
            }
        }
    }
    Pump { cx: 870; cy: 490; accent: P.sky; period: 1100 }

    // generator: stator box, turning rotor
    Casing {
        x: mimic.s(1300); y: mimic.s(190); width: mimic.s(140); height: mimic.s(120)
        radius: mimic.s(8)
        border.color: P.amber
        Item {
            anchors.centerIn: parent
            width: mimic.s(76); height: width
            Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border.color: P.surface2; border.width: Math.max(1, 2 * mimic.u) }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.8; height: mimic.s(8); radius: height / 2
                color: P.amber
                // a turn a second (a two-pole rotor looks the same each half turn)
                rotation: (mimic.t / 1000 * 360) % 180
            }
            Rectangle { anchors.centerIn: parent; width: mimic.s(14); height: width; radius: width / 2; color: P.bright }
        }
    }
    // step-up transformer
    Repeater {
        model: 2
        Rectangle {
            x: mimic.s(1540 + index * 34 - 22); y: mimic.s(250 - 22)
            width: mimic.s(44); height: width; radius: width / 2
            color: "transparent"
            border.color: P.amber; border.width: Math.max(1, 2 * mimic.u)
        }
    }
    // transmission tower
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"; strokeColor: P.subtext0; strokeWidth: 2 * mimic.u
            joinStyle: ShapePath.MiterJoin
            startX: mimic.s(1700); startY: mimic.s(340)
            PathLine { x: mimic.s(1730); y: mimic.s(110) }
            PathLine { x: mimic.s(1750); y: mimic.s(110) }
            PathLine { x: mimic.s(1780); y: mimic.s(340) }
            // lattice
            PathMove { x: mimic.s(1712); y: mimic.s(250) } PathLine { x: mimic.s(1768); y: mimic.s(250) }
            PathMove { x: mimic.s(1720); y: mimic.s(190) } PathLine { x: mimic.s(1760); y: mimic.s(190) }
            PathMove { x: mimic.s(1700); y: mimic.s(340) } PathLine { x: mimic.s(1768); y: mimic.s(250) }
            PathMove { x: mimic.s(1780); y: mimic.s(340) } PathLine { x: mimic.s(1712); y: mimic.s(250) }
            PathMove { x: mimic.s(1712); y: mimic.s(250) } PathLine { x: mimic.s(1760); y: mimic.s(190) }
            PathMove { x: mimic.s(1768); y: mimic.s(250) } PathLine { x: mimic.s(1720); y: mimic.s(190) }
            // cross-arms
            PathMove { x: mimic.s(1700); y: mimic.s(150) } PathLine { x: mimic.s(1780); y: mimic.s(150) }
            PathMove { x: mimic.s(1710); y: mimic.s(120) } PathLine { x: mimic.s(1770); y: mimic.s(120) }
        }
    }
    // insulators: one lit after another along the cross-arm
    Repeater {
        model: 3
        Rectangle {
            x: mimic.s([1700, 1740, 1780][index] - 4); y: mimic.s(150 - 4)
            width: mimic.s(8); height: width; radius: width / 2
            color: P.amber
            opacity: Math.floor(mimic.t / 333) % 3 === index ? 1 : 0.25
        }
    }

    // cooling tower with a plume: six puffs 0.7 s apart, 4.2 s each to rise
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: P.plate; strokeColor: P.overlay0; strokeWidth: 1.5 * mimic.u
            startX: mimic.s(1470); startY: mimic.s(520)
            PathQuad { x: mimic.s(1494); y: mimic.s(380); controlX: mimic.s(1512); controlY: mimic.s(440) }
            PathLine { x: mimic.s(1586); y: mimic.s(380) }
            PathQuad { x: mimic.s(1610); y: mimic.s(520); controlX: mimic.s(1568); controlY: mimic.s(440) }
            PathLine { x: mimic.s(1470); y: mimic.s(520) }
        }
    }
    Repeater {
        model: 6
        Rectangle {
            id: puff
            readonly property real t: ((mimic.t + index * 700) % 4200) / 4200
            x: mimic.s(1540 + (index % 3 - 1) * 12 - t * 40) - width / 2
            y: mimic.s(372 - t * 64) - height / 2
            width: mimic.s(24 + t * 34); height: width; radius: width / 2
            color: P.subtext0
            opacity: 0.16 * (1 - t)
        }
    }

    // ---- readouts ----------------------------------------------------------

    Tag { x: mimic.s(90);  y: mimic.s(486); label: "REACTOR";  value: mimic.power.toFixed(1); unit: "% RTP"; accent: P.teal }
    Tag { x: mimic.s(330); y: mimic.s(214); label: "T HOT";    value: mimic.outletTemp.toFixed(0); unit: "°C"; accent: P.red }
    Tag { x: mimic.s(330); y: mimic.s(436); label: "T COLD";   value: mimic.coldTemp.toFixed(0); unit: "°C"; accent: P.teal }
    Tag { x: mimic.s(460); y: mimic.s(40);  label: "PZR";      value: mimic.pressure.toFixed(2); unit: "MPa" }
    Tag { x: mimic.s(540); y: mimic.s(486); label: "SG 1A";    value: (mimic.pressure * 0.445).toFixed(2); unit: "MPa" }
    Tag { x: mimic.s(640); y: mimic.s(-4);  label: "MAIN STEAM"; value: (mimic.power * 16.4).toFixed(0); unit: "kg/s" }
    Tag { x: mimic.s(1070); y: mimic.s(44); label: "TURBINE";  value: (mimic.freq * 60).toFixed(0); unit: "RPM" }
    Tag { x: mimic.s(1290); y: mimic.s(150); label: "GEN";     value: mimic.mwe.toFixed(0); unit: "MWe"; accent: P.amber }
    Tag { x: mimic.s(1650); y: mimic.s(360); label: "GRID";    value: "345"; unit: "kV"; accent: P.amber }
    Tag { x: mimic.s(1000); y: mimic.s(528); label: "CONDENSER"; value: (5.1 + (mimic.outletTemp - 324) * 0.02).toFixed(1); unit: "kPa" }
    Tag { x: mimic.s(790); y: mimic.s(522); label: "FEED";     value: (mimic.power * 16.6).toFixed(0); unit: "kg/s"; accent: P.sky }
    Tag { x: mimic.s(1466); y: mimic.s(528); label: "TOWER";   value: "31"; unit: "°C"; accent: P.sky }
}
