// criticality-boot/sddm/criticality/components/KeyboardState.qml
import QtQuick
import Criticality.Input

// Keyboard state SDDM only reports under X11: Caps/Num Lock (from the
// keyboard LEDs) and the layout (from systemd-localed, where SDDM's KWin
// gets its keymap). Needs the optional Criticality.Input module
// (sddm/input). Main.qml loads this file through a Loader, so without the
// module the import fails here alone and the lamps fall back to SDDM.
Item {
    readonly property bool locksKnown: keys.available
    readonly property bool capsLock: keys.capsLock
    readonly property bool numLock: keys.numLock
    readonly property bool layoutKnown: xkb.available
    readonly property string layout: xkb.available ? xkb.layouts[0] : ""

    LockKeys { id: keys; objectName: "lockKeys" }
    XkbLayout { id: xkb }
}
