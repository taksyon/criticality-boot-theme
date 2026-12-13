# Criticality — GRUB + Plymouth themes

A cyber-industrial boot sequence in the Criticality palette. GRUB shows the
reactor cold, with a T-minus countdown. Plymouth then brings the same core up
to criticality while you boot, puts it into SCRAM when you shut down, and
seals containment when it needs your LUKS passphrase.

![handoff](docs/handoff.png)

![modes](docs/modes.png)

`docs/criticality-boot-preview.mp4` is a capture of the real `plymouthd`
running the theme.

## How it's built: two stages

Plymouth can't run QML at boot (no Qt in the initramfs), so the work is split.

| Stage | Tool | Job |
|---|---|---|
| **Author** | QML (`qml/`) | Draws everything offline into PNGs: 40 seamless core frames, rings, glow, status lines, digit glyphs, bar cells, password field, trefoils, HUD brackets |
| **Perform** | Plymouth script (`theme/criticality/criticality.script`) | Scales the PNGs once, then animates and composes them at 50 Hz |

What the script does with the pictures:

- **Core**: flips the 40-frame QML loop (12.5 fps).
- **Rings**: `Image.Rotate` turns the dial and hazard band in opposite
  directions every other tick. They speed up at criticality and spin down
  during SCRAM.
- **Glow**: breathes with `Math.Sin` and flashes when k_eff reaches 1.000.
- **k_eff readout**: put together from digit glyph images (no font needed at
  boot). It turns teal when critical and red during SCRAM.
- **Rod-withdrawal bar**: 24 cells driven by boot progress.
- **Corners**: one bracket image, rotated into all four screen corners.
- **Password prompt**: the core dims, the trefoil pulses, and every typed
  character lights one fuel rod.

| Mode | What you see |
|---|---|
| `boot` | k_eff climbs 0.880 → 1.000. Status changes to *CRITICAL · SELF-SUSTAINING CHAIN REACTION* |
| `shutdown` / `reboot` | SCRAM: rods drop, core fades, red trefoil appears |
| `updates` | Amber bar follows the system-update percentage |

Layout scale is `min(height/1800, width/1500)`, capped at 1. On 1800p
(Yoga 9) it renders at 1:1. Portrait (tablet mode) fits by width.

## GRUB: the cold reactor

`grub/` holds the bootloader half. Its background is the Plymouth screen with
the power off: a dim core, static rings, k_eff 0.880 and the empty 24-cell rod
track. It's assembled in QML (`GrubBackground.qml`) from **the same PNGs and
the same placement formulas** as the Plymouth script, so at the handoff
nothing moves. Plymouth lights the core up in place, and the status line
changes from *COLD SHUTDOWN* to *REACTOR STARTUP*. On a 2880×1800 screen the
static parts match Plymouth's first frame pixel for pixel.

- Boot entries sit under the status line, in the space Plymouth later uses for
  the password prompt. The selected entry gets a red marker and a faint red wash.
- `T-%d` counts down beside the rod track, and an amber fuse burns along under
  it. When it's full, Plymouth's rod bar starts filling on the same row.
- The console and editor (C / E) open in a dark panel over the scene.

Pre-built for **2880×1800** (Yoga 9), 2560×1600, 1920×1200 and 1920×1080. GRUB uses
absolute pixel positions, so pick the one that matches your GRUB video mode.

## Install on NixOS

```nix
# e.g. hosts/yoga9intel/plymouth.nix, with this repo at ./plymouth-criticality
{ pkgs, ... }:
{
  boot.plymouth = {
    enable = true;
    theme = "criticality";
    themePackages = [ (pkgs.callPackage ./plymouth-criticality { }) ];
    # optional: font for the LUKS prompt / messages (the rest is baked into PNGs)
    font = "${pkgs.jetbrains-mono}/share/fonts/truetype/JetBrainsMono-Regular.ttf";
  };

  # quiet boot so the splash isn't drawn over by kernel text
  boot.initrd.systemd.enable = true;   # graphical LUKS prompt in initrd
  boot.initrd.verbose = false;
  boot.consoleLogLevel = 3;
  boot.kernelParams = [ "quiet" "splash" "rd.udev.log_level=3" "udev.log_priority=3" ];

  # if the splash appears late on Lunar Lake, load the GPU driver early:
  # boot.initrd.kernelModules = [ "xe" ];

  # GRUB half (if you're on systemd-boot today, turn that off first)
  boot.loader.systemd-boot.enable = false;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    theme = pkgs.callPackage ./plymouth-criticality/grub { };   # resolution ? "2880x1800"
    gfxmodeEfi = "2880x1800,auto";
    gfxpayloadEfi = "keep";        # keep the mode into the kernel: no flash before Plymouth
    splashImage = null;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 5;
}
```

NixOS's GRUB installer adds a `loadfont` for every `.pf2` in the theme folder
(the theme refers to them as `Criticality Regular/Bold <size>`). Leave
`boot.loader.grub.font` at its default: the installer only applies
`gfxmodeEfi`/`gfxpayloadEfi` while that font is set.
Switching bootloaders rewrites your EFI boot entries. Keep a NixOS USB stick
nearby the first time, in case the firmware needs a nudge.

The theme adds about 12 MB of PNGs to the initramfs.

To test without rebooting, switch to a TTY (not inside Hyprland) and run:

```sh
sudo plymouthd --debug && sudo plymouth show-splash && sleep 8 && sudo plymouth quit
```

## Editing the visuals

1. Change a scene in `qml/scenes/` (palette in `qml/Pal.js`).
2. Re-render:
   ```sh
   nix shell nixpkgs#qt6.qtdeclarative -c ./render.sh        # all assets
   nix shell nixpkgs#qt6.qtdeclarative -c ./render.sh core   # only core-*.png
   ```
   This runs headless (`offscreen` platform, `software` backend).
   Every scene is a `Canvas` with a `t` property that the renderer steps from
   0 → 1, so output is deterministic and loops are seamless.
3. Rebuild NixOS.

If the `qml` binary complains about a missing `offscreen` platform plugin,
add `nixpkgs#qt6.qtbase` to the shell.

For GRUB, `./render.sh` also runs `grub/make-theme.py` for each background,
which needs `python3` and `grub-mkfont`:
`nix shell nixpkgs#qt6.qtdeclarative nixpkgs#grub2 nixpkgs#python3 -c ./render.sh`.
To add a resolution, add it to `grubResolutions` in `qml/Render.qml`.

## Headless preview (optional)

`tools/headless-preview/` holds the two harnesses used to produce `docs/`:

- `run.py` + `fbshim.c` run the **real** `plymouthd` frame-buffer renderer
  against a fake framebuffer file, using an `LD_PRELOAD` shim. It needs root
  and creates `/dev/dri/card0`, so run it only in a container or VM.
- `qemu_grub.py` boots a GRUB ISO (`grub-mkrescue`) in QEMU + OVMF at any
  resolution, sends keys and takes screendumps.

## Layout

```
qml/Render.qml          offscreen render driver (job list lives here)
qml/scenes/*.qml        one Canvas per asset
qml/fonts/              JetBrains Mono (OFL), loaded with FontLoader
theme/criticality/      the installable Plymouth theme
default.nix             package for boot.plymouth.themePackages
grub/make-theme.py      writes theme.txt + PF2 fonts for one resolution
grub/themes/            ready-made GRUB themes (2880x1800, 2560x1600, 1920x1200, 1920x1080)
grub/default.nix        package for boot.loader.grub.theme
render.sh               re-render the PNGs and rebuild the GRUB themes
```
