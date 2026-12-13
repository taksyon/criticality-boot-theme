{
  lib,
  stdenvNoCC,
  formats,
  # theme.conf keys to override, e.g. { primaryOutput = "DP-3"; }; written
  # to theme.conf.user, which SDDM reads over theme.conf
  themeConfig ? { },
}:

# The SDDM half of Criticality: the reactor control room. Qt 6 theme
# (metadata QtVersion=6), so use the Qt 6 greeter (pkgs.kdePackages.sddm).
stdenvNoCC.mkDerivation {
  pname = "sddm-theme-criticality";
  version = "0.2.0";

  src = ./criticality;

  dontBuild = true;
  dontWrapQtApps = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/sddm/themes/criticality
    cp -r . $out/share/sddm/themes/criticality/
  ''
  + lib.optionalString (themeConfig != { }) ''
    cp ${(formats.ini { }).generate "theme.conf.user" { General = themeConfig; }} \
      $out/share/sddm/themes/criticality/theme.conf.user
  ''
  + ''
    runHook postInstall
  '';

  meta = {
    description = "Reactor control-room SDDM theme that follows the Criticality Plymouth splash";
    platforms = lib.platforms.linux;
  };
}
