import QtQuick
import Criticality.Gestures

// Three-finger touchpad swipes, from the optional Criticality.Gestures
// module (sddm/gestures). Main.qml loads this file through a Loader, so
// without the module the import fails here alone and the theme carries on
// without swipes.
TouchpadSwipe {
    fingers: 3
}
