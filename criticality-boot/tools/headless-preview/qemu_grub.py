# criticality-boot/tools/headless-preview/qemu_grub.py
# Boot an ISO in QEMU+OVMF headless, send keys, take screendumps.
#   python3 qemu_grub.py ISO OUTDIR W H "wait=20;shot=a;key=down;wait=1;shot=b"
import os, socket, subprocess, sys, time, shutil
from PIL import Image

iso, out, W, H = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
actions = sys.argv[5] if len(sys.argv) > 5 else "wait=30;shot=a"
os.makedirs(out, exist_ok=True)
mon = f"{out}/mon.sock"
if os.path.exists(mon): os.remove(mon)
shutil.copy("/usr/share/OVMF/OVMF_VARS_4M.fd", f"{out}/vars.fd")
q = subprocess.Popen([
    "qemu-system-x86_64", "-machine", "q35", "-m", "512", "-display", "none",
    "-drive", "if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd",
    "-drive", f"if=pflash,format=raw,file={out}/vars.fd",
    "-cdrom", iso, "-vga", "none",
    "-device", f"VGA,xres={W},yres={H},edid=on,vgamem_mb=64",
    "-monitor", f"unix:{mon},server,nowait"],
    stdout=open(f"{out}/qemu.log", "w"), stderr=subprocess.STDOUT)
for _ in range(50):
    if os.path.exists(mon): break
    time.sleep(0.1)
s = socket.socket(socket.AF_UNIX); s.connect(mon); time.sleep(0.3); s.recv(65536)
def cmd(c):
    s.send(c.encode() + b"\n"); time.sleep(0.3)
    try:
        s.settimeout(0.5); s.recv(65536)
    except Exception: pass
for step in actions.split(";"):
    if not step: continue
    k, _, a = step.partition("=")
    if k == "wait": time.sleep(float(a))
    elif k == "key": cmd("sendkey " + a)
    elif k == "shot":
        p = f"{out}/{a}.ppm"; cmd("screendump " + p); time.sleep(1.5)
        Image.open(p).save(f"{out}/{a}.png"); os.remove(p)
        print("shot", a, Image.open(f"{out}/{a}.png").size)
cmd("quit"); q.wait(timeout=10)
