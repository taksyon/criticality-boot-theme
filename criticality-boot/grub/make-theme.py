#!/usr/bin/env python3
"""Assemble the Criticality GRUB theme for one screen resolution.

    python3 grub/make-theme.py 2880x1800 [OUTDIR]

Uses the background rendered by qml/Render.qml (grub/backgrounds/WxH.png),
the pixmaps in grub/pixmaps/, and builds PF2 fonts from qml/fonts with
grub-mkfont. Layout numbers come from the same formulas as
theme/criticality/criticality.script, so the GRUB menu sits on the exact
screen Plymouth takes over.
"""
import os, shutil, struct, subprocess, sys, zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

res = sys.argv[1] if len(sys.argv) > 1 else "2880x1800"
W, H = (int(v) for v in res.split("x"))
out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, "themes", "criticality-" + res)

bg = os.path.join(HERE, "backgrounds", res + ".png")
if not os.path.exists(bg):
    sys.exit(f"no background for {res}: add it to grubResolutions in qml/Render.qml and run ./render.sh")

# ---- same geometry as criticality.script
S = max(0.3, min(min(H / 1800, W / 1500), 1))
CX, CY = W / 2, H * 0.42
px = lambda v: int(round(v * S))
BAR_W = 42 * S * 24 - 8 * S
BAR_L, BAR_R = CX - BAR_W / 2, CX + BAR_W / 2
BAR_Y = CY + px(514)
M = px(60)

# ---- fonts: grub-mkfont names them "<family> <style> <size>"; JetBrains Mono
# Medium reports its style as Regular, so they load as "Criticality Regular N"
# and "Criticality Bold N".
sizes = {"item": px(30), "count": px(32), "term": px(26)}
fonts = [("Medium", sizes["item"]), ("Bold", sizes["item"]), ("Bold", sizes["count"]), ("Medium", sizes["term"])]

shutil.rmtree(out, ignore_errors=True)
os.makedirs(out)
for weight, size in dict.fromkeys(fonts):
    subprocess.run(["grub-mkfont", "-s", str(size), "-n", "Criticality",
                    "-o", os.path.join(out, f"criticality-{weight.lower()}-{size}.pf2"),
                    os.path.join(ROOT, "qml", "fonts", f"JetBrainsMono-{weight}.ttf")],
                   check=True, stderr=subprocess.DEVNULL)

shutil.copy(bg, os.path.join(out, "background.png"))
for f in sorted(os.listdir(os.path.join(HERE, "pixmaps"))):
    if f.startswith("select_"):
        shutil.copy(os.path.join(HERE, "pixmaps", f), out)

# ---- fuse pixmaps. GRUB never draws a progress bar shorter than 28 px, so
# the bar keeps a 28 px box and these 1-px-wide pixmaps paint only a thin
# line along its top; the rest is transparent.
def png(path, rows):
    """rows: list of (r, g, b, a) for a 1-pixel-wide, len(rows)-tall image"""
    raw = b"".join(b"\x00" + bytes(px) for px in rows)
    chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 1, len(rows), 8, 6, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))

FUSE_BOX = 28
line = max(2, px(3))
clear = (0, 0, 0, 0)
png(os.path.join(out, "fuse_track_c.png"), [(0x14, 0x14, 0x14, 255)] * line + [clear] * (FUSE_BOX - line))
png(os.path.join(out, "fuse_burn_c.png"),
    [(0xff, 0xb5, 0x47, 255)] * line + [(0xff, 0xb5, 0x47, 70)] + [clear] * (FUSE_BOX - line - 1))

# ---- menu box: between the status line and the hint line
item_h, item_gap = px(58), px(10)
menu_t = int(CY + px(578) + px(48))
menu_b = int(H - M - px(56))
menu_w = px(1400)
menu_l = int(CX - menu_w / 2)

count_h = px(44)
theme = f"""# Criticality — GRUB theme, generated for {W}x{H} by grub/make-theme.py
# The background is the Plymouth screen with the reactor cold: same core,
# readout and rod track at the same pixels. Plymouth lights it up in place.

title-text: ""
desktop-image: "background.png"
desktop-image-scale-method: "stretch"
desktop-color: "#000000"

terminal-font: "Criticality Regular {sizes['term']}"
# The console (c, e, and what GRUB prints while it loads the kernel) spans
# the whole screen with no box, over the same background: set it as GRUB's
# background_image too (NixOS: boot.loader.grub.splashImage), and booting an
# entry just drops the menu instead of flashing up an empty black box. GRUB
# draws that image from the console's top-left, so it must start at 0,0.
terminal-left: "0"
terminal-top: "0"
terminal-width: "100%"
terminal-height: "100%"
terminal-border: "0"

# boot entries — under the status line, where Plymouth's password prompt goes
+ boot_menu {{
    left = {menu_l}
    top = {menu_t}
    width = {menu_w}
    height = {menu_b - menu_t}
    item_font = "Criticality Regular {sizes['item']}"
    selected_item_font = "Criticality Bold {sizes['item']}"
    item_color = "#8b949e"
    selected_item_color = "#f9f9f7"
    item_height = {item_h}
    item_spacing = {item_gap}
    item_padding = {px(28)}
    icon_width = 0
    icon_height = 0
    item_icon_space = 0
    selected_item_pixmap_style = "select_*.png"
    scrollbar = false
}}

# T-minus countdown, just right of the rod track
+ label {{
    id = "__timeout__"
    text = "T-%d"
    left = {int(BAR_R + px(26))}
    top = {int(BAR_Y - count_h / 2)}
    width = {px(160)}
    height = {count_h}
    font = "Criticality Bold {sizes['count']}"
    color = "#ffb547"
    align = "left"
}}

# amber fuse burning down beneath the track
+ progress_bar {{
    id = "__timeout__"
    left = {int(BAR_L)}
    top = {int(BAR_Y + px(14))}
    width = {int(BAR_W)}
    height = {FUSE_BOX}
    bar_style = "fuse_track_*.png"
    highlight_style = "fuse_burn_*.png"
    text = ""
}}
"""
open(os.path.join(out, "theme.txt"), "w").write(theme)
print(f"wrote {out}  (S={S:.3f})")
