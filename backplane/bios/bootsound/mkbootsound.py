#!/usr/bin/env python3
"""The boot sound as the object the sound card loads under a handle: flash pages 9-10's image (README.md; hw/design.md,
"The splash's sound", decided by the owner on 2026-12-03, points 1-4).

    python3 -I mkbootsound.py OUT.bin              # the object, from wave.bin and doctables.inc beside this file
    python3 -I mkbootsound.py OUT.bin --src DIR    # from DIR's

The samples (wave.bin: the ES5503's wave RAM from address 0) and the sequence (doctables.inc's constants and tables)
were synthesised by the OO-1's own tools, docsamples.py and docgen.py (README.md). The BIOS loads this object into the
sound card by DMA from the flash with BOOT_LOAD ($63), and plays it with BOOTSOUND ($62) and its handle at the vertical
blank where the splash's frame 0 begins (cards.s).

The object, version 1, little-endian throughout (design.md's point 2):

    +0   4  magic "OOBS"
    +4   1  version, 1
    +5   1  the header's length, 16
    +6   2  the sequence's length S (28 + 5 x voices + 4 x rows: 490)
    +8   4  the samples' length W (1 to 81,920: the ES5503's lower 80 KB)
    +12  4  CRC-32 of the S + W bytes after the header (the cards' CRC-32, zlib's)
    +16  S  the sequence:
            +0 frames (2), +2 rows, +3 voices (6), +4 oscillators (24), +5 the impact's frame, +6 the whoosh's
            frame, +7 the upshift's row; +8 F_CRACK, +10 F_PUSH, +12 F_THUNK (2 each); +14 CRACK_VL, +15
            CRACK_VR; +16 the table registers (engine, wind, crack, push, thunk left, thunk right), +22 their
            pointers in the same order; +28 per voice: t0[voices], i0[voices], flags[voices], dlo[voices],
            dhi[voices]; then per row: pitch_lo[rows], pitch_hi[rows], vol_l[rows], vol_r[rows].
            A voice's flags: RIGHT 1, BODY 2, WIND 4, MAIN 8.
    +16+S W the samples, wave RAM's image from address 0

Python 3 alone, no other module; the same bytes every run. Ported from ooe-6502's tools/mkbootsound.py (main aed4a11)
on 2026-12-03, its object only (the emulator's C++ header isn't the BIOS's).
"""

import os
import re
import struct
import sys
import zlib

SRC = os.path.dirname(os.path.abspath(__file__))

MAGIC, VERSION, HEADER = b"OOBS", 1, 16
VOICES, OSCS, WAVE_MOST = 6, 24, 0x14000
FLAGS = {"RIGHT": 1, "BODY": 2, "WIND": 4, "MAIN": 8}
TABLES = ("ENGINE", "WIND", "CRACK", "PUSH", "THUNK_L", "THUNK_R")
VOICE_ROWS = ("ent_t0", "ent_i0", "ent_fl", "ent_dlo", "ent_dhi")
ROWS = ("pitch_lo", "pitch_hi", "vol_l", "vol_r")


def die(msg):
    raise SystemExit(f"mkbootsound.py: {msg}")


def tables(path):
    """doctables.inc: its NAME = value constants and its `name: .byte ...` rows."""
    consts, rows = {}, {}
    with open(path, encoding="ascii") as f:
        for line in f:
            line = line.split(";", 1)[0].strip()
            if not line:
                continue
            m = re.match(r"^([A-Z_][A-Z0-9_]*)\s*=\s*(\$?[0-9A-Fa-f]+)$", line)
            if m:
                v = m.group(2)
                consts[m.group(1)] = int(v[1:], 16) if v.startswith("$") else int(v)
                continue
            m = re.match(r"^([a-z_0-9]+):\s*\.byte\s+(.*)$", line)
            if m:
                out = []
                for item in m.group(2).split(","):
                    item = item.strip()
                    lo = re.match(r"^([<>])\((-?\d+)\)$", item)
                    if lo:
                        n = int(lo.group(2)) & 0xFFFF
                        out.append(n & 0xFF if lo.group(1) == "<" else n >> 8)
                    elif item.startswith("$"):
                        out.append(int(item[1:], 16))
                    else:
                        out.append(int(item))
                rows[m.group(1)] = out
                continue
            die(f"{path}: can't read: {line}")
    return consts, rows


def build(src=SRC):
    """The object's bytes."""
    with open(os.path.join(src, "wave.bin"), "rb") as f:
        wave = f.read()
    c, rows = tables(os.path.join(src, "doctables.inc"))
    if c.get("NVOICES") != VOICES or c.get("OSCS") != OSCS:
        die(f"the player has {VOICES} voices on {OSCS} oscillators")
    for name, bit in FLAGS.items():
        if c.get(name) != bit:
            die(f"{name} is the format's {bit}")
    n = c["LEN"]
    if not 1 <= n <= 255 or any(len(rows[r]) != n for r in ROWS):
        die("the rows' tables want LEN entries, 1-255")
    if any(len(rows[r]) != VOICES for r in VOICE_ROWS):
        die(f"the voices' tables want {VOICES} entries")
    if not 1 <= len(wave) <= WAVE_MOST:
        die(f"wave.bin wants 1 to {WAVE_MOST} bytes")
    seq = struct.pack("<HBBBBBBHHHBB", c["FRAMES"], n, VOICES, OSCS, c["IMPACT"], c["WHOOSH"], c["SHIFT"],
                      c["F_CRACK"], c["F_PUSH"], c["F_THUNK"], c["CRACK_VL"], c["CRACK_VR"])
    seq += bytes(c["T_" + t] for t in TABLES) + bytes(c["P_" + t] for t in TABLES)
    for r in VOICE_ROWS + ROWS:
        seq += bytes(rows[r])
    body = seq + wave
    head = MAGIC + struct.pack("<BBHII", VERSION, HEADER, len(seq), len(wave), zlib.crc32(body) & 0xFFFFFFFF)
    return head + body


def main(argv):
    src = SRC
    if "--src" in argv:
        i = argv.index("--src")
        if i + 1 >= len(argv):
            die("--src wants a directory")
        src = argv[i + 1]
        argv = argv[:i] + argv[i + 2:]
    if len(argv) != 1 or argv[0].startswith("-"):
        raise SystemExit(__doc__.split("\n\n")[1])
    obj = build(src)
    with open(argv[0], "wb") as f:
        f.write(obj)


if __name__ == "__main__":
    main(sys.argv[1:])
