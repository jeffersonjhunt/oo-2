; boot.s: flash page 1, in slot 0, beside the monitor: the OS boot (hw/bios.md, "The OS boot"; OODOS 2.x's decision
; D7: the ROM loads BOOT.BIN from the SD card's FAT volume through the card's LIST and MOUNT, and calls it with a
; pointer to a boot record).
;
; os_boot runs after the card table at a reset (core.s), and from the monitor's S. In page 1 because it far-calls both
; driver pages, which share slot 1: page 3's boot_find and boot_load (the card), and page 2's splash_poll and
; card_build (the splash's end, the record's card table).
;
;   1. BOOT.BIN found in the card's root (LIST), its length checked (1 byte to 64 KB), and mounted as unit 1;
;   2. the window: "a key for the monitor" while the splash plays (8 s at most), or for 2 s at a reset with no
;      splash; a key (COM1 or the USB keyboard) there goes to the monitor, the key used up;
;   3. BOOT.BIN read into BOOT_LOAD ($010000) by DMA;
;   4. the boot record built at BOOTREC ($00F000): the BIOS's version, the RAM found, the boot device, BOOT.BIN's
;      place and length, the Console card's switches, the card table, whether the screen and the sound card are up;
;   5. core.s's boot_call calls it.
;
; Each failure says why on the line "boot: " began, and os_boot returns (carry set) to the monitor.

        .include "bios.inc"

        .import splash_poll

        .zeropage
ob_auto:        .res    1              ; bit 7: the reset's boot (a window even with no splash); clear: the monitor's S
ob_secs:        .res    1              ; the window's seconds left
ob_ptr:         .res    3              ; the RAM probe's address
ob_old:         .res    1              ;   the byte it found there
ob_w:           .res    2              ; the record's length, worked out

        .segment "MONITOR"

; os_boot: A bit 7 set for the reset's boot, clear for the monitor's S. Back (RTL) only when it didn't boot: nothing
; to boot, a key, or a failed read, each said; else BOOT.BIN is called (core.s's boot_call) and the monitor follows it
; if it ever returns.
os_boot:
        sta     ob_auto
        PUTS    s_boot
        FAR     boot_find, PAGE_SD
        bcc     :+
        rtl                            ; it said why
:       PUTS    s_found                ; its length, then the window's offer
        lda     bt_size + 2
        jsl     puthex
        lda     bt_size + 1
        jsl     puthex
        lda     bt_size
        jsl     puthex
        PUTS    s_bytes
        ; The window: while the splash plays, 8 s at most; with none, 2 s at a reset, and none from the monitor.
        lda     #8
        sta     ob_secs
        bit     spl_on
        bmi     @sec
        bit     ob_auto
        bpl     @load
        lda     #2
        sta     ob_secs
@sec:   jsl     ms_start
@poll:  jsl     keyhit
        bcs     @key
        bit     spl_on
        bpl     @timed
        FAR     splash_poll, PAGE_CARDS ; its handles freed once it ends
        bit     spl_on
        bpl     @load                  ; it just ended: on
@timed: jsl     ms_late
        bcc     @poll
        dec     ob_secs
        bne     @sec
@load:  PUTS    s_boot
        FAR     boot_load, PAGE_SD
        bcc     :+
        rtl                            ; it said why
:       PUTS    s_call
        jsr     record
        jml     boot_call              ; core.s: never back here
@key:   PUTS    s_skip
        sec
        rtl

; record: the boot record at BOOTREC, version 1 (bios.inc's RB_ and RC_; hw/bios.md, "The boot record").
record: ldx     #RB_TABLE - 1          ; the header cleared: the reserved bytes 0
        lda     #0
:       sta     f:BOOTREC,x
        dex
        bpl     :-
        FAR     card_build, PAGE_CARDS ; A: the entries
        sta     f:BOOTREC + RB_NCARDS
        A16
        and     #$00FF
        asl     a
        asl     a
        asl     a
        sta     ob_w                   ; x 8,
        asl     a
        asl     a
        clc
        adc     ob_w                   ;   x 40 (RC_SIZE)
        clc
        adc     #RB_TABLE
        sta     f:BOOTREC + RB_LEN
        lda     #RB_VERSION
        sta     f:BOOTREC + RB_VER
        lda     #RB_TABLE
        sta     f:BOOTREC + RB_CARDS
        A8
        .assert RC_SIZE = 40, error, "record's arithmetic: x 40"
        lda     #RC_SIZE
        sta     f:BOOTREC + RB_CARDSZ
        lda     #BIOS_MAJOR
        sta     f:BOOTREC + RB_ROMMAJ
        lda     #BIOS_MINOR
        sta     f:BOOTREC + RB_ROMMIN
        ; The flags; the Console card's switches with it.
        lda     #0
        bit     scr_on
        bpl     :+
        ora     #RBF_SCREEN
:       bit     snd_on
        bpl     :+
        ora     #RBF_SOUND
:       sta     ob_w
        lda     f:CONSOLE_ID
        cmp     #CONSOLE_ID_V2
        bne     @flags
        lda     f:CONSOLE_ID           ; read twice, agreeing
        cmp     #CONSOLE_ID_V2
        bne     @flags
        lda     ob_w
        ora     #RBF_CONSOLE
        sta     ob_w
        ldx     #2
:       lda     f:CONSOLE_SWR,x
        sta     f:BOOTREC + RB_SWITCHES,x
        dex
        bpl     :-
@flags: lda     ob_w
        sta     f:BOOTREC + RB_FLAGS
        ; The boot device, and BOOT.BIN.
        lda     #(SD - IO_BASE) / IO_BLOCK
        sta     f:BOOTREC + RB_BOOTMOD
        lda     #BOOT_UNIT
        sta     f:BOOTREC + RB_FILEUNIT
        lda     #<BOOT_LOAD
        sta     f:BOOTREC + RB_LOAD
        lda     #>BOOT_LOAD
        sta     f:BOOTREC + RB_LOAD + 1
        lda     #^BOOT_LOAD
        sta     f:BOOTREC + RB_LOAD + 2
        ldx     #3
:       lda     bt_size,x
        sta     f:BOOTREC + RB_SIZE,x
        dex
        bpl     :-
        ; The RAM: whole banks from 0 up.
        jsr     ram_probe
        sta     f:BOOTREC + RB_RAM + 2
        rts

; ram_probe: the CPU's RAM, in 64 KB banks from bank 0 up: each bank's first byte written $55 and then $AA and read
; back (a ROM byte read between, so a bus with nothing on it can't hand the written value back), then given its old
; value again. The first bank that fails ends it; bank 0 always answers (the BIOS runs in it), and TOPMB ends it at
; the most. A: the banks.
ram_probe:
        stz     ob_ptr
        stz     ob_ptr + 1
        lda     #1
        sta     ob_ptr + 2
@bank:  lda     [ob_ptr]
        sta     ob_old
        lda     #$55
        sta     [ob_ptr]
        lda     f:ROM_FIXED
        lda     [ob_ptr]
        cmp     #$55
        bne     @end
        lda     #$AA
        sta     [ob_ptr]
        lda     f:ROM_FIXED
        lda     [ob_ptr]
        cmp     #$AA
        bne     @end
        lda     ob_old
        sta     [ob_ptr]
        inc     ob_ptr + 2
        lda     ob_ptr + 2
        cmp     #^TOPMB
        bne     @bank
        rts
@end:   lda     ob_old                 ; (nothing there, most likely; written back all the same)
        sta     [ob_ptr]
        lda     ob_ptr + 2
        rts

s_boot:     .byte   "boot: ", 0
s_found:    .byte   "BOOT.BIN, $", 0
s_bytes:    .byte   " bytes: a key for the monitor", $0D, $0A, 0
s_skip:     .byte   "boot: a key: the monitor", $0D, $0A, 0
s_call:     .byte   "BOOT.BIN at 010000, called", $0D, $0A, 0
