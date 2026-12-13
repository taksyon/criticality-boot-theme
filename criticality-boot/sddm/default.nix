{ lib, stdenvNoCC }:

# The SDDM half of Criticality: the reactor control room. Qt 6 theme
# (metadata QtVersion=6), so use the Qt 6 greeter (pkgs.kdePackages.sddm).
stdenvNoCC.mkDerivation {
  pname = "sddm-theme-criticality";
  version = "0.1.0";

  src = ./criticality;

  dontBuild = true;
  dontWrapQtApps = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/sddm/themes/criticality
    cp -r . $out/share/sddm/themes/criticality/
    runHook postInstall
  '';

  meta = {
    description = "Reactor control-room SDDM theme that follows the Criticality Plymouth splash";
    platforms = lib.platforms.linux;
  };
}
