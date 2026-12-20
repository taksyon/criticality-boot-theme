# nix/local.nix
# package.nix, built from this checkout instead of the GitHub release:
#   pkgs.callPackage ./nix/local.nix { }
# Takes package.nix's arguments too (grubResolution, sddmThemeConfig).
{
  callPackage,
  lib,
  ...
}@args:

let
  extra = removeAttrs args [
    "callPackage"
    "lib"
  ];
in
(callPackage ./package.nix extra).overrideAttrs {
  src = lib.fileset.toSource {
    root = ./..;
    # the build needs only these (not docs/ or tools/)
    fileset = lib.fileset.unions [
      ../LICENSE
      ../criticality-boot/README.md
      ../criticality-boot/theme
      ../criticality-boot/grub/themes
      ../criticality-boot/sddm
    ];
  };
}
