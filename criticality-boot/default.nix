{ lib, stdenvNoCC }:

# Installs the pre-rendered theme. Re-run ./render.sh after editing the QML.
stdenvNoCC.mkDerivation {
  pname = "plymouth-criticality";
  version = "0.1.0";

  src = ./theme;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/plymouth/themes
    cp -r criticality $out/share/plymouth/themes/
    substituteInPlace $out/share/plymouth/themes/criticality/criticality.plymouth \
      --replace-fail /usr/share/plymouth "$out/share/plymouth"
    runHook postInstall
  '';

  meta = {
    description = "Cyber-industrial reactor-startup Plymouth theme (QML-rendered frames + script module)";
    platforms = lib.platforms.linux;
  };
}
