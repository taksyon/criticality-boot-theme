{
  lib,
  stdenv,
  cmake,
  qt6,
}:

# Criticality.Gestures: the QML module behind the SDDM theme's three-finger
# swipe. Add it to services.displayManager.sddm.extraPackages; without it the
# theme works the same, minus the swipe.
stdenv.mkDerivation {
  pname = "criticality-sddm-gestures";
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
    description = "Touchpad swipe gestures for the Criticality SDDM theme";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
