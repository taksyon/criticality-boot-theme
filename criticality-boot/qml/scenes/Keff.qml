// criticality-boot/qml/scenes/Keff.qml
import QtQuick
import "../Pal.js" as P

// "k_eff" — the effective neutron multiplication factor
Canvas {
    width: 160; height: 72
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        ctx.fillStyle = P.subtext0;
        ctx.textAlign = "left";
        ctx.font = "italic 500 46px 'Hack'";
        ctx.fillText("k", 6, 50);
        ctx.font = "24px 'Hack'";
        ctx.fillText("eff", 38, 62);
    }
}
