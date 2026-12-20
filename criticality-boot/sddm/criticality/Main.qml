// criticality-boot/sddm/criticality/Main.qml
import QtQuick
import "components"
import "Pal.js" as P

// ============================================================================
//  CRITICALITY — SDDM theme: the control room.
//  Plymouth ended with the core at CRITICAL; here the plant is at power and
//  waiting for an operator to take the shift.
//
//  Laid out on a 1920×1200 board; `u` scales every size so it stays crisp at
//  any resolution (2880×1800 → u = 1.5).
// ============================================================================
Rectangle {
    id: root
    width: 1920
    height: 1200
    color: "#000000"

    readonly property real u: Math.min(width / 1920, height / 1200)

    // ---- theme.conf (all optional)
    function cfg(key, fallback) {
        if (typeof config === "undefined" || config[key] === undefined || config[key] === "") return fallback;
        return config[key];
    }
    readonly property bool clock24: String(cfg("clock24", "true")) !== "false"
    readonly property string unitName: cfg("unitName", "UNIT 01")
    // output that gets the operator console, e.g. DP-3; the rest get the
    // aux board. Unset (or not connected): SDDM's primary screen.
    readonly property string primaryOutput: cfg("primaryOutput", "")
    // how often the plant overview redraws (it moves in steps, not frames)
    readonly property real plantRefreshHz: Math.max(1, Math.min(30, Number(cfg("plantRefreshHz", "10")) || 10))

    // ---- which board this screen shows
    // SDDM sets primaryScreen per window, from Qt's primary screen, which
    // need not be the one you look at; primaryOutput overrides it.
    function screenNamed(name) {
        var s = Qt.application.screens;
        for (var i = 0; i < s.length; i++) if (s[i].name === name) return s[i];
        return null;
    }
    readonly property var consoleScreen: primaryOutput !== "" ? screenNamed(primaryOutput) : null
    readonly property bool isPrimary: consoleScreen
        ? Screen.name === primaryOutput
        : (typeof primaryScreen === "undefined" ? true : primaryScreen)
    // where the console is from here: -1 left, 1 right, 0 unknown/overlapping
    readonly property int consoleSide: !consoleScreen || consoleScreen.virtualX === Screen.virtualX ? 0
        : (consoleScreen.virtualX < Screen.virtualX ? -1 : 1)

    // SDDM gives keyboard focus to Qt's primary screen; take it here when the
    // console is on another output. Retry until the window is shown and active.
    Timer {
        id: claimFocus
        property int tries: 0
        interval: 300; repeat: true
        running: root.isPrimary && root.Window.window !== null && !root.Window.active && tries < 20
        onTriggered: { tries++; root.Window.window.requestActivate(); pw.focusInput(); }
    }

    // ---- state
    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property bool busy: false
    property bool authFault: false
    property bool lampTest: false
    property bool onShift: false
    property string message: ""

    // read model roles through hidden repeaters
    Item {
        visible: false
        Repeater {
            id: users
            model: userModel
            delegate: Item {
                property string uName: model.name
                property string uReal: model.realName || ""
                property string uIcon: model.icon || ""
                property bool uNeedsPw: model.needsPassword === undefined ? true : model.needsPassword
            }
        }
        Repeater {
            id: sessions
            model: sessionModel
            delegate: Item { property string sName: model.name || model.file || "SESSION" }
        }
    }
    readonly property var user: users.count > 0 ? users.itemAt(Math.min(userIndex, users.count - 1)) : null
    readonly property string sessionName: sessions.count > 0 && sessions.itemAt(sessionIndex) ? sessions.itemAt(sessionIndex).sName : "DEFAULT"

    readonly property string layoutShort: {
        // SDDM's layout list (X11, where it can switch); under Wayland it's
        // empty, so take the layout KWin loaded from localed
        if (typeof keyboard !== "undefined" && keyboard.layouts && keyboard.layouts.length > 0) {
            var l = keyboard.layouts[keyboard.currentLayout];
            return l ? String(l.shortName).toUpperCase() : "--";
        }
        if (kbdState.item !== null && kbdState.item.layoutKnown)
            return kbdState.item.layout.toUpperCase();
        return "--";
    }

    function cycleUser(d) {
        if (users.count < 2) return;
        userIndex = (userIndex + d + users.count) % users.count;
        pw.clear();
        authFault = false;
        pw.focusInput();
    }
    function cycleSession(d) {
        if (sessions.count < 2) return;
        sessionIndex = (sessionIndex + d + sessions.count) % sessions.count;
    }
    function engage() {
        if (busy || !user) return;
        busy = true;
        message = "VERIFYING OPERATOR CREDENTIALS";
        sddm.login(user.uName, pw.text, sessionIndex);
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false;
            root.authFault = true;
            root.message = "AUTHORIZATION DENIED  ·  PASSKEY REJECTED";
            pw.clear();
            pw.shake();
            pw.focusInput();
        }
        function onLoginSucceeded() {
            root.busy = false;
            root.onShift = true;
            root.message = "OPERATOR ON SHIFT";
        }
        function onInformationMessage(msg) { root.message = String(msg).toUpperCase(); }
    }

    Keys.onPressed: function (e) {
        if (e.key === Qt.Key_PageUp) { cycleUser(-1); e.accepted = true; }
        else if (e.key === Qt.Key_PageDown) { cycleUser(1); e.accepted = true; }
        else if (e.key === Qt.Key_F10) { cycleSession(1); e.accepted = true; }
        else if (e.key === Qt.Key_Escape) { pw.clear(); scram.open = false; root.page = 0; e.accepted = true; }
    }

    // ---- keyboard state SDDM's keyboard model only tracks under X11: lock
    // keys and layout (optional module; see components/KeyboardState.qml)
    Loader {
        id: kbdState
        active: root.isPrimary
        source: "components/KeyboardState.qml"
    }
    readonly property bool ledsKnown: kbdState.item !== null && kbdState.item.locksKnown
    readonly property bool capsLock: ledsKnown ? kbdState.item.capsLock
                                               : typeof keyboard !== "undefined" && keyboard.capsLock
    readonly property bool numLock: ledsKnown ? kbdState.item.numLock
                                              : typeof keyboard !== "undefined" && keyboard.numLock

    // ---- pages: on the console's screen, a three-finger swipe left slides
    // to the plant overview and a swipe right slides back. The board follows
    // the fingers, then settles on whichever way the swipe went.
    property real page: 0                 // 0 operator console, 1 plant overview
    property real swipeFrom: 0
    readonly property real swipeSpan: 420 // finger travel for one page, in pointer units
    readonly property bool canSwipe: root.isPrimary && swipeInput.status === Loader.Ready
    Behavior on page {
        enabled: !(swipeInput.item && swipeInput.item.active)
        NumberAnimation { duration: 450; easing.type: Easing.OutCubic }
    }

    // ---- simulated plant instrumentation
    property real power: 100.0
    property real outletTemp: 324
    property real pressure: 15.51
    property real flux: 1.0
    // what's on screen right now: the console board (its animations stop
    // while it's paged away or on another screen)
    readonly property bool consoleLive: isPrimary && page < 0.999

    // the console's clock: everything that moves on the board (the core, the
    // gauges easing, the status lamp, the ticker) steps on it, 12.5 times a
    // second, the core's own frame rate. Nothing else animates while the
    // board idles, so the screen redraws at this rate, not the display's.
    property int beat: 0
    Timer {
        interval: 80; repeat: true; running: root.consoleLive
        onTriggered: root.beat++
    }

    Timer {
        interval: 2000; repeat: true; running: true
        onTriggered: {
            root.power += (100 - root.power) * 0.25 + (Math.random() - 0.5) * 0.9;
            root.outletTemp += (324 - root.outletTemp) * 0.2 + (Math.random() - 0.5) * 2.2;
            root.pressure += (15.51 - root.pressure) * 0.2 + (Math.random() - 0.5) * 0.06;
        }
    }
    Timer {
        interval: 250; repeat: true; running: root.consoleLive
        onTriggered: {
            var spike = Math.random() < 0.02 ? (Math.random() - 0.5) * 0.08 : 0;
            root.flux += (1 - root.flux) * 0.15 + (Math.random() - 0.5) * 0.008 + spike;
            fluxChart.push(root.flux);
        }
    }

    FontLoader { source: "assets/fonts/Hack-Regular.ttf" }
    FontLoader { source: "assets/fonts/Hack-Bold.ttf" }
    FontLoader { source: "assets/fonts/Hack-Italic.ttf" }
    FontLoader { source: "assets/fonts/Hack-BoldItalic.ttf" }

    // ---- background: black, with a barely-there drafting grid. Plain 1 px
    // rectangles (one batch on the GPU), not a screen-sized Canvas texture.
    Item {
        anchors.fill: parent
        readonly property real step: 48 * root.u
        readonly property color line: Qt.rgba(48 / 255, 54 / 255, 61 / 255, 0.08)
        Repeater {
            model: Math.ceil(parent.width / parent.step)
            Rectangle {
                x: Math.round((parent.width % parent.step) / 2 + index * parent.step)
                width: 1; height: parent.height
                color: parent.line
            }
        }
        Repeater {
            model: Math.ceil(parent.height / parent.step)
            Rectangle {
                y: Math.round((parent.height % parent.step) / 2 + index * parent.step)
                width: parent.width; height: 1
                color: parent.line
            }
        }
    }

    // ---- other screens: the aux board; on the console's, its second page
    Loader {
        // built up front where swipes work, so the first swipe doesn't stall
        active: !root.isPrimary || root.canSwipe
        visible: !root.isPrimary || root.page > 0.001
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: root.isPrimary ? (1 - root.page) * root.width : 0
        sourceComponent: AuxBoard {
            u: root.u
            running: !root.isPrimary || root.page > 0.001
            refreshMs: Math.round(1000 / root.plantRefreshHz)
            unitName: root.unitName
            hostName: sddm.hostName || ""
            consoleOutput: root.isPrimary ? "" : (root.consoleScreen ? root.primaryOutput : "")
            consoleSide: root.isPrimary ? -1 : root.consoleSide
            consoleNote: root.isPrimary ? "SWIPE RIGHT" : ""
            power: root.power
            outletTemp: root.outletTemp
            pressure: root.pressure
        }
    }

    // =========================================================== the board ==
    Item {
        id: board
        // stays visible off-page too, so the passkey field keeps focus
        visible: root.isPrimary
        width: 1920 * root.u
        height: 1200 * root.u
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: -root.page * root.width
        readonly property real u: root.u

        // ---- top bar
        Item {
            x: 48 * board.u; y: 22 * board.u
            width: 1824 * board.u; height: 44 * board.u
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "CONTROL ROOM  //  " + root.unitName
                color: P.text
                font { family: "Hack"; pixelSize: 16 * board.u; weight: Font.Medium; letterSpacing: 5 * board.u }
            }
            Text {
                anchors.centerIn: parent
                text: (sddm.hostName || "").toUpperCase()
                color: P.overlay0
                font { family: "Hack"; pixelSize: 14 * board.u; letterSpacing: 6 * board.u }
            }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 12 * board.u
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12 * board.u; height: width; radius: width / 2
                    color: P.teal
                    // 1 .. 0.25 and back over 1.8 s
                    opacity: 0.625 + 0.375 * Math.cos(2 * Math.PI * root.beat * 80 / 1800)
                }
                Text {
                    text: "REACTOR AT POWER"
                    color: P.teal
                    font { family: "Hack"; pixelSize: 15 * board.u; weight: Font.Bold; letterSpacing: 5 * board.u }
                }
            }
        }

        // ================================================= core monitor ====
        Panel {
            x: 48 * board.u; y: 88 * board.u
            width: 560 * board.u; height: 1010 * board.u
            u: board.u
            title: "CORE MONITOR"
            tag: "LOOP A"
            accent: P.teal

            CoreMonitor {
                id: core
                u: board.u
                x: parent.width / 2 - width / 2; y: 16 * board.u
                width: 470 * board.u; height: 470 * board.u
                tick: root.beat
                boost: root.onShift ? 0.6 : 0
                Behavior on boost { NumberAnimation { duration: 600 } }
            }

            // k_eff 1.000 — the value Plymouth finished on
            Item {
                x: 40 * board.u; y: 500 * board.u
                width: parent.width - 80 * board.u; height: 54 * board.u
                Image {
                    source: Qt.resolvedUrl("assets/keff.png")
                    width: 160 * 0.75 * board.u; height: 72 * 0.75 * board.u
                    anchors.verticalCenter: parent.verticalCenter
                    smooth: true; mipmap: true
                }
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: -14 * 0.75 * board.u
                    Repeater {
                        model: ["1", "dot", "0", "0", "0"]
                        Image {
                            source: Qt.resolvedUrl("assets/digit-c-" + modelData + ".png")
                            width: 48 * 0.75 * board.u; height: 72 * 0.75 * board.u
                            smooth: true; mipmap: true
                        }
                    }
                }
            }
            Rectangle { x: 40 * board.u; y: 566 * board.u; width: parent.width - 80 * board.u; height: Math.max(1, board.u); color: P.surface1 }

            Row {
                x: (parent.width - width) / 2; y: 584 * board.u
                spacing: 16 * board.u
                ArcGauge { u: board.u; beat: root.beat; value: root.power;      min: 0;   max: 120; warn: 105; label: "THERMAL POWER"; unit: "%";   decimals: 1; color: P.teal }
                ArcGauge { u: board.u; beat: root.beat; value: root.outletTemp; min: 250; max: 360; warn: 340; label: "CORE OUTLET";   unit: "°C";  decimals: 0; color: P.teal }
                ArcGauge { u: board.u; beat: root.beat; value: root.pressure;   min: 13;  max: 17.5; warn: 16.5; label: "PRIMARY PRESS"; unit: "MPa"; decimals: 2; color: P.teal }
            }

            StripChart {
                id: fluxChart
                u: board.u
                x: 30 * board.u; y: 790 * board.u
                width: parent.width - 60 * board.u; height: 160 * board.u
                capacity: 64            // 16 s at 4 samples a second
                label: "NEUTRON FLUX  ·  NORMALISED  ·  16 s"
                lo: 0.94; hi: 1.06
            }
        }

        // ============================================== operator console ===
        Panel {
            id: consolePanel
            x: 680 * board.u; y: 88 * board.u
            width: 560 * board.u; height: 1010 * board.u
            u: board.u
            title: "OPERATOR CONSOLE"
            tag: "SHIFT HANDOVER"
            accent: P.red

            ShiftClock {
                u: board.u
                use24: root.clock24
                running: root.consoleLive
                x: (parent.width - width) / 2; y: 34 * board.u
                width: implicitWidth; height: implicitHeight
            }

            Rectangle { x: 30 * board.u; y: 236 * board.u; width: parent.width - 60 * board.u; height: Math.max(1, board.u); color: P.surface1 }

            OperatorBadge {
                u: board.u
                x: 30 * board.u; y: 262 * board.u
                width: parent.width - 60 * board.u
                name: root.user ? root.user.uName : ""
                realName: root.user ? root.user.uReal : ""
                icon: root.user ? root.user.uIcon : ""
                index: root.userIndex
                count: users.count
                onPrev: root.cycleUser(-1)
                onNext: root.cycleUser(1)
            }

            RodPassword {
                id: pw
                u: board.u
                live: root.consoleLive
                x: 30 * board.u; y: 428 * board.u
                width: parent.width - 60 * board.u
                fault: root.authFault && text.length === 0
                disabled: root.busy
                onTextChanged: if (text.length > 0) root.authFault = false
                onAccepted: root.engage()
            }

            // session selector
            Item {
                x: 30 * board.u; y: 540 * board.u
                width: parent.width - 60 * board.u; height: 200 * board.u
                RotaryKnob {
                    id: knob
                    u: board.u
                    anchors.verticalCenter: parent.verticalCenter
                    count: sessions.count
                    currentIndex: root.sessionIndex
                    onSelected: function (i) { root.sessionIndex = i; }
                }
                Column {
                    anchors { left: knob.right; leftMargin: 26 * board.u; right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 8 * board.u
                    Text {
                        text: "REACTOR MODE  ·  SESSION"
                        color: P.overlay0
                        font { family: "Hack"; pixelSize: 12 * board.u; letterSpacing: 3 * board.u }
                    }
                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: (root.sessionIndex + 1) + "  " + root.sessionName.toUpperCase()
                        color: P.amber
                        font { family: "Hack"; pixelSize: 22 * board.u; weight: Font.Bold; letterSpacing: 2 * board.u }
                    }
                    Repeater {
                        model: sessions.count
                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            visible: index !== root.sessionIndex && index < 5
                            text: (index + 1) + "  " + (sessions.itemAt(index) ? sessions.itemAt(index).sName : "")
                            color: P.overlay0
                            font { family: "Hack"; pixelSize: 13 * board.u; letterSpacing: 1 * board.u }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.sessionIndex = index }
                        }
                    }
                }
            }

            EngageButton {
                u: board.u
                x: 30 * board.u; y: 776 * board.u
                width: parent.width - 60 * board.u
                busy: root.busy
                onClicked: root.engage()
            }

            Text {
                x: 30 * board.u; y: 872 * board.u
                width: parent.width - 60 * board.u
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: root.message
                color: root.authFault ? P.red : (root.onShift ? P.teal : P.subtext0)
                font { family: "Hack"; pixelSize: 13 * board.u; letterSpacing: 3 * board.u }
            }
        }

        // ===================================================== annunciator ===
        Panel {
            id: ann
            x: 1312 * board.u; y: 88 * board.u
            width: 560 * board.u; height: 470 * board.u
            u: board.u
            title: "ANNUNCIATOR"
            tag: anyFlashing ? "ALARM" : "NORMAL"
            accent: P.amber

            property bool flashPhase: true
            Timer { interval: 350; repeat: true; running: ann.anyFlashing; onTriggered: ann.flashPhase = !ann.flashPhase }

            readonly property bool anyFlashing: tAuth.flashing || tScram.flashing

            Grid {
                id: tiles
                x: (parent.width - width) / 2; y: 24 * board.u
                columns: 4
                spacing: 10 * board.u
                readonly property real tw: 122 * board.u
                readonly property real th: 82 * board.u

                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "REACTOR CRITICAL"; lamp: P.teal; on: true }
                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "COOLANT FLOW NORMAL"; lamp: P.teal; on: true }
                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "CAPS LOCK ON"; lamp: P.amber; on: root.capsLock }
                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "NUM LOCK ON"; lamp: P.teal; on: root.numLock }

                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "PASSKEY LOADING"; lamp: P.amber; on: pw.text.length > 0 }
                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "AUTH IN PROGRESS"; lamp: P.amber; on: root.busy }
                AnnunciatorTile { id: tAuth; u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "AUTH FAULT"; lamp: P.red; on: root.authFault; alarm: true }
                AnnunciatorTile { id: tScram; u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "SCRAM ARMED"; lamp: P.red; on: scram.open; alarm: true }

                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "NO PASSKEY REQUIRED"; lamp: P.teal; on: root.user ? !root.user.uNeedsPw : false }
                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "KBD LAYOUT " + root.layoutShort; lamp: P.teal; on: root.layoutShort !== "--" }
                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "OPERATOR ON SHIFT"; lamp: P.teal; on: root.onShift }
                AnnunciatorTile { u: board.u; width: tiles.tw; height: tiles.th; test: root.lampTest; flashPhase: ann.flashPhase
                                  label: "ACK REQUIRED"; lamp: P.amber; on: ann.anyFlashing }
            }

            Row {
                x: tiles.x; y: tiles.y + tiles.height + 22 * board.u
                spacing: 12 * board.u
                SmallButton {
                    u: board.u; label: "ACK"; accent: P.amber
                    active: ann.anyFlashing
                    onClicked: { tAuth.acked = true; tScram.acked = true; pw.focusInput(); }
                }
                SmallButton {
                    u: board.u; label: "LAMP TEST"; accent: P.teal
                    onHeld: function (down) { root.lampTest = down; }
                    onClicked: pw.focusInput()
                }
            }
            Text {
                anchors { right: parent.right; rightMargin: 24 * board.u }
                y: tiles.y + tiles.height + 34 * board.u
                text: "CLICK A FLASHING LAMP TO ACK"
                color: P.surface2
                font { family: "Hack"; pixelSize: 11 * board.u; letterSpacing: 2 * board.u }
            }
        }

        // ================================================ plant power ===
        Panel {
            x: 1312 * board.u; y: 580 * board.u
            width: 560 * board.u; height: 518 * board.u
            u: board.u
            title: "PLANT POWER CONTROL"
            tag: "SYSTEM"
            accent: P.red

            GuardedScram {
                id: scram
                u: board.u
                x: 26 * board.u; y: 6 * board.u
                visible: sddm.canPowerOff
                onFired: sddm.powerOff()
            }

            Column {
                x: 300 * board.u; y: 30 * board.u
                width: 232 * board.u
                spacing: 14 * board.u
                HoldButton {
                    width: parent.width; u: board.u
                    visible: sddm.canReboot
                    label: "TRIP & RESTART"; detail: "REBOOT  ·  HOLD"; accent: P.red
                    onFired: sddm.reboot()
                }
                HoldButton {
                    width: parent.width; u: board.u
                    visible: sddm.canSuspend
                    label: "HOT STANDBY"; detail: "SUSPEND  ·  HOLD"; accent: P.amber
                    onFired: sddm.suspend()
                }
                HoldButton {
                    width: parent.width; u: board.u
                    visible: sddm.canHibernate
                    label: "COLD STANDBY"; detail: "HIBERNATE  ·  HOLD"; accent: P.teal
                    onFired: sddm.hibernate()
                }
                HoldButton {
                    width: parent.width; u: board.u
                    visible: sddm.canHybridSleep
                    label: "WARM STANDBY"; detail: "HYBRID SLEEP  ·  HOLD"; accent: P.violet
                    onFired: sddm.hybridSleep()
                }
            }
        }

        // ---- bottom bar
        Item {
            x: 48 * board.u; y: 1122 * board.u
            width: 1824 * board.u; height: 44 * board.u
            Text {
                id: hints
                anchors.verticalCenter: parent.verticalCenter
                text: "PGUP/PGDN OPERATOR  ·  F10 MODE  ·  ENTER ENGAGE  ·  ESC CLEAR"
                      + (root.canSwipe ? "  ·  3-FINGER SWIPE ◄ PLANT" : "")
                color: P.surface2
                font { family: "Hack"; pixelSize: 12 * board.u; letterSpacing: 2 * board.u }
            }
            Ticker {
                u: board.u
                running: root.consoleLive
                anchors { left: hints.right; leftMargin: 40 * board.u; right: kbd.left; rightMargin: 30 * board.u; verticalCenter: parent.verticalCenter }
                text: "PLYMOUTH › CRITICALITY ACHIEVED   ·   PRIMARY LOOP A › FLOW NOMINAL   ·   "
                      + "UNIT › " + (sddm.hostName || "").toUpperCase() + "   ·   "
                      + "OPERATORS ON ROSTER › " + users.count + "   ·   "
                      + "REACTOR MODES › " + sessions.count + "   ·   SDDM › AWAITING OPERATOR"
            }
            SmallButton {
                id: kbd
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                u: board.u
                label: "KBD " + root.layoutShort
                accent: P.teal
                visible: typeof keyboard !== "undefined" && keyboard.layouts && keyboard.layouts.length > 1
                onClicked: {
                    keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length;
                    pw.focusInput();
                }
            }
        }
    }

    // three-finger swipes (optional module; see components/SwipeInput.qml).
    // On top, but it takes nothing except those swipes.
    Loader {
        id: swipeInput
        anchors.fill: parent
        active: root.isPrimary
        source: "components/SwipeInput.qml"
    }
    Connections {
        target: swipeInput.item
        // the first signal of a swipe: take the starting page before any
        // travel arrives (TouchpadSwipe before dd729b3 sent deltaChanged
        // before started)
        function onActiveChanged() {
            if (swipeInput.item.active) root.swipeFrom = Math.round(root.page);
        }
        function onDeltaChanged() {
            if (!swipeInput.item.active) return;
            root.page = Math.max(0, Math.min(1, root.swipeFrom - swipeInput.item.delta.x / root.swipeSpan));
        }
        function onFinished(delta) {
            // a deliberate sideways swipe picks the page; anything else springs back
            if (Math.abs(delta.x) > 40 && Math.abs(delta.x) > Math.abs(delta.y))
                root.page = delta.x < 0 ? 1 : 0;
            else
                root.page = root.swipeFrom;
        }
    }

    // ---- login success: flash the core, then fade to black
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.onShift ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 1400; easing.type: Easing.InQuad } }
        Text {
            anchors.centerIn: parent
            text: "OPERATOR ON SHIFT"
            color: P.teal
            font { family: "Hack"; pixelSize: 30 * root.u; weight: Font.Bold; letterSpacing: 12 * root.u }
        }
    }

    Component.onCompleted: pw.focusInput()
}
