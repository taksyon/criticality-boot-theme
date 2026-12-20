# criticality-boot/tools/headless-preview/run.py
# Headless preview: runs the REAL plymouthd (frame-buffer renderer) against a fake
# framebuffer file via fbshim.so, then grabs frames. Needs root, strace, plymouth.
#   gcc -shared -fPIC -O2 -o fbshim.so fbshim.c -ldl
#   sudo python3 run.py 2880 1800 boot out "sleep=3;grab=a;pw=Passphrase:;type=abc;sleep=1;grab=b"
# Modes: boot shutdown reboot updates.  Actions: sleep grab seq pw q type msg upd
# Note: creates /dev/dri/card0 as a plain file, so only use it in a container/VM.
import os, pty, subprocess, sys, time, select, numpy as np
from PIL import Image
W, H = int(sys.argv[1]), int(sys.argv[2])
mode, out = sys.argv[3], sys.argv[4]
actions = sys.argv[5] if len(sys.argv) > 5 else ""
os.makedirs(out, exist_ok=True)
fb = "/dev/dri/card0"
with open(fb, "wb") as f: f.truncate(W * H * 4)
master, slave = pty.openpty()
tty = os.ttyname(slave)
env = dict(os.environ, FAKEFB=fb, FAKEFB_W=str(W), FAKEFB_H=str(H), FAKETTY=tty,
           LD_PRELOAD=os.path.join(os.path.dirname(os.path.abspath(__file__)), "fbshim.so"))
subprocess.run(["pkill", "-9", "-x", "plymouthd"]); time.sleep(0.3)
log = open(out + "/plymouthd.log", "w")
d = subprocess.Popen(["strace", "-f", "-s", "300", "-e", "trace=write", "-o", out + "/trace.log",
                      "plymouthd", "--no-daemon", "--debug", "--mode=" + mode, "--tty=" + tty,
                      "--graphical-boot", "--no-boot-log",
                      "--kernel-command-line=splash plymouth.ignore-udev plymouth.ignore-serial-consoles"],
                     env=env, stdout=log, stderr=log)
time.sleep(1.5)
P = lambda *a: subprocess.run(["plymouth", *a], capture_output=True, text=True)
P("show-splash")
def grab(name):
    a = np.fromfile(fb, dtype=np.uint8).reshape(H, W, 4)
    im = Image.fromarray(a[:, :, [2, 1, 0]]); (im.resize((W // 2, H // 2), Image.BILINEAR).save(f"{out}/{name}.jpg", quality=92) if name.startswith("f") else im.save(f"{out}/{name}.png"))
def drain():
    while select.select([master], [], [], 0)[0]: os.read(master, 65536)
for step in actions.split(";"):
    drain()
    if not step: continue
    kind, _, arg = step.partition("=")
    if kind == "sleep": time.sleep(float(arg))
    elif kind == "grab": grab(arg)
    elif kind == "seq":                      # seq=name,count,interval
        n, c, iv = arg.split(","); 
        for i in range(int(c)): grab(f"{n}{i:03d}"); time.sleep(float(iv)); drain()
    elif kind == "pw": subprocess.Popen(["plymouth", "ask-for-password", "--prompt=" + arg], stdout=subprocess.DEVNULL)
    elif kind == "q": subprocess.Popen(["plymouth", "ask-question", "--prompt=" + arg], stdout=subprocess.DEVNULL)
    elif kind == "type": os.write(master, arg.encode())
    elif kind == "msg": P("display-message", "--text=" + arg)
    elif kind == "upd": P("system-update", "--progress=" + arg)
P("quit"); time.sleep(0.5)
subprocess.run(["pkill", "-9", "-x", "plymouthd"]); d.kill()
# script errors show up in the debug trace
errs = [l for l in open(out + "/trace.log", errors="replace") if "script" in l.lower() and ("error" in l.lower() or "parse" in l.lower() or "unknown" in l.lower())]
print("ok", out, "| script-related errors:", len(errs)); print("".join(errs[:10]))
