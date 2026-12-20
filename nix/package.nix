# nix/package.nix
# Written as it would sit in nixpkgs (pkgs/by-name/cr/criticality-boot-theme/
# package.nix): it builds the tagged release from GitHub. nix/local.nix
# builds this checkout with it instead (the flake, and anyone importing the
# repo directly).
#
# One package, an output per stage of the boot:
#   .plymouth  share/plymouth/themes/criticality  boot.plymouth.themePackages
#   .grub      the GRUB theme itself              boot.loader.grub.theme
#   .sddm      share/sddm/themes/criticality, and the Criticality.Input QML
#              module it uses: environment.systemPackages and
#              services.displayManager.sddm.extraPackages
#   .out       the README and licences
# The Plymouth theme is an output of its own because it goes into the initrd:
# only that output's files go there, not the greeter's Qt plugin.
{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  qt6,
  formats,
  hack-font,
  # the GRUB theme is drawn for one screen size: 2880x1800, 2560x1600,
  # 1920x1200 or 1920x1080 (grub/themes in the repo)
  grubResolution ? "2880x1800",
  # theme.conf keys for the SDDM theme, e.g. { primaryOutput = "DP-3"; },
  # written to theme.conf.user, which SDDM reads over theme.conf
  sddmThemeConfig ? { },
}:

let
  grubResolutions = [
    "2880x1800"
    "2560x1600"
    "1920x1200"
    "1920x1080"
  ];
in
assert lib.assertOneOf "grubResolution" grubResolution grubResolutions;
stdenv.mkDerivation (finalAttrs: {
  pname = "criticality-boot-theme";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "taksyon";
    repo = "criticality-boot-theme";
    tag = "v${finalAttrs.version}";
    # filled in once the tag exists: build it, and take the hash from the
    # mismatch error
    hash = lib.fakeHash;
  };

  outputs = [
    "out"
    "plymouth"
    "grub"
    "sddm"
  ];

  # the CMake project is only the greeter's QML module
  cmakeDir = "../criticality-boot/sddm/input";
  cmakeFlags = [
    (lib.cmakeFeature "QML_INSTALL_DIR" "${placeholder "sddm"}/${qt6.qtbase.qtQmlPrefix}")
  ];

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
  ];
  # a QML module for the greeter, not an application
  dontWrapQtApps = true;

  postInstall = ''
    cd ../criticality-boot

    # Plymouth: pre-rendered frames and the script that plays them
    mkdir -p $plymouth/share/plymouth/themes
    cp -r theme/criticality $plymouth/share/plymouth/themes/
    substituteInPlace $plymouth/share/plymouth/themes/criticality/criticality.plymouth \
      --replace-fail /usr/share/plymouth "$plymouth/share/plymouth"

    # GRUB: the theme for one resolution, theme.txt at the top
    cp -r grub/themes/criticality-${grubResolution} $grub

    # SDDM: the theme, with Hack from nixpkgs in place of the repo's copy
    theme=$sddm/share/sddm/themes/criticality
    mkdir -p $theme
    cp -r sddm/criticality/. $theme/
    for f in $theme/assets/fonts/Hack-*.ttf; do
      ln -sf ${hack-font}/share/fonts/truetype/$(basename $f) $f
    done
  ''
  + lib.optionalString (sddmThemeConfig != { }) ''
    cp ${(formats.ini { }).generate "theme.conf.user" { General = sddmThemeConfig; }} \
      $theme/theme.conf.user
  ''
  + ''
    mkdir -p $out/share/doc/criticality-boot-theme
    cp README.md ../LICENSE $out/share/doc/criticality-boot-theme/
  '';

  passthru = { inherit grubResolutions; };

  meta = {
    description = "Reactor-startup boot theme for GRUB, Plymouth and SDDM";
    longDescription = ''
      A cold reactor in GRUB, its startup in Plymouth, and the control room
      in SDDM, one continuous sequence. The SDDM theme is Qt 6: use it with
      kdePackages.sddm.
    '';
    homepage = "https://github.com/taksyon/criticality-boot-theme";
    changelog = "https://github.com/taksyon/criticality-boot-theme/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      # the theme
      mit
      # the Hack font the SDDM theme and the renderer bundle (the package
      # links nixpkgs' copy instead)
      bitstreamVera
    ];
    # yours, once you're in maintainers/maintainer-list.nix
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
