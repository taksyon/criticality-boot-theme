// criticality-boot/sddm/criticality/components/AuxBoard.qml
import QtQuick
import "../Pal.js" as P

// The auxiliary board for every screen but the operator console's: a plant
// mimic over rod positions, the generator on the grid and the
// sequence-of-events recorder. Nothing here takes input; it listens to the
// same `sddm` signals as the console, so login attempts show up in its log.
// Laid out on the same 1920×1200 board as Main.qml, scaled by `u`.
//
// The board refreshes like a plant computer's display: every `refreshMs`
// (theme.conf plantRefreshHz) one tick steps everything that moves (flow,
// pumps, rotor, lamps, the log's cursor, the status line) and nothing
// animates in between, so the screen redraws at that rate and is otherwise
// still. Motion is a function of `t`, the time those ticks add up to, so the
// rate sets how smooth it looks, not how fast anything goes.
Item {
    id: aux
    property real u: 1
    property bool running: true
    property string unitName: "UNIT 01"
    property string hostName: ""
    property string consoleOutput: ""   // output the console is on, if known
    property int consoleSide: 0         // -1 left of this screen, 1 right, 0 unknown
    property string consoleNote: ""     // how to get there, e.g. "SWIPE RIGHT"
    property real power: 100
    property real outletTemp: 324
    property real pressure: 15.51

    width: 1920 * u
    height: 1200 * u

    // the refresh
    property int refreshMs: 100
    property int tick: 0
    readonly property real t: tick * refreshMs  // ms of plant time
    function pad(n, w) { return ("0000" + n).slice(-w); }
    Timer {
        interval: aux.refreshMs; repeat: true; running: aux.running
        onTriggered: aux.tick++
    }

    // generator on the grid: frequency wanders by a few mHz, the
    // synchroscope pointer with it
    property real freq: 60.0
    property real slip: 0
    Timer {
        interval: 1500; repeat: true; running: aux.running
        onTriggered: {
            aux.freq = 60 + (Math.random() - 0.5) * 0.03;
            aux.slip = (aux.freq - 60) * 600;
        }
    }

    Connections {
        target: typeof sddm === "undefined" ? null : sddm
        function onLoginFailed() { events.add("AUTH", "PASSKEY REJECTED AT CONSOLE", "alarm"); }
        function onLoginSucceeded() { events.add("SHIFT", "OPERATOR ON SHIFT  ·  HANDOVER", "ok"); }
    }

    // ---- top bar
    Item {
        x: 48 * aux.u; y: 22 * aux.u
        width: 1824 * aux.u; height: 44 * aux.u
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "TURBINE HALL  //  " + aux.unitName
            color: P.text
            font { family: "Hack"; pixelSize: 16 * aux.u; weight: Font.Medium; letterSpacing: 5 * aux.u }
        }
        Text {
            anchors.centerIn: parent
            text: (aux.hostName || "").toUpperCase() + "  ·  AUX BOARD"
            color: P.overlay0
            font { family: "Hack"; pixelSize: 14 * aux.u; letterSpacing: 6 * aux.u }
        }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 12 * aux.u
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 12 * aux.u; height: width; radius: width / 2
                color: P.amber
                opacity: Math.floor(aux.t / 900) % 2 ? 0.25 : 1
            }
            Text {
                text: "GRID SYNCHRONISED"
                color: P.amber
                font { family: "Hack"; pixelSize: 15 * aux.u; weight: Font.Bold; letterSpacing: 5 * aux.u }
            }
        }
    }

    // ==================================================== plant mimic ===
    Panel {
        x: 48 * aux.u; y: 88 * aux.u
        width: 1824 * aux.u; height: 600 * aux.u
        u: aux.u
        title: "PLANT OVERVIEW"
        tag: "PRIMARY  ·  SECONDARY  ·  GRID  ·  SCAN " + aux.pad(aux.tick % 10000, 4)
             + "  ·  " + Math.round(1000 / aux.refreshMs) + " Hz"
        accent: P.teal

        PlantMimic {
            anchors.fill: parent
            u: aux.u
            running: aux.running
            tick: aux.tick
            tickMs: aux.refreshMs
            power: aux.power
            outletTemp: aux.outletTemp
            pressure: aux.pressure
            freq: aux.freq
        }
    }

    // ====================================================== rod banks ===
    Panel {
        x: 48 * aux.u; y: 710 * aux.u
        width: 560 * aux.u; height: 388 * aux.u
        u: aux.u
        title: "ROD POSITION"
        tag: "STEPS WITHDRAWN"
        accent: P.amber

        RodBanks { anchors.fill: parent; u: aux.u; running: aux.running }
    }

    // ===================================================== generator ===
    Panel {
        x: 680 * aux.u; y: 710 * aux.u
        width: 560 * aux.u; height: 388 * aux.u
        u: aux.u
        title: "GENERATOR"
        tag: "MAIN BREAKER CLOSED"
        accent: P.red

        Synchroscope {
            u: aux.u
            x: 26 * aux.u; y: 34 * aux.u
            slip: aux.slip
        }
        Text {
            x: 26 * aux.u; y: 262 * aux.u
            width: 210 * aux.u
            horizontalAlignment: Text.AlignHCenter
            text: "SYNCHROSCOPE"
            color: P.overlay0
            font { family: "Hack"; pixelSize: 11 * aux.u; letterSpacing: 2 * aux.u }
        }

        Column {
            x: 270 * aux.u; y: 30 * aux.u
            spacing: 10 * aux.u

            Text {
                text: "GROSS OUTPUT  ·  MWe"
                color: P.overlay0
                font { family: "Hack"; pixelSize: 11 * aux.u; letterSpacing: 2 * aux.u }
            }
            Row {
                spacing: 6 * aux.u
                readonly property string digits: ("0000" + Math.round(aux.power * 11.8)).slice(-4)
                Repeater {
                    model: 4
                    SevenSeg { u: aux.u; width: 44 * aux.u; height: 76 * aux.u; ch: parent.digits[index]; lit: P.teal; unlit: "#0a1a18" }
                }
            }
            Item { width: 1; height: 8 * aux.u }
            Text {
                text: "FREQUENCY  ·  Hz"
                color: P.overlay0
                font { family: "Hack"; pixelSize: 11 * aux.u; letterSpacing: 2 * aux.u }
            }
            Row {
                spacing: 5 * aux.u
                readonly property string digits: aux.freq.toFixed(2).replace(".", "")
                SevenSeg { u: aux.u; width: 34 * aux.u; height: 58 * aux.u; ch: parent.digits[0]; lit: P.amber; unlit: "#1a1408" }
                SevenSeg { u: aux.u; width: 34 * aux.u; height: 58 * aux.u; ch: parent.digits[1]; lit: P.amber; unlit: "#1a1408" }
                Item {
                    width: 8 * aux.u; height: 58 * aux.u
                    Rectangle { y: parent.height - 9 * aux.u; width: 7 * aux.u; height: width; color: P.amber }
                }
                SevenSeg { u: aux.u; width: 34 * aux.u; height: 58 * aux.u; ch: parent.digits[2]; lit: P.amber; unlit: "#1a1408" }
                SevenSeg { u: aux.u; width: 34 * aux.u; height: 58 * aux.u; ch: parent.digits[3]; lit: P.amber; unlit: "#1a1408" }
            }
        }
        Text {
            x: 270 * aux.u; y: 290 * aux.u
            text: "22 kV  ·  PF 0.98  ·  " + Math.round(aux.power * 2.1) + " MVAR"
            color: P.subtext0
            font { family: "Hack"; pixelSize: 11 * aux.u; letterSpacing: 1 * aux.u }
        }
    }

    // ============================================= sequence of events ===
    Panel {
        x: 1312 * aux.u; y: 710 * aux.u
        width: 560 * aux.u; height: 388 * aux.u
        u: aux.u
        title: "SEQUENCE OF EVENTS"
        tag: "SOE RECORDER"
        accent: P.teal

        EventLog {
            id: events
            anchors { fill: parent; leftMargin: 24 * aux.u; rightMargin: 20 * aux.u; topMargin: 16 * aux.u; bottomMargin: 30 * aux.u }
            u: aux.u
            running: aux.running
            t: aux.t
        }
    }

    // ---- bottom bar
    Item {
        x: 48 * aux.u; y: 1122 * aux.u
        width: 1824 * aux.u; height: 44 * aux.u
        Text {
            id: pointer
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: aux.consoleSide > 0 ? undefined : parent.left
            anchors.right: aux.consoleSide > 0 ? parent.right : undefined
            text: (aux.consoleSide < 0 ? "◄  " : "") + "OPERATOR CONSOLE"
                  + (aux.consoleOutput ? "  ·  " + aux.consoleOutput : "")
                  + (aux.consoleNote ? "  ·  " + aux.consoleNote : "")
                  + (aux.consoleSide > 0 ? "  ►" : "")
            color: P.red
            font { family: "Hack"; pixelSize: 13 * aux.u; weight: Font.Bold; letterSpacing: 3 * aux.u }
            opacity: Math.floor(aux.t / 550) % 4 === 3 ? 0.45 : 1
        }
        // status line: two items at a time, a new pair every 4 s
        Text {
            readonly property var items: [
                "TURBINE › 3600 RPM", "MAIN BREAKER › CLOSED",
                "CONDENSER › VACUUM NORMAL", "FEEDWATER › 3 PUMPS RUNNING",
                "ROD CONTROL › AUTO", "SWITCHYARD › 345 kV"
            ]
            readonly property int pages: Math.ceil(items.length / 2)
            readonly property int pageNo: Math.floor(aux.t / 4000) % pages
            anchors {
                left: aux.consoleSide > 0 ? parent.left : pointer.right
                right: aux.consoleSide > 0 ? pointer.left : parent.right
                leftMargin: aux.consoleSide > 0 ? 0 : 40 * aux.u
                rightMargin: aux.consoleSide > 0 ? 40 * aux.u : 0
                verticalCenter: parent.verticalCenter
            }
            horizontalAlignment: aux.consoleSide > 0 ? Text.AlignLeft : Text.AlignRight
            elide: Text.ElideRight
            text: "[" + (pageNo + 1) + "/" + pages + "]   "
                  + items.slice(pageNo * 2, pageNo * 2 + 2).join("   ·   ")
            color: P.overlay0
            font { family: "Hack"; pixelSize: 13 * aux.u; letterSpacing: 3 * aux.u }
        }
    }

    Component.onCompleted: {
        var now = new Date();
        function ago(s) { return new Date(now.getTime() - s * 1000); }
        var host = (aux.hostName || "").toUpperCase();
        events.add("GRUB", "CORE COLD  ·  T-MINUS ACCEPTED", "info", ago(19));
        events.add("GRUB", "CORE COLD  ·  WITHDRAWAL AUTHORISED", "info", ago(14));
        events.add("RCS", "4 RCPs RUNNING  ·  FLOW 100 %", "ok", ago(13));
        events.add("PLYM", "ROD WITHDRAWAL  ·  SUR 1 DPM", "warn", ago(11));
        events.add("NIS", "SOURCE → INTERMEDIATE RANGE", "info", ago(9));
        events.add("PLYM", "k_eff 1.000  ·  CRITICALITY ACHIEVED", "ok", ago(6));
        events.add("TURB", "ROLL TO 3600 RPM  ·  SYNC CHECK OK", "info", ago(4));
        events.add("GRID", "MAIN BREAKER CLOSED  ·  ON LINE", "ok", ago(2));
        events.add("SDDM", "CONTROL ROOM MANNED" + (host ? "  ·  " + host : ""), "info", now);
    }
}
