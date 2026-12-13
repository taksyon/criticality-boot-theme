{
  lib,
  stdenv,
  cmake,
  qt6,
}:

# Criticality.Input: the QML module behind the SDDM theme's three-finger
# swipe, and its Caps/Num Lock and keyboard layout lamps under Wayland. Add
# it to services.displayManager.sddm.extraPackages; without it the theme works
# the same, minus the swipe, and those lamps follow SDDM (X11 only).
stdenv.mkDerivation {
  pname = "criticality-sddm-input";
  version = "1.0.0";

  src = ./.;

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
  ];
  dontWrapQtApps = true;

  cmakeFlags = [ "-DQML_INSTALL_DIR=${qt6.qtbase.qtQmlPrefix}" ];

  meta = {
    description = "Touchpad swipes and keyboard state for the Criticality SDDM theme";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
