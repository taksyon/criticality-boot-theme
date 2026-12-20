// criticality-boot/qml/scenes/Slice.qml
import QtQuick

// One piece of a GRUB 9-slice pixmap: a flat fill, optionally with a solid
// bar down the left `bar` pixels (used for the red selection marker).
Canvas {
    property int w: 4
    property int h: 4
    property string fill: "rgba(0,0,0,0)"
    property int bar: 0
    property string barColor: "#ff474c"
    width: w; height: h
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        ctx.fillStyle = fill;
        ctx.fillRect(bar, 0, w - bar, h);
        if (bar > 0) {
            ctx.fillStyle = barColor;
            ctx.fillRect(0, 0, bar, h);
        }
    }
}
