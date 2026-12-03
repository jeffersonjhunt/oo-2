#!/usr/bin/env python3
"""Write the OO-2's kit for the emulator (hw/design.md, "The kit"): oo2/<version>/ in a target folder, normally the
root of an ooe-6502 checkout.

    python3 -I tools/make_kit.py TARGET            # TARGET/oo2/<the BIOS's version>/
    python3 -I tools/make_kit.py TARGET --dirty    # from a tree with changes not committed (not for a release)

It builds the BIOS from this repository (make -C backplane/bios check, into a scratch folder), then writes into the
kit's folder, replacing what is there:

    oo-2.machine                  machine/oo-2.machine
    bios.rom, bios.rom.lbl        the whole 2 MB flash and its labels (ld65 -Ln, 24-bit addresses)
    bios-even.rom, bios-odd.rom   the flash's two halves, for a programmer
    LICENSE-CC-BY-SA-4.0.txt      the font's licence (backplane/bios/font/): the font is inside bios.rom
    MANIFEST                      each file's sha256, from the target's root, and the oo-2 commit it was built from

The version is the BIOS's (backplane/bios/bios.inc, BIOS_MAJOR and BIOS_MINOR), which its banner says. Without
--dirty it refuses a tree whose backplane/, machine/ or tools/ have changes not committed, so the MANIFEST's commit
is what was built.
"""

import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIOS = os.path.join(REPO, "backplane", "bios")


def git(*args):
    return subprocess.run(["git", "-c", "safe.directory=*", "-C", REPO, *args], check=True, capture_output=True,
                          text=True).stdout.strip()


def version():
    with open(os.path.join(BIOS, "bios.inc"), encoding="utf-8") as f:
        text = f.read()
    major = re.search(r"^BIOS_MAJOR\s*=\s*(\d+)", text, re.M)
    minor = re.search(r"^BIOS_MINOR\s*=\s*(\d+)", text, re.M)
    if not major or not minor:
        sys.exit("make_kit: no BIOS_MAJOR or BIOS_MINOR in bios.inc")
    return f"{major.group(1)}.{minor.group(1)}"


def sha256(path):
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("target", help="where oo2/<version>/ goes: an ooe-6502 checkout's root")
    ap.add_argument("--dirty", action="store_true", help="allow changes not committed")
    args = ap.parse_args()

    changed = git("status", "--porcelain", "--", "backplane", "machine", "tools")
    if changed and not args.dirty:
        sys.exit("make_kit: backplane/, machine/ or tools/ have changes not committed (--dirty to go on):\n" + changed)
    commit = git("rev-parse", "HEAD")
    tags = git("tag", "--points-at", "HEAD").split()
    ver = version()
    kit = os.path.join(args.target, "oo2", ver)

    with tempfile.TemporaryDirectory(prefix="oo2-kit.") as build:
        subprocess.run(["make", "-s", "-C", BIOS, f"BUILD={build}", "check"], check=True)
        files = [
            ("oo-2.machine", os.path.join(REPO, "machine", "oo-2.machine"), "machine/oo-2.machine"),
            ("bios.rom", os.path.join(build, "bios.rom"), "make -C backplane/bios (ca65 and ld65)"),
            ("bios.rom.lbl", os.path.join(build, "bios.rom.lbl"), "the same build: ld65 -Ln, 24-bit addresses"),
            ("bios-even.rom", os.path.join(build, "bios-even.rom"), "the same build: the flash's even bytes"),
            ("bios-odd.rom", os.path.join(build, "bios-odd.rom"), "the same build: the flash's odd bytes"),
            ("LICENSE-CC-BY-SA-4.0.txt", os.path.join(BIOS, "font", "LICENSE-CC-BY-SA-4.0.txt"),
             "backplane/bios/font/ (the font inside bios.rom)"),
        ]
        if os.path.isdir(kit):
            shutil.rmtree(kit)
        os.makedirs(kit)
        for name, src, _ in files:
            shutil.copyfile(src, os.path.join(kit, name))

    where = f"oo-2 {commit[:12]}" + (f" (tag {', '.join(tags)})" if tags else "") + \
        (", with changes not committed" if changed else "")
    lines = [
        f"# The OO-2 {ver} kit: the OO-2's machine file and its ROM BIOS, as oo-2 built them, for the emulator to run",
        "# (oo-2's hw/design.md, \"The kit\"). Written by oo-2's tools/make_kit.py; committed as built, frozen.",
        "# tools/check_kit.py holds each file to its sum here.",
        "#",
        f"# Source: {where}; https://github.com/jeffersonjhunt/oo-2/tree/{commit}",
    ]
    width = max(len(n) for n, _, _ in files)
    for name, _, how in files:
        lines.append(f"#   {name:<{width}}  {how}")
    lines += ["#", "# sha256                                                            file (from the repository's root)"]
    for name, _, _ in files:
        lines.append(f"{sha256(os.path.join(kit, name))}  oo2/{ver}/{name}")
    with open(os.path.join(kit, "MANIFEST"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"make_kit: {kit}: {len(files)} files and MANIFEST, from {where}")


if __name__ == "__main__":
    main()
