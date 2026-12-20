// criticality-boot/sddm/criticality/components/OperatorBadge.qml
import QtQuick
import "../Pal.js" as P

// Operator ID badge: hexagonal avatar (falls back to an initial), name,
// login name, and arrows to step through users.
Item {
    id: badge
    property real u: 1
    property string name: ""
    property string realName: ""
    property string icon: ""
    property int index: 0
    property int count: 1
    signal prev()
    signal next()

    height: 136 * u

    Item {
        id: av
        width: 132 * badge.u; height: width
        Rectangle { anchors.fill: parent; color: P.mantle }
        Text {
            anchors.centerIn: parent
            visible: img.status !== Image.Ready
            text: (badge.realName || badge.name || "?").charAt(0).toUpperCase()
            color: P.red
            font { family: "Hack"; pixelSize: 60 * badge.u; weight: Font.ExtraBold }
        }
        Image {
            id: img
            anchors.fill: parent
            source: badge.icon
            fillMode: Image.PreserveAspectCrop
            smooth: true; mipmap: true; asynchronous: true
            sourceSize.width: width * 2
        }
        // mask everything outside the hexagon with the panel colour, then frame it
        Canvas {
            anchors.fill: parent
            onWidthChanged: requestPaint()
            function hex(ctx, cx, cy, r) {
                for (var i = 0; i < 6; i++) {
                    var a = Math.PI / 180 * (60 * i - 30);
                    var x = cx + r * Math.cos(a), y = cy + r * Math.sin(a);
                    if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
                }
                ctx.closePath();
            }
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                var cx = width / 2, cy = height / 2, r = width / 2 - 3 * badge.u;
                ctx.fillRule = Qt.OddEvenFill;
                ctx.fillStyle = P.base;
                ctx.beginPath();
                ctx.rect(0, 0, width, height);
                hex(ctx, cx, cy, r);
                ctx.fill();
                ctx.save();
                ctx.shadowColor = P.red; ctx.shadowBlur = 10 * badge.u;
                ctx.strokeStyle = P.red; ctx.lineWidth = 2.5 * badge.u;
                ctx.beginPath(); hex(ctx, cx, cy, r); ctx.stroke();
                ctx.restore();
            }
        }
    }

    Column {
        anchors { left: av.right; leftMargin: 26 * badge.u; verticalCenter: av.verticalCenter; right: arrows.left; rightMargin: 12 * badge.u }
        spacing: 6 * badge.u
        Text {
            text: "OPERATOR  " + (badge.index + 1) + " / " + badge.count
            color: P.overlay0
            font { family: "Hack"; pixelSize: 12 * badge.u; letterSpacing: 3 * badge.u }
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: (badge.realName || badge.name).toUpperCase()
            color: P.bright
            font { family: "Hack"; pixelSize: 28 * badge.u; weight: Font.Bold; letterSpacing: 2 * badge.u }
        }
        Text {
            text: "ID  " + badge.name
            color: P.teal
            font { family: "Hack"; pixelSize: 15 * badge.u; letterSpacing: 2 * badge.u }
        }
    }

    Column {
        id: arrows
        anchors { right: parent.right; verticalCenter: av.verticalCenter }
        spacing: 8 * badge.u
        visible: badge.count > 1
        Repeater {
            model: [-1, 1]
            Rectangle {
                width: 44 * badge.u; height: 44 * badge.u
                color: ma.pressed ? Qt.rgba(1, 0.28, 0.3, 0.25) : (ma.containsMouse ? P.mantle : "transparent")
                border.color: ma.containsMouse ? P.red : P.surface2
                border.width: Math.max(1, badge.u)
                Canvas {
                    anchors.fill: parent
                    onWidthChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d"); ctx.reset();
                        var s = width * 0.18, cx = width / 2, cy = height / 2, up = modelData < 0;
                        ctx.fillStyle = P.text;
                        ctx.beginPath();
                        ctx.moveTo(cx - s, up ? cy + s / 2 : cy - s / 2);
                        ctx.lineTo(cx + s, up ? cy + s / 2 : cy - s / 2);
                        ctx.lineTo(cx, up ? cy - s / 2 : cy + s / 2);
                        ctx.closePath(); ctx.fill();
                    }
                }
                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: modelData < 0 ? badge.prev() : badge.next()
                }
            }
        }
    }
}
