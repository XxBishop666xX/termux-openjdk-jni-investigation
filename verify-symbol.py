import ctypes
import os
import sys

base = sys.argv[1] if len(sys.argv) > 1 else (
    os.environ["PREFIX"] + "/lib/jvm/java-21-openjdk/lib"
)

ctypes.CDLL(
    base + "/server/libjvm.so",
    mode=ctypes.RTLD_GLOBAL
)

image = ctypes.CDLL(base + "/libjimage.so")

class DlInfo(ctypes.Structure):
    _fields_ = [
        ("dli_fname", ctypes.c_char_p),
        ("dli_fbase", ctypes.c_void_p),
        ("dli_sname", ctypes.c_char_p),
        ("dli_saddr", ctypes.c_void_p)
    ]

dl = ctypes.CDLL("libdl.so")
dl.dladdr.argtypes = [
    ctypes.c_void_p,
    ctypes.POINTER(DlInfo)
]
dl.dladdr.restype = ctypes.c_int

symbol = ctypes.cast(image.JNI_OnLoad, ctypes.c_void_p)
info = DlInfo()

if dl.dladdr(symbol, ctypes.byref(info)):
    print("Symbol:", info.dli_sname)
    print("Owner:", info.dli_fname)
else:
    print("Symbol owner not found")
