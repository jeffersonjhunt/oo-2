; splash.s: flash page 8, the boot splash's image (splash/README.md; hw/design.md, "Boot splash"; bios.inc).
;
; splashgen.py's version 3 image, 31,795 bytes, at the page's start; the rest of the page erased. No slot shows it:
; video_init (cards.s) sends the image's 32 KB handle its bytes by DMA channel 1 from the flash (DMA_SP_FLASH,
; offset SPLASH_FLASH). The segment is linked at the page's flash offset, so its label is that offset, not a CPU
; address.

        .include "bios.inc"

        .segment "SPLASH"
splash_image:
        .incbin "splash/splash.bin"
        .assert * - splash_image <= SPLASH_SIZE, error, "the splash's image is more than its 32 KB handle"
        .assert splash_image = SPLASH_FLASH, lderror, "the splash's image starts page 8"
