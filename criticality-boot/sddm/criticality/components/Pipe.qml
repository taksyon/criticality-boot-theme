import QtQuick
import QtQuick.Shapes
import "../Pal.js" as P

// A mimic-diagram pipe: dark casing, a dim bore in the line's colour and
// dashes that flow from the first point to the last. Points are in design
// units ([[x, y], ...]) and scaled by `u`; the Shape fills its parent.
Shape {
    id: pipe
    property real u: 1
    property var points: []
    property color color: P.teal
    property real bore: 8
    property bool flowing: true
    property real speed: 1          // pattern lengths per second
    property real flow: 0

    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    readonly property var pts: points.map(function (p) { return Qt.point(p[0] * u, p[1] * u); })

    ShapePath {
        strokeColor: P.surface1
        strokeWidth: (pipe.bore + 5) * pipe.u
        fillColor: "transparent"
        capStyle: ShapePath.FlatCap
        joinStyle: ShapePath.MiterJoin
        PathPolyline { path: pipe.pts }
    }
    ShapePath {
        strokeColor: Qt.rgba(pipe.color.r, pipe.color.g, pipe.color.b, 0.18)
        strokeWidth: pipe.bore * pipe.u
        fillColor: "transparent"
        capStyle: ShapePath.FlatCap
        joinStyle: ShapePath.MiterJoin
        PathPolyline { path: pipe.pts }
    }
    ShapePath {
        strokeColor: pipe.color
        strokeWidth: pipe.bore * 0.45 * pipe.u
        fillColor: "transparent"
        capStyle: ShapePath.FlatCap
        joinStyle: ShapePath.MiterJoin
        strokeStyle: ShapePath.DashLine
        dashPattern: [2.5, 3.5]
        dashOffset: pipe.flow
        PathPolyline { path: pipe.pts }
    }

    // dashOffset counts in stroke widths; one pattern is 6 of them
    NumberAnimation on flow {
        from: 0; to: 6
        duration: 1000 / pipe.speed
        loops: Animation.Infinite
        running: pipe.flowing
    }
}
