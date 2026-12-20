// criticality-boot/qml/Draw.js
.pragma library
// Small drawing helpers shared by the scenes.

var TAU = Math.PI * 2;

function rgb(hex) {
    return [parseInt(hex.substr(1, 2), 16),
            parseInt(hex.substr(3, 2), 16),
            parseInt(hex.substr(5, 2), 16)];
}

function rgba(hex, a) {
    var c = rgb(hex);
    return "rgba(" + c[0] + "," + c[1] + "," + c[2] + "," + Math.max(0, Math.min(1, a)) + ")";
}

// Blend two hex colours, k in [0, 1]
function mix(h1, h2, k, a) {
    var c1 = rgb(h1), c2 = rgb(h2);
    var r = Math.round(c1[0] + (c2[0] - c1[0]) * k);
    var g = Math.round(c1[1] + (c2[1] - c1[1]) * k);
    var b = Math.round(c1[2] + (c2[2] - c1[2]) * k);
    return "rgba(" + r + "," + g + "," + b + "," + (a === undefined ? 1 : a) + ")";
}

// Deterministic pseudo-random in [0, 1) — frames must be reproducible
function hash(n) {
    var x = Math.sin(n * 127.1 + 311.7) * 43758.5453;
    return x - Math.floor(x);
}

// Pointy-top hexagon path
function hexPath(ctx, x, y, r) {
    ctx.beginPath();
    for (var i = 0; i < 6; i++) {
        var a = Math.PI / 180 * (60 * i - 30);
        var px = x + r * Math.cos(a), py = y + r * Math.sin(a);
        if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
    }
    ctx.closePath();
}

// Letter-spaced text (Canvas has no letterSpacing of its own)
function spacedWidth(ctx, s, spacing) {
    var w = 0;
    for (var i = 0; i < s.length; i++)
        w += ctx.measureText(s[i]).width + (i < s.length - 1 ? spacing : 0);
    return w;
}

function spacedText(ctx, s, x, y, spacing, align) {
    ctx.textAlign = "left";
    var w = spacedWidth(ctx, s, spacing);
    var cx = align === "center" ? x - w / 2 : (align === "right" ? x - w : x);
    for (var i = 0; i < s.length; i++) {
        ctx.fillText(s[i], cx, y);
        cx += ctx.measureText(s[i]).width + spacing;
    }
    return w;
}

// Fill the current path twice: once with a glow, once crisp on top
function glowFill(ctx, color, glowColor, blur) {
    ctx.save();
    ctx.shadowColor = glowColor;
    ctx.shadowBlur = blur;
    ctx.fillStyle = color;
    ctx.fill();
    ctx.restore();
    ctx.fillStyle = color;
    ctx.fill();
}
