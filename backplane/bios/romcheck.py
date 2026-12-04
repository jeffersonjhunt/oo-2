#!/usr/bin/env python3
"""The built BIOS image's own checks (make check; hw/bios.md, "The build").

    python3 romcheck.py bios.rom bios.rom.lbl bios-even.rom bios-odd.rom font/vga8x16.bin splash/splash.bin \
        bootsound.bin

- bios.rom is the whole flash, exactly 2 MB: 32 pages of 64 KB;
- the pages the BIOS doesn't use (4-5 and 11-31) are erased, all $FF, and pages 0-3 and 6-10 each hold something;
- pages 6 and 7 are the diagnostics: each starts "OO2DIAG" and its digit, page 6's entry (DG_ENTRY, $10) is a JML,
  and page 7's table at $FFC0 holds each summed page's sum (romsums.py's), $FFFFFFFF for the pages not summed;
- the memory stages' kernels (DGKERN, copied to $00FB00) fit below the IRQ table ($00FB00-$00FF7F);
- page 8 is the splash's image, splash/splash.bin byte for byte at its start (a version 3 image: OOES, 3), and
  erased after it, so what DMA moves past the image is $FF;
- pages 9-10 are the splash's sound, bootsound.bin (mkbootsound.py's) byte for byte from page 9's start, a version 1
  object ("OOBS", 1, its lengths adding up to its size, its CRC-32 right), longer than a page and no longer than two,
  and erased after it;
- the flash update's writer (the FLRAM segment, copied to SECBUF to run) fits in SECBUF's 512 bytes;
- page 0 starts with the jump table (a JML at each of its twelve entries: BIOS_DIAG the ninth, BIOS_BEEP and BIOS_STOP
  the tenth and eleventh, BIOS_APPLE the twelfth), its reset vector ($FFFC, read through the boot shadow) is the label `reset`, in page 0, and
  its IRQ vector table at $FF80 is 16 JMLs; the five entries frozen at OODOS 2.0 (BIOS_COLD, BIOS_MONITOR,
  BIOS_VERSION, BIOS_DIAG, BIOS_APPLE) are at their addresses;
- the OS boot's parts are where they run: os_boot in page 1 (slot 0), boot_find and boot_load in page 3 and card_build
  in page 2 (slot 1), boot_call in page 0;
- BIOS_MONITOR's JML goes to j_monitor (BIOS 0.8: the system area afresh), and what it and BIOS_APPLE run before the
  slots are the BIOS's again (j_monitor, j_apple, sys_init, iie_seek) is in page 0;
- the font in page 3 is font/vga8x16.bin, byte for byte, at the label `font`;
- the labels are 24-bit (`al FF0000 .BIOS_COLD`);
- the two halves interleave to bios.rom.

It prints each page's use and the image's sha256.
"""

import hashlib
import struct
import sys
import zlib

PAGE = 0x10000
PAGES = 32
USED = (0, 1, 2, 3, 6, 7, 8, 9, 10)
SPLASH_PAGE = 8
BOOTSND_PAGE = 9                # the splash's sound: pages 9-10
SECBUF, SECBUF_SIZE = 0x00FC00, 512
DG_KERN, DG_KERN_SIZE = 0x00FB00, 0x480   # the diagnostics' kernels: $00FB00-$00FF7F
JUMPS = 12                    # the jump table's entries (core.s)
SUMS = 0xFFC0                 # page 7's table of the pages' sums (romsums.py)
SUMMED = (0, 1, 2, 3, 6, 7, 8, 9, 10)
SUM_PAGES = 12
JML = 0x5C
FROZEN = {"BIOS_COLD": 0xFF0000, "BIOS_MONITOR": 0xFF0004, "BIOS_VERSION": 0xFF001C, "BIOS_DIAG": 0xFF0020,
          "BIOS_APPLE": 0xFF002C}   # frozen at OODOS 2.0 (hw/bios.md, "The jump table")


def fail(why):
    sys.exit(f"romcheck: {why}")


def labels(path):
    out = {}
    with open(path) as f:
        for line in f:
            parts = line.split()
            if len(parts) == 3 and parts[0] == "al":
                out[parts[2].lstrip(".")] = int(parts[1], 16)
    return out


def main(rom_path, lbl_path, even_path, odd_path, font_path, splash_path, bootsnd_path):
    rom = open(rom_path, "rb").read()
    if len(rom) != PAGES * PAGE:
        fail(f"{rom_path} is {len(rom)} bytes, not {PAGES * PAGE} (2 MB)")
    pages = [rom[n * PAGE:(n + 1) * PAGE] for n in range(PAGES)]
    for n, page in enumerate(pages):
        erased = page.count(0xFF) == PAGE
        if n in USED and erased:
            fail(f"page {n} is empty")
        if n not in USED and not erased:
            fail(f"page {n} isn't erased")

    lbl = labels(lbl_path)
    if not lbl:
        fail(f"{lbl_path} has no labels")
    for name in ("BIOS_COLD", "reset", "font", "monitor", "video_init", "sd_boot", "splash_poll", "flash_update",
                 "fl_write", "__FLRAM_RUN__", "__FLRAM_SIZE__", "BIOS_DIAG", "diag_start", "dg_sums",
                 "__DGKERN_RUN__", "__DGKERN_SIZE__", "BIOS_BEEP", "BIOS_STOP", "sound_init", "BIOS_APPLE",
                 "apple_find", "apple_launch", "BIOS_MONITOR", "BIOS_VERSION", "os_boot", "boot_find", "boot_load",
                 "card_build", "boot_call", "j_monitor", "j_apple", "sys_init", "iie_seek"):
        if name not in lbl:
            fail(f"no label {name}")
    if lbl["BIOS_COLD"] != 0xFF0000:
        fail(f"the jump table is at {lbl['BIOS_COLD']:06X}, not FF0000")
    p0 = pages[0]
    for n in range(JUMPS):
        if p0[4 * n] != JML:
            fail(f"jump table entry {n} isn't a JML")
    reset = p0[0xFFFC] | p0[0xFFFD] << 8
    if lbl["reset"] != 0xFF0000 | reset:
        fail(f"the reset vector is {reset:04X}, not the label reset ({lbl['reset']:06X})")
    for n in range(16):
        if p0[0xFF80 + 4 * n] != JML:
            fail(f"IRQ table entry {n} isn't a JML")

    font = open(font_path, "rb").read()
    at = 3 * PAGE + (lbl["font"] & 0xFFFF)
    if rom[at:at + len(font)] != font:
        fail("the font isn't in page 3 at the label font")

    splash = open(splash_path, "rb").read()
    if splash[:5] != b"OOES\x03":
        fail(f"{splash_path} isn't a version 3 splash image")
    p8 = pages[SPLASH_PAGE]
    if p8[:len(splash)] != splash or p8[len(splash):].count(0xFF) != PAGE - len(splash):
        fail("page 8 isn't the splash's image, then erased")
    boot = open(bootsnd_path, "rb").read()
    if len(boot) < 16 or boot[:6] != b"OOBS\x01\x10":
        fail(f"{bootsnd_path} isn't a version 1 boot sound")
    seq_len, wave_len, crc = struct.unpack("<HII", boot[6:16])
    if 16 + seq_len + wave_len != len(boot) or zlib.crc32(boot[16:]) & 0xFFFFFFFF != crc:
        fail(f"{bootsnd_path}'s lengths or CRC-32 aren't its own")
    if not PAGE < len(boot) <= 2 * PAGE:
        fail(f"{bootsnd_path} is {len(boot)} bytes: more than page 9, no more than pages 9 and 10")
    p9 = rom[BOOTSND_PAGE * PAGE:(BOOTSND_PAGE + 2) * PAGE]
    if p9[:len(boot)] != boot or p9[len(boot):].count(0xFF) != 2 * PAGE - len(boot):
        fail("pages 9-10 aren't the boot sound, then erased")
    if lbl["BIOS_BEEP"] != 0xFF0024 or lbl["BIOS_STOP"] != 0xFF0028:
        fail("BIOS_BEEP and BIOS_STOP aren't the jump table's $FF0024 and $FF0028")
    if lbl["BIOS_APPLE"] != 0xFF002C:
        fail("BIOS_APPLE isn't the jump table's $FF002C")
    if lbl["apple_launch"] >> 16 != 0xFD or lbl["apple_find"] >> 16 != 0xFD:
        fail("the Apple IIe launcher isn't in page 2, linked in slot 1")
    for name, at in FROZEN.items():
        if lbl[name] != at:
            fail(f"{name}, frozen at OODOS 2.0, is at {lbl[name]:06X}, not {at:06X}")
    if (lbl["os_boot"] >> 16 != 0xFC or lbl["boot_find"] >> 16 != 0xFD or lbl["boot_load"] >> 16 != 0xFD
            or lbl["card_build"] >> 16 != 0xFD or lbl["boot_call"] >> 16 != 0xFF):
        fail("the OS boot's parts aren't in pages 1 (slot 0), 2 and 3 (slot 1) and 0")
    monitor_jml = p0[5] | p0[6] << 8 | p0[7] << 16
    if monitor_jml != lbl["j_monitor"]:
        fail(f"BIOS_MONITOR's JML goes to {monitor_jml:06X}, not j_monitor ({lbl['j_monitor']:06X})")
    if any(lbl[name] >> 16 != 0xFF for name in ("j_monitor", "j_apple", "sys_init", "iie_seek")):
        fail("BIOS_MONITOR's and BIOS_APPLE's restoring code isn't in page 0")
    if lbl["__FLRAM_RUN__"] != SECBUF or lbl["fl_write"] != SECBUF or lbl["__FLRAM_SIZE__"] > SECBUF_SIZE:
        fail("the flash update's writer doesn't run at SECBUF, or is larger than it")

    for n in (6, 7):
        if pages[n][:8] != b"OO2DIAG" + str(n).encode():
            fail(f"page {n} doesn't start with its signature, OO2DIAG{n}")
    if pages[6][0x10] != JML or lbl["diag_start"] != 0xFD0000 | (pages[6][0x11] | pages[6][0x12] << 8):
        fail("page 6's entry isn't a JML to diag_start")
    if lbl["dg_sums"] != 0xFE0000 | SUMS:
        fail(f"the sums' table is at {lbl['dg_sums']:06X}, not FE{SUMS:04X}")
    for n in range(SUM_PAGES):
        got = int.from_bytes(pages[7][SUMS + 4 * n:SUMS + 4 * n + 4], "little")
        if n in SUMMED:
            end = SUMS if n == 7 else PAGE
            want = sum(pages[n][i] | pages[n][i + 1] << 8 for i in range(0, end, 2)) & 0xFFFFFFFF
        else:
            want = 0xFFFFFFFF
        if got != want:
            fail(f"page {n}'s sum in the table is {got:08X}, not {want:08X}")
    if pages[7][SUMS + 4 * SUM_PAGES:] != b"\xFF" * (PAGE - SUMS - 4 * SUM_PAGES):
        fail("page 7's table isn't erased after its 12 entries")
    if lbl["__DGKERN_RUN__"] != DG_KERN or lbl["__DGKERN_SIZE__"] > DG_KERN_SIZE:
        fail("the diagnostics' kernels don't run at $00FB00, or reach the IRQ table")

    even, odd = open(even_path, "rb").read(), open(odd_path, "rb").read()
    if even != rom[0::2] or odd != rom[1::2]:
        fail("the halves don't interleave to the image")

    for n in USED:
        print(f"romcheck: page {n}: {PAGE - pages[n].count(0xFF):6} bytes not $FF")
    print(f"romcheck: {rom_path}: 2 MB, pages 4-5 and 11-31 erased, the sums right, "
          f"sha256 {hashlib.sha256(rom).hexdigest()}")


if __name__ == "__main__":
    if len(sys.argv) != 8:
        sys.exit(__doc__)
    main(*sys.argv[1:])
