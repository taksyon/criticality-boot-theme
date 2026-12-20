#!/usr/bin/env python3
# criticality-boot/tools/sddm-preview/preview.py
"""Mock SDDM greeter: loads an SDDM theme's Main.qml with the same context
objects sddm-greeter provides (sddm, userModel, sessionModel, keyboard,
config, primaryScreen), then runs a scripted sequence of key presses,
clicks and screenshots.

    QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
      python3 preview.py THEME_DIR OUT_DIR WxH "wait=2;shot=idle;type=hunter2;key=Return;wait=1.5;shot=fail"

Actions: wait=SECONDS  shot=NAME  type=TEXT  key=QtKeyName  click=X,Y
         press=X,Y  release=X,Y  caps=1|0  frames=NAME,COUNT,INTERVAL
         swipe=DX[,FINGERS[,STEPS]]  (touchpad swipe; DX < 0 is leftwards.
         led=capslock|numlock,0|1  (fake keyboard LED for the lock lamps)
         Both need the Criticality.Input module on QML_IMPORT_PATH.)
Coordinates are in the 1920x1200 design space and get scaled like the theme.
The passkey "reactor" logs in; anything else fails.

PREVIEW_WAYLAND=1 makes the keyboard mock act like SDDM under Wayland (no
layouts, lock keys never change), as the real greeter does there.
PREVIEW_PRIMARY=0 renders a screen that isn't SDDM's primary (the aux
board); PREVIEW_CONFIG="key=value,..." adds theme.conf keys;
PREVIEW_SCREEN=NAME puts the window on that screen (define named screens
with QT_QPA_PLATFORM="offscreen:configfile=screens.json").
"""
import os, sys
from PySide6.QtCore import (QAbstractListModel, QByteArray, QModelIndex, QObject, QPoint, QPointF,
                            Property, Qt, QTimer, QUrl, Signal, Slot)
from PySide6.QtCore import QEvent
from PySide6.QtGui import QGuiApplication, QKeyEvent, QNativeGestureEvent, QPointingDevice
from PySide6.QtQuick import QQuickView
from PySide6.QtTest import QTest

theme, out, res = sys.argv[1], sys.argv[2], sys.argv[3]
script = sys.argv[4] if len(sys.argv) > 4 else "wait=2;shot=idle"
W, H = (int(v) for v in res.split("x"))
os.makedirs(out, exist_ok=True)
log = []


class Sddm(QObject):
    loginFailed = Signal()
    loginSucceeded = Signal()
    informationMessage = Signal(str)

    def _t(self): return True
    hostName = Property(str, lambda s: "yoga9intel", constant=True)
    canPowerOff = Property(bool, _t, constant=True)
    canReboot = Property(bool, _t, constant=True)
    canSuspend = Property(bool, _t, constant=True)
    canHibernate = Property(bool, _t, constant=True)
    canHybridSleep = Property(bool, lambda s: False, constant=True)

    @Slot(str, str, int)
    def login(self, user, password, session):
        log.append(f"login({user!r}, {'*' * len(password)}, session={session})")
        QTimer.singleShot(1200, (lambda: self.loginSucceeded.emit()) if password == "reactor"
                          else (lambda: self.loginFailed.emit()))

    @Slot()
    def powerOff(self): log.append("powerOff()")
    @Slot()
    def reboot(self): log.append("reboot()")
    @Slot()
    def suspend(self): log.append("suspend()")
    @Slot()
    def hibernate(self): log.append("hibernate()")
    @Slot()
    def hybridSleep(self): log.append("hybridSleep()")


class ListModel(QAbstractListModel):
    def __init__(self, roles, rows, last=0):
        super().__init__()
        self._roles = {Qt.UserRole + 1 + i: r for i, r in enumerate(roles)}
        self._rows = rows
        self._last = last

    def rowCount(self, parent=QModelIndex()): return len(self._rows)
    def roleNames(self): return {k: QByteArray(v.encode()) for k, v in self._roles.items()}
    def data(self, index, role):
        name = self._roles.get(role)
        return self._rows[index.row()].get(name) if name else None

    lastIndex = Property(int, lambda s: s._last, constant=True)
    count = Property(int, lambda s: len(s._rows), constant=True)
    lastUser = Property(str, lambda s: s._rows[s._last].get("name", ""), constant=True)


WAYLAND = os.environ.get("PREVIEW_WAYLAND") == "1"


class Keyboard(QObject):
    changed = Signal()
    def __init__(self):
        super().__init__()
        self._caps, self._num, self._cur = False, not WAYLAND, 0
    def _setcaps(self, v):
        if not WAYLAND: self._caps = v; self.changed.emit()
    def _setcur(self, v): self._cur = v; self.changed.emit()
    capsLock = Property(bool, lambda s: s._caps, _setcaps, notify=changed)
    numLock = Property(bool, lambda s: s._num, notify=changed)
    layouts = Property("QVariantList", lambda s: [] if WAYLAND else
                       [{"shortName": "us", "longName": "English (US)"},
                        {"shortName": "es", "longName": "Spanish"}], constant=True)
    currentLayout = Property(int, lambda s: s._cur, _setcur, notify=changed)


app = QGuiApplication(sys.argv)
here = os.path.dirname(os.path.abspath(__file__))
sddm = Sddm()
users = ListModel(["name", "realName", "homeDir", "icon", "needsPassword"], [
    {"name": "taksyon", "realName": "Taksyon", "homeDir": "/home/taksyon",
     "icon": os.path.join(here, "avatar.png"), "needsPassword": True},
    {"name": "guest", "realName": "", "homeDir": "/home/guest", "icon": "", "needsPassword": True},
], last=0)
sessions = ListModel(["file", "name", "exec", "comment"], [
    {"file": "hyprland.desktop", "name": "Hyprland"},
    {"file": "hyprland-uwsm.desktop", "name": "Hyprland (uwsm-managed)"},
    {"file": "plasma.desktop", "name": "Plasma (Wayland)"},
], last=0)
kbd = Keyboard()

conf = {"clock24": "true", "unitName": "UNIT 01"}
for kv in filter(None, os.environ.get("PREVIEW_CONFIG", "").split(",")):
    k, _, v = kv.partition("="); conf[k] = v

view = QQuickView()
ctx = view.rootContext()
for name, obj in {"sddm": sddm, "userModel": users, "sessionModel": sessions,
                  "keyboard": kbd, "config": conf,
                  "primaryScreen": os.environ.get("PREVIEW_PRIMARY", "1") != "0"}.items():
    ctx.setContextProperty(name, obj)
for scr in app.screens():
    if scr.name() == os.environ.get("PREVIEW_SCREEN"):
        view.setScreen(scr)
        view.setPosition(scr.geometry().topLeft())
view.setResizeMode(QQuickView.SizeRootObjectToView)
view.resize(W, H)
view.setSource(QUrl.fromLocalFile(os.path.join(theme, "Main.qml")))
if view.status() == QQuickView.Error:
    for e in view.errors(): print(e.toString())
    sys.exit(1)
view.show()

u = min(W / 1920, H / 1200)
ox, oy = (W - 1920 * u) / 2, (H - 1200 * u) / 2
pt = lambda s: QPoint(int(ox + float(s.split(",")[0]) * u), int(oy + float(s.split(",")[1]) * u))

def send_key(key, text=""):
    for t in (QEvent.KeyPress, QEvent.KeyRelease):
        QGuiApplication.sendEvent(view, QKeyEvent(t, key, Qt.NoModifier, text))

steps = [s for s in script.split(";") if s]
def run(i=0):
    if i >= len(steps):
        print("\n".join(log) or "(no sddm calls)")
        app.quit(); return
    kind, _, arg = steps[i].partition("=")
    delay = 50
    if kind == "wait": delay = int(float(arg) * 1000)
    elif kind == "shot":
        view.grabWindow().save(os.path.join(out, arg + ".png")); print("shot", arg)
    elif kind == "frames":
        name, n, iv = arg.split(",")
        def grab(k=0):
            if k >= int(n): QTimer.singleShot(0, lambda: run(i + 1)); return
            view.grabWindow().save(os.path.join(out, f"{name}{k:04d}.jpg"), quality=90)
            QTimer.singleShot(int(float(iv) * 1000), lambda: grab(k + 1))
        grab(); return
    elif kind == "type":
        for c in arg: send_key(ord(c.upper()), c)
    elif kind == "key": send_key(getattr(Qt, "Key_" + arg), "\r" if arg == "Return" else "")
    elif kind == "click": QTest.mouseClick(view, Qt.LeftButton, Qt.NoModifier, pt(arg))
    elif kind == "press": QTest.mousePress(view, Qt.LeftButton, Qt.NoModifier, pt(arg))
    elif kind == "release": QTest.mouseRelease(view, Qt.LeftButton, Qt.NoModifier, pt(arg))
    elif kind == "caps": kbd.capsLock = arg == "1"
    elif kind == "led":
        name, on = arg.split(",")
        leds = os.path.join(out, "leds")
        # both LEDs exist up front, as on a real keyboard
        for led in ("capslock", "numlock"):
            d = os.path.join(leds, "input0::" + led)
            if not os.path.isdir(d):
                os.makedirs(d)
                with open(os.path.join(d, "brightness"), "w") as f: f.write("0\n")
        with open(os.path.join(leds, "input0::" + name, "brightness"), "w") as f: f.write(on + "\n")
        keys = view.rootObject().findChild(QObject, "lockKeys")
        if keys is not None and keys.property("ledsPath") != leds:
            keys.setProperty("ledsPath", leds)
        delay = 400
    elif kind == "swipe":
        parts = arg.split(",")
        dx, fingers = float(parts[0]), int(parts[1]) if len(parts) > 1 else 3
        n = int(parts[2]) if len(parts) > 2 else 12
        dev, c = QPointingDevice.primaryPointingDevice(), QPointF(W / 2, H / 2)
        def gesture(t, d=QPointF()):
            QGuiApplication.sendEvent(view, QNativeGestureEvent(t, dev, fingers, c, c, c, 0, d))
        gesture(Qt.BeginNativeGesture)
        def pan(k=0):
            if k >= n:
                gesture(Qt.EndNativeGesture); QTimer.singleShot(50, lambda: run(i + 1)); return
            gesture(Qt.PanNativeGesture, QPointF(dx / n, 0))
            QTimer.singleShot(16, lambda: pan(k + 1))
        pan(); return
    QTimer.singleShot(delay, lambda: run(i + 1))

QTimer.singleShot(300, run)
app.exec()
