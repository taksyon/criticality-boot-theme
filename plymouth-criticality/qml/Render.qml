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

    readonly property string root:
        decodeURIComponent(Qt.resolvedUrl("../").toString().replace(/^file:\/\//, ""))
    readonly property string outDir: root + "theme/criticality/images/"   // default for Plymouth jobs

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
        j = j.concat(grubJobs(P));
        if (only !== "")
            j = j.filter(function (x) { return x.name.indexOf(only) === 0; });
        return j;
    }

    // ---- GRUB theme: pixmaps, then backgrounds composed from the Plymouth PNGs
    // (must come after the Plymouth jobs so those images exist)
    readonly property var grubResolutions: ["2880x1800", "2560x1600", "1920x1200", "1920x1080"]

    function grubJobs(P) {
        var px = "grub/pixmaps/", RED = "rgba(255,71,76,", BOX = "rgba(7,7,7,0.94)", EDGE = "#30363d";
        var j = [
            { dir: px, scene: "Label", name: "status-cold", props: { text: "COLD SHUTDOWN  ·  SELECT CORE CONFIGURATION", color: P.sub } },
            { dir: px, scene: "Label", name: "hud-right-grub", props: { text: "GRUB // BOOTLOADER", color: P.dim, px: 20, spacing: 6, w: 600, h: 40, align: "right" } },
            { dir: px, scene: "Label", name: "hint", props: { text: "↑↓ SELECT   ·   ENTER START   ·   E EDIT   ·   C CONSOLE", color: P.dim, px: 20, spacing: 6, w: 1200, h: 40 } },
            // selected menu item: faint red wash, hairlines, solid red marker on the left
            { dir: px, scene: "Slice", name: "select_c",  props: { w: 4, h: 4, fill: RED + "0.10)" } },
            { dir: px, scene: "Slice", name: "select_n",  props: { w: 4, h: 2, fill: RED + "0.45)" } },
            { dir: px, scene: "Slice", name: "select_s",  props: { w: 4, h: 2, fill: RED + "0.45)" } },
            { dir: px, scene: "Slice", name: "select_e",  props: { w: 2, h: 4, fill: RED + "0.45)" } },
            { dir: px, scene: "Slice", name: "select_ne", props: { w: 2, h: 2, fill: RED + "0.45)" } },
            { dir: px, scene: "Slice", name: "select_se", props: { w: 2, h: 2, fill: RED + "0.45)" } },
            { dir: px, scene: "Slice", name: "select_w",  props: { w: 10, h: 4, fill: RED + "0.10)", bar: 6, barColor: P.red } },
            { dir: px, scene: "Slice", name: "select_nw", props: { w: 10, h: 2, fill: RED + "0.45)", bar: 6, barColor: P.red } },
            { dir: px, scene: "Slice", name: "select_sw", props: { w: 10, h: 2, fill: RED + "0.45)", bar: 6, barColor: P.red } }
        ];
        // console / editor box (press E or C)
        var parts = { c: [4, 4, BOX], n: [4, 2, EDGE], s: [4, 2, EDGE], e: [2, 4, EDGE], w: [2, 4, EDGE],
                      ne: [2, 2, EDGE], nw: [2, 2, EDGE], se: [2, 2, EDGE], sw: [2, 2, EDGE] };
        for (var k in parts)
            j.push({ dir: px, scene: "Slice", name: "terminal_box_" + k,
                     props: { w: parts[k][0], h: parts[k][1], fill: parts[k][2] } });
        for (var i = 0; i < grubResolutions.length; i++) {
            var r = grubResolutions[i].split("x");
            j.push({ dir: "grub/backgrounds/", scene: "GrubBackground", name: grubResolutions[i],
                     props: { w: parseInt(r[0]), h: parseInt(r[1]) } });
        }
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
            var file = (job.dir ? root + job.dir : outDir) + job.name + (n > 1 ? pad2(frame) : "") + ".png";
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
