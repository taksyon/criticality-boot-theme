// criticality-boot/sddm/criticality/components/RodPassword.qml
import QtQuick
import "../Pal.js" as P

// Passkey field from the Plymouth prompt: every character loads one fuel rod.
Item {
    id: field
    property real u: 1
    property alias text: input.text
    property bool fault: false
    property bool disabled: false
    property bool live: true            // on screen: the slot blinks
    readonly property int maxRods: 22
    signal accepted()

    function clear() { input.text = ""; }
    function focusInput() { input.forceActiveFocus(); }
    function shake() { shakeAnim.restart(); }

    height: 76 * u

    Item {
        id: body
        width: parent.width; height: parent.height

        Rectangle {
            anchors.fill: parent
            color: "#050505"
            border.color: field.fault ? P.red : (input.activeFocus ? P.surface2 : P.surface1)
            border.width: Math.max(1, 2 * field.u)
        }
        Rectangle {
            width: 6 * field.u; height: parent.height
            color: field.fault ? P.red : P.amber
        }
        Text {
            id: lbl
            x: 28 * field.u
            anchors.verticalCenter: parent.verticalCenter
            text: "PASSKEY"
            color: P.overlay0
            font { family: "Hack"; pixelSize: 14 * field.u; letterSpacing: 4 * field.u }
        }
        Rectangle {
            id: sep
            x: 142 * field.u; width: Math.max(1, 2 * field.u); height: parent.height * 0.6
            anchors.verticalCenter: parent.verticalCenter
            color: P.surface2
        }

        // rods
        Row {
            id: rods
            x: sep.x + 22 * field.u
            anchors.verticalCenter: parent.verticalCenter
            spacing: -4 * field.u
            // A rod per slot, made once: each shows while there's a
            // character for it. (A model of the length itself rebuilt every
            // rod on each key, and they all faded in again: a flicker.)
            Repeater {
                model: field.maxRods
                Image {
                    id: rod
                    readonly property bool loaded: index < input.text.length
                    source: Qt.resolvedUrl("../assets/bullet.png")
                    width: 21 * field.u; height: 35 * field.u
                    smooth: true; mipmap: true
                    // out of the row while empty, so the open slot follows
                    visible: loaded
                    // only the newest rod drops in
                    onLoadedChanged: if (loaded) dropIn.restart()
                    NumberAnimation { id: dropIn; target: rod; property: "opacity"; from: 0; to: 1; duration: 140 }
                }
            }
            // blinking empty slot where the next rod goes
            Rectangle {
                visible: input.activeFocus && input.text.length < field.maxRods && !field.disabled
                width: 8 * field.u; height: 22 * field.u
                anchors.verticalCenter: parent.verticalCenter
                color: "transparent"
                border.color: P.amber; border.width: Math.max(1, field.u)
                // a plain on/off blink: a fade would redraw the screen every frame
                property bool blinkOn: true
                opacity: blinkOn ? 1 : 0.15
                Timer {
                    interval: 530; repeat: true
                    running: field.live && parent.visible
                    onTriggered: parent.blinkOn = !parent.blinkOn
                }
            }
        }
        Text {
            anchors { right: parent.right; rightMargin: 18 * field.u; verticalCenter: parent.verticalCenter }
            visible: input.text.length > field.maxRods
            text: "+" + (input.text.length - field.maxRods)
            color: P.amber
            font { family: "Hack"; pixelSize: 14 * field.u; weight: Font.Bold }
        }
        Text {
            x: rods.x + 18 * field.u
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text.length === 0
            text: field.fault ? "PASSKEY REJECTED" : "LOAD PASSKEY"
            color: field.fault ? P.red : P.surface2
            font { family: "Hack"; pixelSize: 14 * field.u; letterSpacing: 4 * field.u }
        }

        TextInput {
            id: input
            anchors.fill: parent
            echoMode: TextInput.Password
            color: "transparent"
            selectionColor: "transparent"
            selectedTextColor: "transparent"
            cursorDelegate: Item {}
            passwordCharacter: " "
            readOnly: field.disabled
            focus: true
            onAccepted: field.accepted()
        }
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: body; property: "x"; to: -14 * field.u; duration: 50 }
        NumberAnimation { target: body; property: "x"; to: 12 * field.u; duration: 60 }
        NumberAnimation { target: body; property: "x"; to: -8 * field.u; duration: 60 }
        NumberAnimation { target: body; property: "x"; to: 5 * field.u; duration: 60 }
        NumberAnimation { target: body; property: "x"; to: 0; duration: 60 }
    }
}
