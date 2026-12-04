; bootsound.s: flash pages 9-10, the splash's sound (bootsound/README.md; hw/design.md, "The splash's sound"; bios.inc).
;
; bootsound/mkbootsound.py's object, version 1 (82,426 bytes: "OOBS", its header, the sequence and the samples), from
; page 9's start on into page 10; the rest of page 10 erased. No slot shows it: cards.s's sound_load opens BOOT_LOAD
; with the object's length (BOOTSND_SIZE) and feeds the sound card by DMA channel 2 from the flash (DMA_SP_FLASH,
; offset BOOTSND_FLASH), in runs of 64 KB at most. The Makefile makes bootsound.bin in the build folder, which ca65's
; --bin-include-dir finds. The segment is linked at the pages' flash offset, so its label is that offset.

        .include "bios.inc"

        .export BOOTSND_SIZE

        .segment "BOOTSND"
bootsound:
        .incbin "bootsound.bin"
BOOTSND_SIZE = * - bootsound
        .assert BOOTSND_SIZE > $10000 .and BOOTSND_SIZE <= $20000, error, "the boot sound takes pages 9 and 10"
        .assert bootsound = BOOTSND_FLASH, lderror, "the boot sound starts page 9"
