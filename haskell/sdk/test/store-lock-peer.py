"""An independent peer takes exactly the protocol's native store lock."""

import ctypes
import json
import os
import sys
from pathlib import Path

directory, policy_path, names_path = sys.argv[1:]
policy = json.loads(Path(policy_path).read_text())
names = json.loads(Path(names_path).read_text())
fd = os.open(Path(directory) / names["lock"]["value"], os.O_RDONLY | os.O_CREAT, int(policy["fileMode"]["value"], 8))
try:
    if sys.platform == "win32":
        import msvcrt
        from ctypes import wintypes

        class Overlapped(ctypes.Structure):
            _fields_ = [
                ("Internal", ctypes.c_size_t),
                ("InternalHigh", ctypes.c_size_t),
                ("Offset", wintypes.DWORD),
                ("OffsetHigh", wintypes.DWORD),
                ("hEvent", wintypes.HANDLE),
            ]

        kernel = ctypes.WinDLL("kernel32", use_last_error=True)
        lock = kernel.LockFileEx
        lock.argtypes = [
            wintypes.HANDLE,
            wintypes.DWORD,
            wintypes.DWORD,
            wintypes.DWORD,
            wintypes.DWORD,
            ctypes.POINTER(Overlapped),
        ]
        lock.restype = wintypes.BOOL
        where = Overlapped()
        where.OffsetHigh = names["windowsLockOffsetHigh"]["value"]
        length = names["windowsLockLength"]["value"]
        if not lock(msvcrt.get_osfhandle(fd), 2, 0, length, 0, ctypes.byref(where)):
            raise ctypes.WinError(ctypes.get_last_error())
    else:
        import fcntl

        fcntl.flock(fd, fcntl.LOCK_EX)
    print("held", flush=True)
    sys.stdin.readline()
finally:
    os.close(fd)
