import QtQuick
import Criticality.Input

// Caps Lock and Num Lock from the keyboard LEDs, via the optional
// Criticality.Input module (sddm/input): SDDM only reports them under X11.
// Main.qml loads this file through a Loader, so without the module the
// import fails here alone and the lamps fall back to SDDM's values.
Item {
    readonly property bool available: keys.available
    readonly property bool capsLock: keys.capsLock
    readonly property bool numLock: keys.numLock
    LockKeys { id: keys; objectName: "lockKeys" }
}
