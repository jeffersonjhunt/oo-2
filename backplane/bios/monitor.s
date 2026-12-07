; monitor.s: flash page 1, in slot 0: the monitor (bios.inc; hw/bios.md, "The monitor").
;
; The OO-1 monitor's way of working, at 24-bit addresses: a line of items, each a hex number or a command. A number
; alone examines that address; a number after '.' dumps up to it; numbers after ':' are deposited from the address
; before it. R runs at the address examined by JML; C calls it by JSL, and the monitor comes back when it returns
; by RTL. B reads the SD card's boot sector and shows it; S boots BOOT.BIN from it (boot.s). W writes RAM into the flash (flash.s). ? lists the
; commands. Keys come from COM1 and the USB keyboard alike (core.s's getc); letters may be either case. While the
; boot splash plays, the monitor works behind it, and frees its handle once it ends (cards.s's splash_poll).
;
;   FF0000          examine one byte
;   1000.10FF       dump 1000-10FF (a key stops a dump)
;   .11FF           dump on from the last address, to 11FF
;   2000: A9 00 6B  deposit three bytes at 2000-2002
;   : 6B            deposit on from where the last deposit ended
;   2000 R          run at 2000 by JML
;   2000 C          call 2000 by JSL
;   B               the SD card's boot sector, into SECBUF, dumped
;   W 10000 8000 90000  write 8000 bytes of RAM from 10000 into the flash at 90000 (page 9), asked first
;   T [F] [L] [A]   the diagnostics (pages 6-7): quick, or F full, L looping, A with the interactive tests; asked
;                   first, since nothing in RAM is kept. T, not D: D is a hex digit (as B is, which already takes
;                   a line that starts with it), and a dump or a deposit at D00000 up must stay typeable.
;   I [N]           Apple IIe mode (cards.s's launcher) with image N, 0-3, or the first there is; the image checked,
;                   then asked first, since banks 00-05 are cleared and only a hard reset comes back. I for the IIe:
;                   A is a hex digit.
;   S               the OS boot (boot.s), as the reset's: BOOT.BIN from the SD card, loaded and called. S for start (or
;                   the SD card): B, the boot sector, is taken, and O would be read as 0.
;
; A program run by R or C starts in native mode with A, X and Y 8 bits, the direct page at 0 and the data bank its
; own; it may use the BIOS's jump table (core.s). One called by C comes back by RTL with its stack as it found it.

        .include "bios.inc"

        .export monitor
        .import sd_boot, splash_poll, flash_update
        .importzp fl_src, fl_len, fl_dst

MODE_XAM        = 0                    ; a number examines
MODE_DUMP       = 1                    ; a number ends a dump
MODE_STORE      = 2                    ; a number is a byte to deposit

        .zeropage
m_xam:          .res    3              ; the address examined, where a dump starts and R and C go
m_store:        .res    3              ; where the next deposited byte goes
m_val:          .res    3              ; the number just read
m_end:          .res    3              ; a dump's last address
m_mode:         .res    1
m_pos:          .res    1              ; the line's next character
m_n:            .res    1              ; a dump row's bytes
m_row:          .res    16             ; a dump row, read once (an I/O register's read has its side effects)

        .segment "MONITOR"

; The monitor: a line at a time, for ever. RTL never.
monitor:
        PUTS    s_hello
        stz     m_xam
        stz     m_xam + 1
        stz     m_xam + 2
@line:  jsr     getline
        jsr     items
        bra     @line

; getline: a line into LINE, ended by a 0. The prompt, then each key echoed: backspace (or Delete) takes one back,
; Escape starts the line again, other control characters are left out; letters made capitals.
getline:
        lda     #'*'
        jsl     putc
        ldx     #0
@key:   jsr     key
        cmp     #$0D
        beq     @done
        cmp     #$08
        beq     @back
        cmp     #$7F
        beq     @back
        cmp     #$1B
        beq     @esc
        cmp     #' '
        bcc     @key
        cmp     #$7F
        bcs     @key                   ; nothing above ASCII
        cpx     #LINE_SIZE - 1
        bcs     @key                   ; the line is full
        cmp     #'a'
        bcc     :+
        cmp     #'z' + 1
        bcs     :+
        and     #$DF                   ; a capital
:       sta     f:LINE,x
        inx
        jsl     putc
        bra     @key
@back:  cpx     #0
        beq     @key
        dex
        lda     #$08                   ; back, a space over it, back
        jsl     putc
        lda     #' '
        jsl     putc
        lda     #$08
        jsl     putc
        bra     @key
@esc:   lda     #'\'
        jsl     putc
        jsl     crlf
        bra     getline
@done:  lda     #0
        sta     f:LINE,x
        jsl     crlf
        rts

; key: getc's key; but while the boot splash plays (spl_on), the keys polled instead, and between them the splash
; asked whether it is over (its handle freed then). No cursor meanwhile: the splash covers the screen. X and Y kept.
key:    bit     spl_on
        bpl     @getc
        jsl     keyhit
        bcs     @got
        phx
        phy
        FAR     splash_poll, PAGE_CARDS
        ply
        plx
        bra     key
@getc:  jsl     getc
@got:   rts

; items: the line's items, left to right.
items:  stz     m_pos
        lda     #MODE_XAM
        sta     m_mode
@next:  jsr     peek                   ; the next item's first character, spaces passed
        bne     :+
        rts                            ; the line's end
:       cmp     #'.'
        bne     :+
        lda     #MODE_DUMP
        bra     @mode
:       cmp     #':'
        bne     :+
        lda     #MODE_STORE
@mode:  sta     m_mode
        inc     m_pos
        bra     @next
:       cmp     #'R'
        bne     :+
        jmp     run
:       cmp     #'C'
        bne     :+
        jmp     call
:       cmp     #'B'
        bne     :+
        inc     m_pos
        jsr     boot
        bra     @next
:       cmp     #'W'
        bne     :+
        jmp     write
:       cmp     #'T'
        bne     :+
        jmp     diag
:       cmp     #'I'
        bne     :+
        jmp     apple
:       cmp     #'S'
        bne     :+
        lda     #0                     ; the monitor's: no window without the splash
        jsl     os_boot                ; back only when it didn't boot, having said why
        rts
:       cmp     #'?'
        bne     :+
        inc     m_pos
        PUTS    s_help
        bra     @next
:       jsr     number
        bcs     @bad
        lda     m_mode
        cmp     #MODE_STORE
        beq     @store
        cmp     #MODE_DUMP
        beq     @dump
        ldx     #2                     ; examine: the address for what follows
:       lda     m_val,x
        sta     m_xam,x
        sta     m_store,x
        dex
        bpl     :-
        jsr     peek
        cmp     #'.'                   ; a dump's start: shown by the dump
        JEQ     @next
        jsr     examine
        jmp     @next
@store: lda     m_val
        sta     [m_store]
        jsr     store_next
        jmp     @next
@dump:  ldx     #2
:       lda     m_val,x
        sta     m_end,x
        dex
        bpl     :-
        jsr     dump
        lda     #MODE_XAM
        sta     m_mode
        jmp     @next
@bad:   PUTS    s_what
        rts

; peek: the line's character at m_pos, spaces passed (m_pos moved past them): A, Z set at the line's end.
peek:   ldx     m_pos
@sp:    lda     f:LINE,x
        cmp     #' '
        bne     @got
        inx
        bra     @sp
@got:   stx     m_pos
        cmp     #0
        rts

; number: hex digits at m_pos into m_val (the last six, so 24 bits). Carry clear if there was one, m_pos past it.
number: stz     m_val
        stz     m_val + 1
        stz     m_val + 2
        ldx     m_pos
        ldy     #0                     ; the digits read
@digit: lda     f:LINE,x
        sec
        sbc     #'0'
        cmp     #10
        bcc     @add
        sbc     #'A' - '0' - 10        ; (carry set) A-F to 10-15
        cmp     #10
        bcc     @end
        cmp     #16
        bcs     @end
@add:   phx
        ldx     #4
@shift: asl     m_val
        rol     m_val + 1
        rol     m_val + 2
        dex
        bne     @shift
        plx
        ora     m_val
        sta     m_val
        inx
        iny
        bra     @digit
@end:   stx     m_pos
        cpy     #1                     ; carry set if any digit
        bcc     @none
        clc
        rts
@none:  sec
        rts

; examine: m_xam and its byte, on a line. m_xam stays.
examine:
        jsr     address
        jsl     space
        lda     [m_xam]
        jsl     puthex
        jsl     crlf
        rts

; address: m_xam as six hex digits and a colon.
address:
        lda     m_xam + 2
        jsl     puthex
        lda     m_xam + 1
        jsl     puthex
        lda     m_xam
        jsl     puthex
        lda     #':'
        jmp     putc_rts

putc_rts:
        jsl     putc
        rts

; store_next: m_store on by one.
store_next:
        inc     m_store
        bne     @done
        inc     m_store + 1
        bne     @done
        inc     m_store + 2
@done:  rts

; dump: m_xam to m_end, 16 bytes a row: the address, the bytes, then them as text. m_xam ends past m_end, so '.'
; goes on from there; after a dump to FFFFFF it has wrapped to 000000, and '.' goes on from 000000. A key stops it.
; m_step alone says where the dump ends, the wrap past FFFFFF among it: m_xam's wrap to 000000 isn't past m_end, so
; asking m_after again after the row would start the dump afresh from 000000 (BIOS 0.12).
dump:   jsr     m_after                ; nothing if the end is before the start
        bcs     @done
@row:   jsr     address
        stz     m_n
@byte:  lda     [m_xam]                ; read once, kept for the text
        ldx     m_n
        sta     m_row,x
        jsl     space
        jsl     puthex
        inc     m_n
        jsr     m_step                 ; m_xam on; carry set past m_end or wrapped
        bcs     @last
        lda     m_n
        cmp     #16
        bne     @byte
        clc                            ; a full row, and more to come
@last:  php                            ; carry: the dump's end, kept through the text
@text:  lda     m_n                    ; a short last row: its text under the others'
@pad:   cmp     #16
        beq     :+
        jsl     space
        jsl     space
        jsl     space
        inc     a
        bra     @pad
:       jsl     space
        jsl     space
        ldx     #0
@char:  lda     m_row,x
        cmp     #' '
        bcc     @dot
        cmp     #$7F
        bcc     :+
@dot:   lda     #'.'
:       jsl     putc
        inx
        cpx     m_n
        bne     @char
        jsl     crlf
        plp
        bcs     @done                  ; the end, by m_step
        jsl     keyhit                 ; a key stops it (and is used up)
        bcc     @row
@done:  rts

; m_step: m_xam on by one; carry set if it is now past m_end (or wrapped past $FFFFFF).
m_step: inc     m_xam
        bne     m_after
        inc     m_xam + 1
        bne     m_after
        inc     m_xam + 2
        bne     m_after
        sec
        rts
; m_after: carry set if m_xam is past m_end.
m_after:
        lda     m_end + 2
        cmp     m_xam + 2
        bne     @cmp
        lda     m_end + 1
        cmp     m_xam + 1
        bne     @cmp
        lda     m_end
        cmp     m_xam
@cmp:   bcc     @past                  ; end < xam
        clc
        rts
@past:  sec
        rts

; R: run at m_xam by JML. The program's direct page is 0, its data bank its own.
run:    lda     m_xam + 2
        pha
        plb
        pea     0
        pld
        jml     [BIOS_DP + m_xam]

; C: call m_xam by JSL; its RTL comes back here, and the monitor takes up with the next line.
call:   phk
        per     @back - 1
        lda     m_xam + 2
        pha
        plb
        pea     0
        pld
        jml     [BIOS_DP + m_xam]
@back:  clc                            ; native, whatever it left
        xce
        AXY8
        pea     BIOS_DP
        pld
        lda     #0
        pha
        plb
        cli
        jsl     crlf
        rts

; W S L F: the flash update (flash.s's flash_update) of L bytes of RAM from S into the flash at offset F. The rest of
; the line is its: three numbers, else "?" and nothing done.
write:  inc     m_pos
        ldx     #0
@arg:   phx
        jsr     peek
        jsr     number
        plx
        bcs     @bad
        lda     m_val
        sta     fl_src,x
        lda     m_val + 1
        sta     fl_src + 1,x
        lda     m_val + 2
        sta     fl_src + 2,x
        inx
        inx
        inx
        cpx     #9
        bne     @arg
        jsl     flash_update
        rts
@bad:   PUTS    s_what
        rts
        .assert fl_len = fl_src + 3 .and fl_dst = fl_len + 3, error, "W's three numbers are one after another"

; T: the diagnostics. The rest of the line is its options, letters in any order (F full, L loop, A ask); then asked,
; and Y goes into them (BIOS_DIAG), which never come back unless pages 6-7 hold none.
diag:   inc     m_pos
        stz     m_n                    ; the options
@opt:   jsr     peek
        beq     @ask
        inc     m_pos
        ldx     #2
:       cmp     f:opt_keys,x
        beq     @set
        dex
        bpl     :-
        PUTS    s_what
        rts
@set:   lda     f:opt_bits,x
        ora     m_n
        sta     m_n
        bra     @opt
@ask:   PUTS    s_diag
        jsr     key
        pha
        jsl     putc
        jsl     crlf
        pla
        and     #$DF
        cmp     #'Y'
        bne     @no
        lda     m_n
        jsl     BIOS_DIAG
        PUTS    s_nodiag               ; back only if there are none
        rts
@no:    PUTS    s_notrun
        rts

; I [N]: Apple IIe mode with image N (one digit, 0-3), or the first there is. The image checked (apple_find, which says
; why when there is none), then asked; Y enters the mode (apple_launch), which never comes back.
apple:  inc     m_pos
        jsr     peek
        beq     @any
        cmp     #'0'
        bcc     @bad
        cmp     #'4'
        bcs     @bad
        and     #$0F
        sta     m_n
        inc     m_pos
        jsr     peek
        beq     @find                  ; nothing after the digit
@bad:   PUTS    s_what
        rts
@any:   lda     #IIE_ANY
        sta     m_n
@find:  lda     m_n
        FAR     apple_find, PAGE_CARDS
        bcs     @done                  ; it said why
        sta     m_n
        PUTS    s_apple
        lda     m_n
        ora     #'0'
        jsl     putc
        PUTS    s_apple2
        jsr     key
        pha
        jsl     putc
        jsl     crlf
        pla
        and     #$DF
        cmp     #'Y'
        bne     @no
        lda     m_n
        FAR     apple_launch, PAGE_CARDS ; never back but with no image, which apple_find has seen
@done:  rts
@no:    PUTS    s_noapple
        rts

; B: the SD card's boot sector (page 3's sd_boot, through the far call: slot 1 shows page 3 for it, then page 2
; again), then dumped from SECBUF.
boot:   FAR     sd_boot, PAGE_SD
        bcs     @done                  ; it said why
        PUTS    s_boot
        lda     #^SECBUF
        jsl     puthex
        lda     #>SECBUF
        jsl     puthex
        lda     #<SECBUF
        jsl     puthex
        lda     #':'
        jsl     putc
        jsl     crlf
        lda     #<SECBUF
        sta     m_xam
        lda     #>SECBUF
        sta     m_xam + 1
        lda     #^SECBUF
        sta     m_xam + 2
        lda     #<(SECBUF + SECTOR_SIZE - 1)
        sta     m_end
        lda     #>(SECBUF + SECTOR_SIZE - 1)
        sta     m_end + 1
        lda     #^(SECBUF + SECTOR_SIZE - 1)
        sta     m_end + 2
        jsr     dump
@done:  rts

s_hello:    .byte   "monitor: ? for its commands", $0D, $0A, 0
s_diag:     .byte   "the diagnostics: nothing in RAM is kept. Run them? (Y/N) ", 0
s_notrun:   .byte   "diagnostics: not run", $0D, $0A, 0
s_nodiag:   .byte   "diagnostics: none in flash pages 6-7", $0D, $0A, 0
opt_keys:   .byte   "FLA"
opt_bits:   .byte   DG_FULL, DG_LOOP, DG_ASK
s_what:     .byte   "?", $0D, $0A, 0
s_boot:     .byte   "the boot sector (LBA 0), at ", 0
s_apple:    .byte   "Apple IIe mode, image ", 0
s_apple2:   .byte   ": banks 00-05 are cleared, and only a hard reset comes back. Enter it? (Y/N) ", 0
s_noapple:  .byte   "Apple IIe mode: not entered", $0D, $0A, 0
s_help:     .byte   "hex addresses, 24 bits:", $0D, $0A
            .byte   " A          examine A", $0D, $0A
            .byte   " A.B        dump A to B; .B on from there", $0D, $0A
            .byte   " A: V V ..  deposit bytes from A; : V on", $0D, $0A
            .byte   " A R        run at A (JML)", $0D, $0A
            .byte   " A C        call A (JSL); its RTL comes back", $0D, $0A
            .byte   " B          read the SD card's boot sector", $0D, $0A
            .byte   " W S L F    write L bytes of RAM from S into the flash at F", $0D, $0A
            .byte   " T [F L A]  the diagnostics: F full, L loop, A ask", $0D, $0A
            .byte   " I [N]      Apple IIe mode, image N (0-3; none: the first there)", $0D, $0A
            .byte   " S          boot: BOOT.BIN from the SD card", $0D, $0A, 0
