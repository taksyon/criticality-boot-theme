import QtQuick
import QtQuick.Window

// Offscreen asset renderer for the Criticality Plymouth theme.
//
//   QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software qml qml/Render.qml
//
// Walks the job list below, loads each scene, steps its `t` property
// frame by frame (no wall-clock animation, so output is deterministic)
// and saves every frame to theme/criticality/images/.
// Sizes are for a 2160 px tall reference screen; the Plymouth script
// scales them down to the real display once at load time.
Window {
    id: win
    width: 1200; height: 1200
    visible: true
    color: "transparent"

    readonly property string outDir:
        decodeURIComponent(Qt.resolvedUrl("../theme/criticality/images/").toString().replace(/^file:\/\//, ""))

    // Optional filter: qml Render.qml -- core   (renders only jobs whose name starts with "core")
    readonly property string only: {
        var a = Qt.application.arguments, i = a.indexOf("--");
        return (i >= 0 && i + 1 < a.length) ? a[i + 1] : "";
    }

    FontLoader { source: "fonts/JetBrainsMono-Medium.ttf" }
    FontLoader { source: "fonts/JetBrainsMono-MediumItalic.ttf" }
    FontLoader { source: "fonts/JetBrainsMono-Bold.ttf" }
    FontLoader { source: "fonts/JetBrainsMono-ExtraBold.ttf" }

    function digitJobs(prefix, color, glow) {
        var out = [], chars = ["0","1","2","3","4","5","6","7","8","9","."];
        for (var i = 0; i < chars.length; i++)
            out.push({ scene: "Digit", name: prefix + (i < 10 ? i : "dot"),
                       props: { ch: chars[i], color: color, glow: glow } });
        return out;
    }

    function buildJobs() {
        var P = { red: "#ff474c", teal: "#4fd8c4", amber: "#ffb547", bright: "#f9f9f7",
                  sub: "#8b949e", dim: "#484f58" };
        var j = [
            { scene: "Core", name: "core-", frames: 40 },
            { scene: "Glow", name: "glow-teal", props: { color: P.teal } },
            { scene: "Glow", name: "glow-red",  props: { color: P.red } },
            { scene: "RingOuter",  name: "ring-outer" },
            { scene: "RingHazard", name: "ring-hazard" },
            { scene: "Label", name: "status-startup",  props: { text: "REACTOR STARTUP  ·  APPROACH TO CRITICAL", color: P.sub } },
            { scene: "Label", name: "status-critical", props: { text: "CRITICAL  ·  SELF-SUSTAINING CHAIN REACTION", color: P.teal, glow: 1 } },
            { scene: "Label", name: "status-scram",    props: { text: "SCRAM  ·  ALL CONTROL RODS INSERTED", color: P.red, glow: 1 } },
            { scene: "Label", name: "status-restart",  props: { text: "SCRAM  ·  REACTOR TRIP  ·  RESTART QUEUED", color: P.red, glow: 1 } },
            { scene: "Label", name: "status-update",   props: { text: "MAINTENANCE OUTAGE  ·  APPLYING UPDATES", color: P.amber, glow: 0.6 } },
            { scene: "Label", name: "status-auth",     props: { text: "CONTAINMENT SEALED  ·  AUTHORIZATION REQUIRED", color: P.amber, glow: 0.8 } },
            { scene: "Label", name: "hud-left",  props: { text: "UNIT 01 // PRIMARY LOOP A", color: P.dim, px: 20, spacing: 6, w: 600, h: 40, align: "left" } },
            { scene: "Label", name: "hud-right", props: { text: "PLYMOUTH // SCRIPT MODULE", color: P.dim, px: 20, spacing: 6, w: 600, h: 40, align: "right" } },
            { scene: "Keff",    name: "keff" },
            { scene: "Segment", name: "seg-off" },
            { scene: "Segment", name: "seg-red",   props: { fill: P.red,   lit: true } },
            { scene: "Segment", name: "seg-teal",  props: { fill: P.teal,  lit: true } },
            { scene: "Segment", name: "seg-amber", props: { fill: P.amber, lit: true } },
            { scene: "Field",   name: "field" },
            { scene: "Bullet",  name: "bullet" },
            { scene: "Corner",  name: "corner" },
            { scene: "Trefoil", name: "trefoil-amber", props: { color: P.amber } },
            { scene: "Trefoil", name: "trefoil-red",   props: { color: P.red } }
        ];
        j = j.concat(digitJobs("digit-n-", P.bright, 0),
                     digitJobs("digit-c-", P.teal, 1),
                     digitJobs("digit-r-", P.red, 1));
        if (only !== "")
            j = j.filter(function (x) { return x.name.indexOf(only) === 0; });
        return j;
    }

    property var jobs: []
    property int jobIndex: 0
    property int frame: 0

    Item { id: holder }   // scenes are parented here; never shown on screen

    property var scene: null

    function pad2(n) { return n < 10 ? "0" + n : "" + n; }

    function startJob() {
        if (jobIndex >= jobs.length) {
            console.log("render: done,", jobs.length, "jobs ->", outDir);
            Qt.quit();
            return;
        }
        var job = jobs[jobIndex];
        var comp = Qt.createComponent("scenes/" + job.scene + ".qml");
        if (comp.status !== Component.Ready) {
            console.error("render:", job.scene, comp.errorString());
            Qt.exit(1);
            return;
        }
        if (scene) scene.destroy();
        scene = comp.createObject(holder, job.props || {});
        scene.painted.connect(onPainted);
        frame = 0;
        paintFrame();
    }

    function paintFrame() {
        var job = jobs[jobIndex];
        var n = job.frames || 1;
        if (scene.t !== undefined) scene.t = frame / n;
        scene.requestPaint();
    }

    function onPainted() {
        // let the scene graph pick up the new canvas texture, then grab it
        grabTimer.restart();
    }

    Timer {
        id: grabTimer
        interval: 16
        onTriggered: {
            var job = jobs[jobIndex];
            var n = job.frames || 1;
            var file = outDir + job.name + (n > 1 ? pad2(frame) : "") + ".png";
            scene.grabToImage(function (res) {
                if (!res.saveToFile(file)) {
                    console.error("render: could not write", file);
                    Qt.exit(1);
                    return;
                }
                frame++;
                if (frame < n) {
                    paintFrame();
                } else {
                    console.log("render:", job.name + (n > 1 ? "[" + n + " frames]" : ""));
                    jobIndex++;
                    Qt.callLater(startJob);
                }
            });
        }
    }

    Component.onCompleted: {
        jobs = buildJobs();
        Qt.callLater(startJob);
    }
}
