<!-- criticality-boot/README.md -->
# Criticality — GRUB + Plymouth + SDDM themes

A cyber-industrial boot sequence in the Criticality palette. GRUB shows the
reactor cold, with a T-minus countdown. Plymouth then brings the same core up
to criticality while you boot, puts it into SCRAM when you shut down, and
seals containment when it needs your LUKS passphrase. SDDM opens on the
control room with the plant at power, waiting for an operator to take the shift.

![handoff](https://raw.githubusercontent.com/taksyon/criticality-boot-theme/main/criticality-boot/docs/handoff.png)

![modes](https://raw.githubusercontent.com/taksyon/criticality-boot-theme/main/criticality-boot/docs/modes.png)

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
| `boot` | k_eff climbs 0.880 → 1.000 in about 1.5 s (sooner when boot progress is ahead; the climb pauses at a password prompt). Status changes to *CRITICAL · SELF-SUSTAINING CHAIN REACTION*, and boot progress withdraws the remaining rods |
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

## SDDM: the control room

`sddm/criticality/` is a Qt 6 SDDM theme. SDDM runs QML itself, so here the
board is live: the same 40 core frames play, the rings turn and every widget
can be used.

It is built to sit idle cheaply. Nothing animates freely: what moves steps
on a clock (12.5 Hz on the console, the core's own frame rate; 10 Hz on the
plant overview, `plantRefreshHz` in theme.conf), so an idle screen redraws
at that rate rather than the display's. The core's 40 frames are loaded
once and stay on the GPU; dials and charts are painted once and only their
needles and traces change; glows are one blur pass per digit or none. The
board on a screen you've swiped away from stops altogether.

![sddm](https://raw.githubusercontent.com/taksyon/criticality-boot-theme/main/criticality-boot/docs/sddm.png)

`docs/sddm-preview.mp4` walks through a session: a failed login, ACK, the
guard, the session knob, lamp test and a successful login.

| Panel | Widget | What it does |
|---|---|---|
| Core monitor | live core, k_eff **1.000** | continues from Plymouth's final frame |
| | 3 arc gauges, flux chart recorder | simulated plant instrumentation (thermal power, outlet temp, pressure, neutron flux) |
| Operator console | 7-segment shift clock | 24 h by default (`clock24=false` in theme.conf for AM/PM) |
| | operator badge | hex avatar from your face icon (or an initial); ▲▼ or PgUp/PgDn switch users |
| | passkey field | each character loads a fuel rod, as in the Plymouth prompt; shakes and shows *PASSKEY REJECTED* on failure |
| | rotary selector | session ("reactor mode"); click or scroll the knob, click a name, or press F10 |
| | ENGAGE | logs in; hazard stripes slide across it while authenticating |
| Annunciator | 12 lamps wired to real state | Caps Lock, Num Lock, keyboard layout, passkey loading, auth in progress, **AUTH FAULT** and **SCRAM ARMED** (these two flash until acknowledged: click the lamp or press ACK), no-password user, operator on shift |
| | LAMP TEST | hold it to light every lamp, as on a real panel |
| Plant power | **SCRAM** under a flip-up guard | shutdown: lift the guard, then press. The guard drops back after 6 s; Esc closes it |
| | hold-to-confirm buttons | restart, suspend ("hot standby"), hibernate ("cold standby"), hybrid sleep, each shown only if SDDM says it's available |

The top bar shows your hostname; the bottom bar has key hints, a plant log
marquee and a keyboard-layout switch (shown with more than one layout).
The board is designed at 1920×1200 and scales with the screen (×1.5 on the
Yoga).

### More than one screen: the aux board

The operator console goes on one screen; every other screen gets the
**turbine hall aux board**, which takes no input. It refreshes like a plant
computer's display: each scan (counted in the header, 10 a second by
default) steps the flow, pumps, rotor and lamps, and it holds still in
between. The rate only changes how smooth it looks, not how fast things go:

| Panel | What it shows |
|---|---|
| Plant overview | the live core in its vessel, pressuriser, steam generator and coolant pump; main steam through the HP and LP turbines, the condenser, feedwater and cooling tower; generator, transformer and the line out to the grid. Coolant, steam and power flow through the pipes, with live readouts |
| Rod position | block columns, one block per 12 steps: shutdown banks parked out; control bank D stepping as rod control trims power |
| Generator | synchroscope locked at twelve o'clock, 7-segment MWe and grid frequency |
| Sequence of events | timestamped boot sequence (GRUB, Plymouth, SDDM), plant chatter, and login attempts as they happen, over a blinking prompt |

The bottom bar points to the console's screen and pages through the plant
status, two items every 4 s.

Which screen gets the console: SDDM marks one screen primary, and that's
Qt's first screen, not necessarily the one in front of you. Set
`primaryOutput` (e.g. `DP-3`, as your compositor names outputs) in
theme.conf to choose it; on NixOS,
`criticality-boot.sddm.settings.primaryOutput = "DP-3";` (or the package's
`sddmThemeConfig` argument) writes it to `theme.conf.user`. The console's screen also takes keyboard
focus, so you can type the passkey straight away.

### Touchpad: swipe to the plant overview

On the console's screen, a **three-finger swipe left** slides the board over
to the plant overview, and a **swipe right** slides back. The board follows
your fingers and settles on whichever way you swiped. Typing still goes to
the passkey field while the overview is showing, and Esc slides back too.

QML has no handler for touchpad swipes, so this needs a small C++ QML module,
`Criticality.Input` (`sddm/input/`). Without it the theme works the
same, minus the swipe (and its hint in the bottom bar).

The same module lights the **CAPS LOCK**, **NUM LOCK** and **KBD LAYOUT**
lamps under Wayland. SDDM's keyboard model only tracks those under X11 (its
Wayland backend is a stub), so the module reads the lock keys from the
keyboard LEDs the compositor drives (`/sys/class/leds/*::capslock` and
`*::numlock`), and the layout from systemd-localed (`org.freedesktop.locale1`),
where SDDM's KWin (`--locale1`) gets its keymap. Without it, or with no
keyboard LEDs, the lamps follow SDDM. It works with SDDM's
KWin compositor, which runs without global shortcuts and so passes
three-finger swipes on to the greeter. On NixOS the package's `sddm` output
carries it, and the module adds it to `services.displayManager.sddm.extraPackages`.

Elsewhere, build it against the Qt 6 that runs `sddm-greeter-qt6` and install
it into a QML import path the greeter sees:
`cmake -B build sddm/input -DQML_INSTALL_DIR=/usr/lib/qt6/qml && cmake --build build && sudo cmake --install build`.

## Install on NixOS

The repo is a flake with a NixOS module:

```nix
# flake.nix
inputs.criticality-boot.url = "github:taksyon/criticality-boot-theme";

# in your nixosSystem's modules
criticality-boot.nixosModules.default
{
  criticality-boot.enable = true;           # GRUB, Plymouth and SDDM
  criticality-boot.grub.resolution = "2880x1800";   # or 2560x1600, 1920x1200, 1920x1080
  # criticality-boot.sddm.settings.primaryOutput = "DP-3";
  # criticality-boot.grub.enable = false;   # any stage can be left out
}
```

The module sets the themes: `boot.plymouth` (on, with the theme and a Hack
font for the LUKS prompt), `boot.loader.grub.theme`, and SDDM's theme, its
Qt 6 greeter and the input module. It doesn't turn GRUB or SDDM on, or quiet
the boot. Without flakes, `pkgs.callPackage ./nix/local.nix { }` builds the
package from a checkout: one package with an output per stage, `.plymouth`
(for `boot.plymouth.themePackages`), `.grub` (`boot.loader.grub.theme`;
`.override { grubResolution = "1920x1080"; }`) and `.sddm` (both
`environment.systemPackages` and `services.displayManager.sddm.extraPackages`).

A splash wants a quiet boot, and GRUB its video mode, which are yours to set:

```nix
{ config, ... }:
{
  # quiet boot so the splash isn't drawn over by kernel text
  boot.initrd.systemd.enable = true;   # graphical LUKS prompt in initrd
  boot.initrd.verbose = false;
  boot.consoleLogLevel = 3;
  boot.kernelParams = [ "quiet" "splash" "rd.udev.log_level=3" "udev.log_priority=3"
    # Draw on the framebuffer GRUB left behind (simpledrm) right away. Plymouth
    # otherwise ignores simpledrm until its DeviceTimeout (8 s) and waits for the
    # real GPU driver, which on a fast boot (Lunar Lake's xe loads after the
    # initrd) arrives after boot has finished: no splash at all, just black.
    "plymouth.use-simpledrm"
  ];

  # Or load the GPU driver in the initrd instead (a mode switch after GRUB,
  # then the splash on the real driver; skip plymouth.use-simpledrm then):
  # boot.initrd.kernelModules = [ "xe" ];

  # GRUB (if you're on systemd-boot today, turn that off first)
  boot.loader.systemd-boot.enable = false;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    gfxmodeEfi = "2880x1800,auto";   # the theme's resolution
    gfxpayloadEfi = "keep";          # keep the mode into the kernel: no flash before Plymouth
    # the console's background too, so booting an entry shows the cold screen
    # rather than an empty black box
    splashImage = "${config.boot.loader.grub.theme}/background.png";
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 5;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
}
```

To try the SDDM theme without logging out:
`sddm-greeter-qt6 --test-mode --theme ./sddm/criticality` (from `kdePackages.sddm`).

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
- `tools/sddm-preview/preview.py` loads the SDDM theme with mock `sddm`,
  `userModel`, `sessionModel` and `keyboard` objects (the same context
  `sddm-greeter` provides) and scripts typing, clicks and screenshots. The
  passkey `reactor` logs in; anything else fails. `PREVIEW_PRIMARY=0`
  renders the aux board; see the script's docstring for named screens.

## Layout

```
qml/Render.qml          offscreen render driver (job list lives here)
qml/scenes/*.qml        one Canvas per asset
qml/fonts/              Hack (MIT + Bitstream Vera licence), loaded with FontLoader
theme/criticality/      the installable Plymouth theme
grub/make-theme.py      writes theme.txt + PF2 fonts for one resolution
grub/themes/            ready-made GRUB themes (2880x1800, 2560x1600, 1920x1200, 1920x1080)
sddm/criticality/       the SDDM theme (Main.qml + components/ + assets/)
sddm/input/             Criticality.Input: touchpad swipes, lock-key LEDs
../nix/package.nix      the package (as for nixpkgs: the GitHub release)
../nix/local.nix        the same, built from this checkout
../nix/module.nix       the NixOS module (criticality-boot.*)
../flake.nix            packages.default, overlays.default, nixosModules.default
render.sh               re-render the PNGs and rebuild the GRUB themes
```
