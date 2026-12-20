// criticality-boot/qml/scenes/GrubBackground.qml
import QtQuick

// GRUB background: the Plymouth screen with the reactor powered down.
// Built from the same PNGs the Plymouth script uses, placed with the same
// formulas (S, CX, CY and the offsets in criticality.script), so at the
// GRUB → Plymouth handoff the core and readout don't move a pixel.
Item {
    id: root
    property int w: 2880
    property int h: 1800
    width: w; height: h

    // the renderer waits for `painted` before grabbing
    signal painted()
    function requestPaint() { settle.restart(); }
    Timer { id: settle; interval: 400; onTriggered: root.painted() }

    readonly property real s: Math.max(0.3, Math.min(Math.min(h / 1800, w / 1500), 1))
    readonly property real cx: w / 2
    readonly property real cy: h * 0.42
    readonly property string img: "../../theme/criticality/images/"
    readonly property string pix: "../../grub/pixmaps/"

    // Plymouth's background is a vertical gradient: top #000000 → bottom #070707
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#000000" }
            GradientStop { position: 1; color: "#070707" }
        }
    }

    // place an image (natural size × s) centred on (x, y)
    component Pic: Image {
        property real px: 0
        property real py: 0
        property real rot: 0
        asynchronous: false
        cache: false
        smooth: true
        mipmap: true
        width: Math.round(sourceSize.width * root.s)
        height: Math.round(sourceSize.height * root.s)
        x: Math.floor(px - width / 2)
        y: Math.floor(py - height / 2)
        rotation: rot
    }

    // ---- cold core: no glow, rings dimmed, fuel barely lit
    Pic { source: img + "ring-outer.png";  px: cx; py: cy; opacity: 0.55 }
    Pic { source: img + "ring-hazard.png"; px: cx; py: cy; opacity: 0.45 }
    Pic { source: img + "core-00.png";     px: cx; py: cy; opacity: 0.22 }

    // ---- k_eff 0.880 and the empty rod-withdrawal track (Plymouth's first frame)
    readonly property real barW: 42 * s * 24 - 8 * s
    readonly property real barL: cx - barW / 2
    readonly property real barR: cx + barW / 2
    readonly property real keffY: cy + Math.round(450 * s)
    readonly property real barY: cy + Math.round(514 * s)

    Pic { id: keff; source: img + "keff.png"; px: root.barL + width / 2 - Math.round(6 * root.s); py: root.keffY }
    Repeater {
        model: ["0", "dot", "8", "8", "0"]
        Pic {
            source: root.img + "digit-n-" + modelData + ".png"
            px: root.barR - (4.5 - index) * 34 * root.s
            py: root.keffY
        }
    }
    Repeater {
        model: 24
        Pic { source: root.img + "seg-off.png"; px: root.barL + 17 * root.s + index * 42 * root.s; py: root.barY }
    }

    // ---- status line where Plymouth's "REACTOR STARTUP" will appear
    Pic { source: pix + "status-cold.png"; px: cx; py: cy + Math.round(578 * s) }

    // ---- HUD frame (identical to Plymouth's, different right-hand tag)
    readonly property real m: Math.round(60 * s)
    Pic { source: img + "corner.png"; px: root.m;            py: root.m }
    Pic { source: img + "corner.png"; px: root.w - root.m;   py: root.m;            rot: 90 }
    Pic { source: img + "corner.png"; px: root.w - root.m;   py: root.h - root.m;   rot: 180 }
    Pic { source: img + "corner.png"; px: root.m;            py: root.h - root.m;   rot: 270 }
    Pic { source: img + "hud-left.png";  px: root.m + Math.round(40 * root.s) + width / 2;          py: root.h - root.m }
    Pic { source: pix + "hud-right-grub.png"; px: root.w - root.m - Math.round(40 * root.s) - width / 2; py: root.h - root.m }
    Pic { source: pix + "hint.png"; px: cx; py: root.h - root.m }
}
