# nix/module.nix
# NixOS module: criticality-boot.enable = true; puts the theme on GRUB,
# Plymouth and SDDM, each of which can be left out. The quiet-boot settings
# a splash wants (kernel parameters, initrd) are left to you: see the README.
self:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.criticality-boot;
  inherit (lib) mkOption types;
  pkg = cfg.package.override {
    grubResolution = cfg.grub.resolution;
    sddmThemeConfig = cfg.sddm.settings;
  };
  stage =
    name:
    mkOption {
      type = types.bool;
      default = cfg.enable;
      defaultText = lib.literalExpression "config.criticality-boot.enable";
      description = "Whether to put the theme on ${name}.";
    };
in
{
  options.criticality-boot = {
    enable = lib.mkEnableOption "the Criticality boot theme on GRUB, Plymouth and SDDM";

    package = mkOption {
      type = types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "criticality-boot-theme.packages.\${system}.default";
      description = "The criticality-boot-theme package.";
    };

    plymouth.enable = stage "Plymouth";

    grub = {
      enable = stage "GRUB";
      resolution = mkOption {
        type = types.enum cfg.package.passthru.grubResolutions;
        default = "2880x1800";
        description = "The screen size the GRUB theme is drawn for; pick your screen's, or the nearest.";
      };
    };

    sddm = {
      enable = stage "SDDM";
      settings = mkOption {
        type = types.attrsOf (
          types.oneOf [
            types.str
            types.int
            types.bool
          ]
        );
        default = { };
        example = {
          primaryOutput = "DP-3";
        };
        description = "theme.conf keys to override (written to theme.conf.user).";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.plymouth.enable {
      boot.plymouth = {
        enable = true;
        theme = "criticality";
        themePackages = [ pkg.plymouth ];
        # for the LUKS prompt and boot messages; the theme's own text is
        # drawn into its frames
        font = lib.mkDefault "${pkgs.hack-font}/share/fonts/truetype/Hack-Regular.ttf";
      };
    })
    (lib.mkIf cfg.grub.enable {
      boot.loader.grub.theme = pkg.grub;
    })
    (lib.mkIf cfg.sddm.enable {
      services.displayManager.sddm = {
        theme = "criticality";
        # a Qt 6 theme
        package = lib.mkDefault pkgs.kdePackages.sddm;
        # Criticality.Input: touchpad swipes, lock-key lamps
        extraPackages = [ pkg.sddm ];
      };
      environment.systemPackages = [ pkg.sddm ];
    })
  ];
}
