// criticality-boot/sddm/criticality/components/Panel.qml
import QtQuick
import "../Pal.js" as P

// Control-board panel: dark plate, header strip with a coloured tab,
// engraved corner ticks. Children go into the body below the header.
Item {
    id: panel
    property real u: 1
    property string title: ""
    property string tag: ""
    property color accent: P.red
    default property alias content: body.data
    readonly property real headerH: 44 * u

    Rectangle {
        anchors.fill: parent
        color: P.plate
        border.color: P.surface1
        border.width: Math.max(1, u)
    }

    Item {
        id: header
        width: parent.width
        height: panel.headerH
        Rectangle { width: 4 * u; height: parent.height; color: panel.accent }
        Text {
            x: 20 * u
            anchors.verticalCenter: parent.verticalCenter
            text: panel.title
            color: P.text
            font { family: "Hack"; pixelSize: 15 * u; weight: Font.Medium; letterSpacing: 4 * u }
        }
        Text {
            anchors { right: parent.right; rightMargin: 18 * u; verticalCenter: parent.verticalCenter }
            text: panel.tag
            color: P.overlay0
            font { family: "Hack"; pixelSize: 12 * u; letterSpacing: 3 * u }
        }
        Rectangle { y: parent.height - height; width: parent.width; height: Math.max(1, u); color: P.surface1 }
    }

    // engraved ticks in the bottom corners
    Rectangle { x: 10 * u; y: parent.height - 12 * u; width: 14 * u; height: 2 * u; color: P.surface2 }
    Rectangle { x: 10 * u; y: parent.height - 24 * u; width: 2 * u; height: 14 * u; color: P.surface2 }
    Rectangle { x: parent.width - 24 * u; y: parent.height - 12 * u; width: 14 * u; height: 2 * u; color: P.surface2 }
    Rectangle { x: parent.width - 12 * u; y: parent.height - 24 * u; width: 2 * u; height: 14 * u; color: P.surface2 }

    Item {
        id: body
        anchors { fill: parent; topMargin: panel.headerH }
    }
}
