# The OO-2 BIOS (hw/bios.md): the CPU card's whole 2 MB flash as one image, bios.rom, from ca65 sources. Needs cc65
# (ca65 and ld65, V2.18 or later) and Python 3.
#
#   make            bios.rom (2 MB), bios.rom.lbl (ld65 -Ln, 24-bit addresses), bios-even.rom and bios-odd.rom
#   make BUILD=dir  the same, objects and images in dir (made if it isn't there)
#   make check      build, with any ca65 or ld65 warning an error, then romcheck.py: the size, the pages, the halves
#
# The boot splash's image, splash/splash.bin, is committed: `make -C splash` remakes it (splash/README.md). The
# splash's sound, bootsound.bin, is made here by bootsound/mkbootsound.py (Python 3 alone) from its committed sources
# (bootsound/README.md), into the build folder, where ca65 finds it.
#
# The kit (oo2/<version>/ in ooe-6502) is written from these by tools/make_kit.py; the emulator runs it with
# machine/oo-2.machine.

# -g: debug info, so -Ln lists every label, not just the exports
AFLAGS  = -g
SRCS    = core.s monitor.s boot.s flash.s cards.s sd.s splash.s bootsound.s diag6.s diag7.s
INCS    = bios.inc backplane.inc diag.inc ooap/ooap.inc
BUILD  ?= .
B       = $(BUILD)
OBJS    = $(addprefix $(B)/,$(SRCS:.s=.o))
ROM     = $(B)/bios.rom
CHIPS   = $(B)/bios-even.rom $(B)/bios-odd.rom

# Linked to a temporary file and renamed, so a failed link leaves no bios.rom; ld65's warnings are kept beside it
# (bios.rom.warn), which `check` fails on. romsums.py writes the flash's sums into page 7 (the diagnostics' stage 1
# checks them) before the rename. Then the flash's two halves, a file each for a programmer.
.DELETE_ON_ERROR:
all: $(ROM) $(CHIPS)

$(B):
	mkdir -p $@

$(ROM): $(OBJS) bios.cfg romsums.py
	ld65 -C bios.cfg $(OBJS) -o $(ROM).tmp -Ln $(ROM).lbl 2> $(ROM).warn || { cat $(ROM).warn; exit 1; }
	@cat $(ROM).warn
	python3 -I romsums.py $(ROM).tmp
	mv $(ROM).tmp $(ROM)

$(B)/bios-odd.rom: $(B)/bios-even.rom
$(B)/bios-even.rom: $(ROM) romsplit.py
	python3 -I romsplit.py $(ROM) $(B)/bios-even.rom $(B)/bios-odd.rom

$(B)/%.o: %.s $(INCS) | $(B)
	ca65 $(AFLAGS) --bin-include-dir $(B) $< -o $@ 2> $@.warn || { cat $@.warn; exit 1; }
	@cat $@.warn

$(B)/sd.o: font/vga8x16.bin
$(B)/splash.o: splash/splash.bin
$(B)/bootsound.o: $(B)/bootsound.bin
$(B)/bootsound.bin: bootsound/mkbootsound.py bootsound/wave.bin bootsound/doctables.inc | $(B)
	python3 -I bootsound/mkbootsound.py $@

# Every tool's warnings are errors here, then the image's own checks.
check: all
	@for w in $(OBJS:=.warn) $(ROM).warn; do \
	  if [ -s $$w ]; then echo "check: $$w is not empty:"; cat $$w; exit 1; fi; done
	python3 -I romcheck.py $(ROM) $(ROM).lbl $(CHIPS) font/vga8x16.bin splash/splash.bin $(B)/bootsound.bin

clean:
	rm -f $(OBJS) $(OBJS:=.warn) $(ROM) $(ROM).tmp $(ROM).lbl $(ROM).warn $(CHIPS) $(B)/bootsound.bin

.PHONY: all check clean
