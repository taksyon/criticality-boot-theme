// criticality-boot/sddm/criticality/components/SwipeInput.qml
import QtQuick
import Criticality.Input

// Three-finger touchpad swipes, from the optional Criticality.Input
// module (sddm/input). Main.qml loads this file through a Loader, so
// without the module the import fails here alone and the theme carries on
// without swipes.
TouchpadSwipe {
    fingers: 3
}
