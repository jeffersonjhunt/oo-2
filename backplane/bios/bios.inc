; bios.inc: what the OO-2 BIOS's source files share (hw/design.md, "The banked ROM" and "Boot"; hw/bios.md).
;
; The BIOS is a W65C816S program in the CPU card's 2 MB flash. Page 0 is always at ROM_FIXED ($FF0000); pages 1-3
; are linked into the slots they run in (bios.cfg):
;
;   page 0  ROM_FIXED  the core: reset, the copy into bank 0, the jump table, the far call, the console (COM1 and
;                      the screen), the keys, the interrupts' set-up, the sound card's commands (the bell, BEEP,
;                      STOP), and the system area's image ($FFF800 up)
;   page 1  slot 0     the monitor
;   page 2  slot 1     the drivers' slot: the video card's console, the splash and its sound, and the card table
;   page 3  slot 1     the drivers' slot too: the SD card; and the font, which DMA reads from the flash
;   page 8  (no slot)  the boot splash's image, which DMA reads from the flash into the video card (splash.s)
;   page 9  (no slot)  the splash's sound, on into page 10, which DMA reads from the flash into the sound card
;                      (bootsound.s)
;
; Slot 0 keeps page 1 (the monitor) once the monitor runs; slot 1 shows whichever driver page is called, switched by
; the far call (FAR below), and given back after; slot 2 shows page 3 but for the flash update (flash.s), which
; writes the flash through it. Code in a slot never switches its
; own slot: a call to another page goes through the far call in page 0, which refuses one that would.
;
; Conventions, everywhere in the BIOS: native mode; A, X and Y 8 bits (M and X set) unless a routine says it widens
; them, and back to 8 bits before it returns; D = BIOS_DP (bank 0's system area), so the BIOS's variables are its
; direct page; the data bank register is never relied on: memory and I/O are reached by long addresses (`f:`) or
; long pointers in the direct page (`[ptr]`). A string is 0-ended.

        .p816
        .smart  off

        .include "backplane.inc"

; The BIOS's version: the banner says it, and BIOS_VERSION gives it. The first kit was oo2/0.1 (the owner,
; 2026-12-03); R2a's, with the splash and the flash update, is oo2/0.2; R2b's, with the diagnostics in pages 6-7, is
; oo2/0.3; BIOS 0.4's, with the sound card (the splash's sound, the bell, BEEP and STOP, the diagnostics' stage 10),
; is oo2/0.4; BIOS 0.5's, with Apple IIe mode's launcher (stage A2), is oo2/0.5; BIOS 0.6's, with EMUCTL gone (the
; OO-2 runs no OO-1 software, the owner, 2026-12-04), is oo2/0.6.
BIOS_MAJOR      = 0
BIOS_MINOR      = 6
.define BIOS_TITLE "OO-2 BIOS 0.6"

; --- bank 0's system area, as the BIOS uses it (hw/design.md, "Bank 0"; BANK0_SYS) --------------------------------
; The ROM's page 0 holds the whole 2 KB image at $FFF800-$FFFFFF, at the same offsets (bios.cfg), and the boot copies
; it into bank 0 with the shadow still on. So the direct page and the buffers start at 0, the entry code and the IRQ
; table are in place, and the vectors are the image's.
BIOS_DP         = $F800                ; $00F800-$00F8FF: the BIOS's direct page (bank 0)
SYS_CODE        = $00F900              ; $00F900-$00FAFF: the system area's code (the interrupts' entry, the handlers)
LINE            = $00FB00              ; $00FB00-$00FB7F: the monitor's input line
LINE_SIZE       = $80
KEYRING         = $00FB80              ; $00FB80-$00FBBF: the keys, put there by the interrupts
KEYRING_SIZE    = $40                  ;   a power of two
SECBUF          = $00FC00              ; $00FC00-$00FDFF: a sector's buffer (the B command's); the flash update's
                                       ;   writer runs here while it writes (flash.s)
SECTOR_SIZE     = 512
STACK_TOP       = $00FF7F              ; $00FE00-$00FF7F: the stack, from its top down
IVTABLE         = $00FF80              ; $00FF80-$00FFBF: the IRQ vector table, IVBASE's reset value
                                       ; $00FFC0-$00FFDF: free; $00FFE0-$00FFFF: the vectors

; --- the flash pages and their slots ----------------------------------------------------------------------------
PAGE_MONITOR    = 1                    ; the monitor, in slot 0
PAGE_CARDS      = 2                    ; the video console and the card table, in slot 1
PAGE_SD         = 3                    ; the SD card, in slot 1; the font
FONT_PAGE       = 3                    ; the font's flash page: DMA reads it by DMA_SP_FLASH, no slot
FONT_SIZE       = 4096                 ; 256 characters of 16 rows
SPLASH_PAGE     = 8                    ; the boot splash's image (hw/design.md's page layout): DMA reads it, no slot
SPLASH_FLASH    = SPLASH_PAGE << 16    ;   its flash offset, as DMA_SP_FLASH addresses it
SPLASH_SIZE     = $8000                ;   the handle it goes into, and what DMA moves: 32 KB (the image and the
                                       ;   page's erased bytes after it)
BOOTSND_PAGE    = 9                    ; the splash's sound (hw/design.md's page layout): pages 9-10, DMA reads it
BOOTSND_FLASH   = BOOTSND_PAGE << 16   ;   its flash offset; its length is bootsound.s's BOOTSND_SIZE
PAGE_DIAG6      = 6                    ; the diagnostics (diag.inc): page 6 in slot 1, page 7 in slot 2, while they run
PAGE_DIAG7      = 7
DG_ENTRY        = ROM_SLOT1 + $10      ; page 6's entry: a JML to diag_start, A the options
DG_SUMS         = ROM_SLOT2 + $FFC0    ; page 7's table of the flash pages' sums (romsums.py writes it)

; The diagnostics' options, as BIOS_DIAG takes them in A and the Console card's switches 16-18 give them at a reset.
DG_ASK          = $01                  ; switch 16: the interactive tests (stage 14)
DG_LOOP         = $02                  ; switch 17: the loop, from stage 3, until a key
DG_FULL         = $04                  ; switch 18: the full run (stage 6 over all 15 MB, four backgrounds)
DG_OPTS         = DG_ASK | DG_LOOP | DG_FULL
DG_SWITCH19     = $08                  ; SWR's third byte: switch 19, up for the diagnostics at a reset
; The sound card as the BIOS uses it (core.s's snd_ routines; cards.s's sound_init and the splash's sound).
SND_UP          = $80                  ; snd_on: the card is up (READY), so the bell, BEEP and STOP reach it
SND_BOOT        = $40                  ; snd_on: the boot sound is loaded under H_BOOTSND, to play with the splash
H_BOOTSND       = 1                    ; the boot sound's handle on the sound card (the BIOS's choice)

; Apple IIe mode's launcher (cards.s's apple_launch; hw/bios.md, "Apple IIe mode"). PROPOSED (BIOS 0.5): switch 20
; up at a reset enters the mode at once, with the first image there is.
IIE_ANY         = $FF                  ; the launcher's image: the first of 0-3 that is there
APPLE_SWITCH20  = $10                  ; SWR's third byte: switch 20, up for Apple IIe mode at a reset

; The breakpoint test's address (stage 14): RAM the boot never touches, in the last part. The reset turns the
; breakpoint off when BPADDR holds this address, and only then (hw/diag.md, "What is left", item 4).
DG_BP_ADDR      = $EF5A10

; A far call: JSL far_call, then the target's 24-bit address and its flash page (core.s). The target runs with that
; page in its slot, returns by RTL, and the slot gets its page back. Pages 1-3 are each linked into one slot, so the
; link checks that the target's bank is the page's slot.
.macro FAR target, page
        .if page = PAGE_MONITOR
        .assert ^(target) = ^ROM_SLOT0, lderror, "FAR: the monitor's page is linked in slot 0"
        .elseif page = PAGE_CARDS .or page = PAGE_SD
        .assert ^(target) = ^ROM_SLOT1, lderror, "FAR: a driver page is linked in slot 1"
        .else
        .error "FAR: a page the BIOS doesn't link"
        .endif
        jsl     far_call
        .faraddr target
        .byte   page
.endmacro

; Print the 0-ended string at the 24-bit address `addr` on the console (core.s's puts: COM1 and the screen).
.macro PUTS addr
        lda     #<(addr)
        sta     ptr
        lda     #>(addr)
        sta     ptr + 1
        lda     #^(addr)
        sta     ptr + 2
        jsl     puts
.endmacro

; Branches that reach anywhere in the bank: on carry set, and on not equal.
.macro JCS target
        bcc     :+
        jmp     target
:
.endmacro
.macro JNE target
        beq     :+
        jmp     target
:
.endmacro
.macro JEQ target
        bne     :+
        jmp     target
:
.endmacro

; Widths, with ca65 told.
.macro A16
        rep     #$20
        .a16
.endmacro
.macro A8
        sep     #$20
        .a8
.endmacro
.macro AXY16
        rep     #$30
        .a16
        .i16
.endmacro
.macro AXY8
        sep     #$30
        .a8
        .i8
.endmacro

; --- what the files share: core.s's direct page variables and page 0's routines (JSL: the fixed page is always
; there). Each file's other variables are in its own .zeropage, which the link puts in the one direct page.
.globalzp ptr, tmp, scr_on, scr_cells, scr_row, scr_col, scr_top, vblk, spl_on
.globalzp snd_on, snd_head, snd_tail, snd_cmd
.global far_call, puts, putc, puthex, crlf, space, getc, keyhit, ms_start, ms_late, monitor_entry, scr_clear
.global snd_call_l, snd_send_l, snd_wait_l
.global BIOS_DIAG
.global apple_find, apple_launch
