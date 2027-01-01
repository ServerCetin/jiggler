"""jiggler for Linux: nudges the mouse by 1 px when the user is idle.

X11     : XTest for the movement, XScreenSaver for the idle time.
Wayland : a virtual mouse through /dev/uinput (needs write access, see README);
          idle time from GNOME over D-Bus, other desktops are nudged on every interval.
Only the standard library is used.
"""
import ctypes
import ctypes.util
import fcntl
import os
import re
import struct
import subprocess
import sys
import time

INTERVAL = float(os.environ.get("JIGGLER_INTERVAL", 30))  # check every N seconds
IDLE = float(os.environ.get("JIGGLER_IDLE", 25))          # act when idle >= N seconds

UINPUT_HELP = """jiggler: Wayland'de sanal mouse icin /dev/uinput izni gerekiyor. Bir kez calistir:
  echo 'KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput"' | sudo tee /etc/udev/rules.d/60-jiggler.rules
  echo uinput | sudo tee /etc/modules-load.d/jiggler.conf
sonra bilgisayari yeniden baslat."""


class X11:
    class Info(ctypes.Structure):
        _fields_ = [("window", ctypes.c_ulong), ("state", ctypes.c_int), ("kind", ctypes.c_int),
                    ("til_or_since", ctypes.c_ulong), ("idle", ctypes.c_ulong), ("event_mask", ctypes.c_ulong)]

    def __init__(self):
        def load(name, fallback):
            try:
                return ctypes.CDLL(ctypes.util.find_library(name) or fallback)
            except OSError:
                sys.exit(f"jiggler: {fallback} bulunamadi. Debian/Ubuntu: sudo apt install libxss1 libxtst6")

        self.x, self.ss, self.tst = load("X11", "libX11.so.6"), load("Xss", "libXss.so.1"), load("Xtst", "libXtst.so.6")
        self.x.XOpenDisplay.restype = ctypes.c_void_p
        self.x.XOpenDisplay.argtypes = [ctypes.c_char_p]
        self.x.XDefaultRootWindow.restype = ctypes.c_ulong
        self.x.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
        self.x.XSync.argtypes = [ctypes.c_void_p, ctypes.c_int]
        self.ss.XScreenSaverQueryInfo.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.POINTER(self.Info)]
        self.tst.XTestFakeRelativeMotionEvent.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_ulong]
        self.display = self.x.XOpenDisplay(None)
        if not self.display:
            sys.exit("jiggler: ekrana baglanilamadi (DISPLAY). Masaustu oturumundaki bir terminalden calistir.")

    def idle(self):
        info = self.Info()
        self.ss.XScreenSaverQueryInfo(self.display, self.x.XDefaultRootWindow(self.display), ctypes.byref(info))
        return info.idle / 1000

    def move(self, dx):
        self.tst.XTestFakeRelativeMotionEvent(self.display, dx, 0, 0)
        self.x.XSync(self.display, 0)


class Wayland:
    EV_SYN, EV_KEY, EV_REL = 0, 1, 2
    REL_X, REL_Y, BTN_LEFT = 0, 1, 0x110
    UI_SET_EVBIT, UI_SET_KEYBIT, UI_SET_RELBIT = 0x40045564, 0x40045565, 0x40045566
    UI_DEV_SETUP, UI_DEV_CREATE = 0x405C5503, 0x5501

    def __init__(self):
        try:
            self.fd = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK)
        except OSError:
            sys.exit(UINPUT_HELP)
        # A relative device needs a button to be recognised as a mouse.
        fcntl.ioctl(self.fd, self.UI_SET_EVBIT, self.EV_KEY)
        fcntl.ioctl(self.fd, self.UI_SET_KEYBIT, self.BTN_LEFT)
        fcntl.ioctl(self.fd, self.UI_SET_EVBIT, self.EV_REL)
        fcntl.ioctl(self.fd, self.UI_SET_RELBIT, self.REL_X)
        fcntl.ioctl(self.fd, self.UI_SET_RELBIT, self.REL_Y)
        fcntl.ioctl(self.fd, self.UI_DEV_SETUP, struct.pack("HHHH80sI", 3, 1, 1, 1, b"jiggler", 0))
        fcntl.ioctl(self.fd, self.UI_DEV_CREATE)

    def idle(self):
        # Only GNOME reports a usable idle time here; elsewhere nudge on every interval.
        try:
            out = subprocess.run(["gdbus", "call", "--session", "--dest", "org.gnome.Mutter.IdleMonitor",
                                  "--object-path", "/org/gnome/Mutter/IdleMonitor/Core",
                                  "--method", "org.gnome.Mutter.IdleMonitor.GetIdletime"],
                                 capture_output=True, text=True, timeout=5).stdout
        except (OSError, subprocess.TimeoutExpired):
            out = ""
        match = re.search(r"uint64 (\d+)", out)
        return int(match.group(1)) / 1000 if match else float("inf")

    def move(self, dx):
        for kind, code, value in ((self.EV_REL, self.REL_X, dx), (self.EV_SYN, 0, 0)):
            os.write(self.fd, struct.pack("llHHi", 0, 0, kind, code, value))


def main():
    backend = Wayland() if os.environ.get("WAYLAND_DISPLAY") else X11()
    if "--check" in sys.argv:
        return
    if "--idle" in sys.argv:
        print(backend.idle())
        return
    while True:
        if backend.idle() >= IDLE:
            backend.move(1)
            time.sleep(0.03)
            backend.move(-1)
        time.sleep(INTERVAL)


main()
