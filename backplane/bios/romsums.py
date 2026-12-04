#!/usr/bin/env python3
"""The flash's sums, for the diagnostics' stage 1 (hw/diag.md; hw/bios.md, "The diagnostics").

    python3 romsums.py bios.rom

Writes, into the linked image, page 7's table at its offset $FFC0: for each of pages 0-11, the 32-bit sum (modulo
2^32) of the page's little-endian 16-bit words, low byte first; page 7's own sum covers $0000-$FFBF, the table
left out; pages 9-10 (the splash's sound, BIOS 0.4) are the build's too. Pages 4-5 (the user's Apple IIe images) and
11 (free; the flash update may write it) aren't the build's to sum: their entries stay $FFFFFFFF, which stage 1 reads
as "not summed". The sums are what diag6.s's SUMPAGE adds up through slot 0, word by word.
"""

import sys

PAGE = 0x10000
TABLE = 7 * PAGE + 0xFFC0
SUMMED = (0, 1, 2, 3, 6, 7, 8, 9, 10)
PAGES = 12


def page_sum(data):
    return sum(data[i] | data[i + 1] << 8 for i in range(0, len(data), 2)) & 0xFFFFFFFF


def main(path):
    rom = bytearray(open(path, "rb").read())
    if len(rom) != 32 * PAGE:
        sys.exit(f"romsums: {path} is {len(rom)} bytes, not 2 MB")
    if rom[TABLE:TABLE + 4 * PAGES] != b"\xFF" * (4 * PAGES):
        sys.exit("romsums: page 7's table isn't erased: linked with something there?")
    for n in range(PAGES):
        if n not in SUMMED:
            continue
        end = 0xFFC0 if n == 7 else PAGE
        s = page_sum(rom[n * PAGE:n * PAGE + end])
        rom[TABLE + 4 * n:TABLE + 4 * n + 4] = s.to_bytes(4, "little")
    open(path, "wb").write(rom)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
