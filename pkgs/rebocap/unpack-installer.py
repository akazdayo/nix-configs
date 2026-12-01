"""Extract the Rebocap component from the Qt Installer Framework resource index."""

import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

# Layout described by QtIFW's binarycontent.cpp and binaryformat.cpp.
with open(sys.argv[1], "rb") as installer:
    def read_integer():
        return struct.unpack("<Q", installer.read(8))[0]

    def read_name():
        return installer.read(read_integer()).decode("utf-8")

    end = installer.seek(0, 2)
    installer.seek(-32, 2)
    metadata_count = read_integer()
    base = end - read_integer()
    marker = read_integer()
    cookie = read_integer()
    if (marker, cookie) != (0x12023233, 0xC2630A1C99D668F8):
        raise ValueError("Expected an offline QtIFW installer")

    installer.seek(end - 64 - 16 * metadata_count)
    index_offset = read_integer()
    installer.seek(base + index_offset)
    for _ in range(read_integer()):
        component = read_name()
        offset = read_integer()
        read_integer()  # Collection size
        if component == "com.rebocap.ui":
            break
    else:
        raise ValueError("Rebocap component missing from installer")

    installer.seek(base + offset)
    archives = []
    for _ in range(read_integer()):
        name = read_name()
        offset = read_integer()
        length = read_integer()
        if name.endswith(".7z"):
            archives.append((name, offset, length))

    if not archives:
        raise ValueError("Rebocap component contains no archives")

    with tempfile.TemporaryDirectory() as temporary:
        archive = Path(temporary, "component.7z")
        for name, offset, length in archives:
            print(f"Extracting {name}", flush=True)
            installer.seek(base + offset)
            with archive.open("wb") as output:
                while length:
                    block = installer.read(min(length, shutil.COPY_BUFSIZE))
                    if not block:
                        raise EOFError(f"Truncated archive {name}")
                    output.write(block)
                    length -= len(block)
            subprocess.run(["7zz", "x", "-y", "-bso0", "-bsp0", str(archive)], check=True)
