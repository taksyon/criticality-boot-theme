{ lib, stdenvNoCC, resolution ? "2880x1800" }:

# The GRUB half of Criticality: the Plymouth screen with the reactor cold.
# Pre-built for 2880x1800, 2560x1600, 1920x1200 and 1920x1080 (grub/themes/). For another
# size, add it to grubResolutions in qml/Render.qml, run ./render.sh, commit.
stdenvNoCC.mkDerivation {
  pname = "grub-theme-criticality";
  version = "0.1.0";

  src = ./themes + "/criticality-${resolution}";

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    cp -r . $out
    runHook postInstall
  '';

  meta = {
    description = "GRUB theme that leads into the Criticality Plymouth splash (${resolution})";
    platforms = lib.platforms.linux;
  };
}
