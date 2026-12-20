# flake.nix
{
  description = "Criticality: a reactor-startup boot theme for GRUB, Plymouth and SDDM";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # outputs .plymouth, .grub, .sddm (see nix/package.nix)
      packages = forAll (pkgs: {
        default = pkgs.callPackage ./nix/local.nix { };
      });

      overlays.default = final: _: {
        criticality-boot-theme = final.callPackage ./nix/local.nix { };
      };

      # criticality-boot.enable = true;
      nixosModules.default = import ./nix/module.nix self;

      formatter = forAll (pkgs: pkgs.nixfmt);
    };
}
