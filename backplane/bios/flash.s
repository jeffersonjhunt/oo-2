; flash.s: flash page 1, in slot 0, with the monitor: the flash update (hw/bios.md, "The flash update"; hw/design.md,
; "The ROM's page registers": ROMCTL's FLWE, and the page layout).
;
; The monitor's W command: `W S L F` writes L bytes of RAM from S into the flash at offset F (21 bits, the page in
; bits 20-16). In R2a the source is RAM alone (the BIOS has no file reader yet): something else puts the image there
; first (the monitor's deposits, a program, the bus spy). flash_update:
;
;   1. checks the request before anything is erased (each refusal says why, and changes nothing):
;      - L isn't 0 and the write ends inside the 2 MB;
;      - F starts an 8 KB sector, the flash's smallest erase (a 4 KB sector of each of its two byte-wide chips);
;      - S to S + L - 1 is the CPU's RAM (below TOPMB) and clear of bank 0's system area ($00F800-$00FFFF), where the
;        BIOS's direct page, its stack and the writer itself are;
;      - each page the write touches gets what the page layout gives it, and nothing else:
;        - pages 0-3, the BIOS: only together, one write from offset 0 of at least 256 KB, its page 0 a BIOS's (a
;          JML at its start, the jump table's first entry, and a reset vector at $FFFC). Page 0 is written whole, so
;          its top 2 KB, the system area's image that the boot copies into bank 0, is always the new BIOS's own;
;        - page 4, the Apple IIe ROM images: whole 16 KB images on their 16 KB boundaries, each a IIe's ($06 at its
;          $FBB3, the byte the OO-1's update checked);
;        - page 5, their character sets: its first 32 KB (4 x 8 KB);
;        - pages 6-7, the diagnostics: whole pages;
;        - page 8, the boot splash's image: from the page's start, a splash image (`OOES`);
;        - pages 9-10, the splash's sound: from page 9's start, a boot sound object (`OOBS`), which may run on into
;          page 10; page 10 only as the rest of such a write;
;        - pages 11-31 are free: anything;
;   2. says what it will erase and write, and asks (Y). A write of the BIOS asks a second time;
;   3. copies the writer into SECBUF ($00FC00) and runs it there, with interrupts off and the USB keyboard's
;      Pause/Break NMI off (the NMI's handler is in the ROM): the flash can't be read while it is busy, so nothing that
;      runs meanwhile may fetch from it;
;   4. the writer, from RAM alone: FLWE set; both chips put back to reading; every 8 KB sector the write touches
;      erased (both chips at once); each byte programmed (the unlock pair, $A0, the byte; $FF bytes left erased);
;      FLWE cleared; then every byte read back through slot 2 and compared with the RAM. Each erase and program is
;      polled until two reads agree (the toggle bit), 1 s at most. The flash is written through slot 2, ROMPG2 set
;      to each page in turn and put back to 3 after;
;   5. says how it went. A write of the BIOS doesn't come back: the ROM it would return to has changed. Verified, it
;      starts the new BIOS by BIOS_COLD; failed, it tries twice more, then says so on COM1 from RAM and stops (STP):
;      the flash then needs the bus spy (/BOOTSEL and a RAM image that writes it) or a programmer.
;
; The flash's command set is the emulator's model's (two byte-wide chips side by side, even and odd bytes, each its
; own commands at chip addresses $5555 and $2AAA, which a chip compares on A0-A14 alone): within any 64 KB page the
; even chip's command addresses are offsets $AAAA and $5554, the odd chip's one more.
;
; Safety: a write of pages 4-31 never stops the boot, which reads pages 0-3 alone (and pages 8-10 by DMA, whose loss
; shows no splash, or a silent one, and nothing worse: the cards refuse a bad image or object). A power cut while pages 0-3 are written leaves
; the machine unable to start until the bus spy or a programmer writes them again (hw/bios.md, "The flash update").

        .include "bios.inc"

        .export flash_update
        .exportzp fl_src, fl_len, fl_dst
        .import BIOS_COLD
        .import __FLRAM_LOAD__, __FLRAM_RUN__, __FLRAM_SIZE__

SECTOR          = $2000                ; the smallest erase: a 4 KB sector of each chip, interleaved
CMD1            = $AAAA                ; chip address $5555, in any page: the even chip's (the odd chip's + 1)
CMD2            = $5554                ; chip address $2AAA
WSLOT           = ROM_SLOT2            ; the slot the flash is written and read back through
WSLOT_PAGE      = 3                    ;   and the page it shows otherwise (core.s's cold)
BIOS_PAGES      = 4                    ; pages 0-3: the BIOS, written together
IIE_SIZE        = IIE_IMAGE_SIZE       ; page 4 (IIE_PAGE): the Apple IIe ROM images, IIE_ID at IIE_ID_AT in each
SETS_PAGE       = IIE_CHARS_PAGE       ; page 5: their character sets, the page's first IIE_IMAGES x 8 KB
SETS_END        = IIE_IMAGES * IIE_CHARS_SIZE
DIAG_PAGE       = 6                    ; the diagnostics: pages 6 and 7, whole
TIMEOUT         = 1000                 ; ms: an erase or a program that isn't done by then has failed
TRIES           = 3                    ; a write of the BIOS, tried this often before it stops
JML_OP          = $5C

FE_OK           = 0                    ; the writer's answers
FE_ERASE        = 1                    ;   an erase didn't finish
FE_PROGRAM      = 2                    ;   a byte didn't program
FE_VERIFY       = 3                    ;   a byte didn't read back as written

        .zeropage
fl_src:         .res    3              ; the monitor's W: the RAM written from,
fl_len:         .res    3              ;   its bytes,
fl_dst:         .res    3              ;   and the flash offset it goes to
fl_end:         .res    3              ; fl_dst + fl_len: the offset past the write
fl_last:        .res    1              ; the last page it touches
fl_pg:          .res    1              ; the page being checked
fl_ps:          .res    2              ;   the part of it written: its first offset in the page,
fl_pl:          .res    2              ;   and its last
fl_bios:        .res    1              ; bit 7: a write of the BIOS (pages 0-3)
fl_cur:         .res    3              ; the writer's flash offset,
fl_sp:          .res    3              ;   the RAM it comes from,
fl_fp:          .res    3              ;   and the flash through slot 2: WSLOT's bank and fl_cur's low 16 bits
fl_t:           .res    2              ; a poll's start, ms
fl_ms:          .res    2              ;   and now
fl_try:         .res    1              ; a write of the BIOS: the tries left

.macro I16
        rep     #$10
        .i16
.endmacro
.macro I8
        sep     #$10
        .i8
.endmacro
.macro PUT24 var
        lda     var + 2
        jsl     puthex
        lda     var + 1
        jsl     puthex
        lda     var
        jsl     puthex
.endmacro

        .segment "MONITOR"

; flash_update: the W command, from fl_src, fl_len and fl_dst (the monitor's). It says what it did. RTL (but for a
; write of the BIOS, which restarts the machine).
flash_update:
        stz     fl_bios
        ; The range: something to write, and the flash's end not passed.
        lda     fl_len
        ora     fl_len + 1
        ora     fl_len + 2
        bne     :+
        jmp     bad_len
:       A16
        lda     fl_dst
        clc
        adc     fl_len
        sta     fl_end
        A8
        lda     fl_dst + 2
        adc     fl_len + 2
        sta     fl_end + 2
        bcc     :+
        jmp     bad_len                ; past 24 bits
:       cmp     #^FLASH_SIZE
        bcc     @inside
        beq     :+
        jmp     bad_len
:       lda     fl_end
        ora     fl_end + 1
        beq     @inside                ; it ends at the flash's end exactly
        jmp     bad_len
@inside:
        ; A sector's start: the low 13 bits 0.
        lda     fl_dst + 1
        and     #>(SECTOR - 1)
        ora     fl_dst
        beq     :+
        jmp     bad_align
:       ; The source: the CPU's RAM, below TOPMB, and clear of bank 0's system area.
        A16
        lda     fl_src
        clc
        adc     fl_len
        sta     fl_cur                 ; the source's end, past it
        A8
        lda     fl_src + 2
        adc     fl_len + 2
        sta     fl_cur + 2
        bcs     @badsrc
        cmp     #^TOPMB
        bcc     @below
        bne     @badsrc
        lda     fl_cur
        ora     fl_cur + 1
        bne     @badsrc
@below: lda     fl_src + 2
        bne     @src_ok                ; it starts past bank 0: clear of the system area
        lda     fl_cur + 2
        bne     @badsrc                ; from bank 0 past its end: across the system area
        A16
        lda     fl_cur
        cmp     #BANK0_SYS + 1
        A8
        bcc     @src_ok                ; it ends at $00F800 or before
@badsrc:
        jmp     bad_src
@src_ok:
        ; The last page touched: (fl_end - 1)'s.
        A16
        lda     fl_end
        sec
        sbc     #1
        A8
        lda     fl_end + 2
        sbc     #0
        sta     fl_last
        ; Pages 0-3, the BIOS: together, from offset 0, its page 0 a BIOS's.
        lda     fl_dst + 2
        cmp     #BIOS_PAGES
        bcs     @pages
        lda     fl_dst
        ora     fl_dst + 1
        ora     fl_dst + 2
        bne     @badbios
        lda     fl_last
        cmp     #BIOS_PAGES - 1
        bcc     @badbios
        lda     [fl_src]
        cmp     #JML_OP
        bne     @badbios
        I16
        ldy     #$FFFC
        A16
        lda     [fl_src],y
        cmp     #$FFFF
        A8
        I8
        beq     @badbios
        lda     #$80
        sta     fl_bios
        lda     fl_last
        cmp     #BIOS_PAGES
        bcs     :+
        jmp     ask                    ; the BIOS's pages alone
:       lda     #BIOS_PAGES
        bra     @first
@badbios:
        jmp     bad_bios
@pages: lda     fl_dst + 2
@first: sta     fl_pg
        ; The other pages, each part by its page's rule.
@page:  jsr     part
        lda     fl_pg
        cmp     #IIE_PAGE
        beq     @iie
        cmp     #SETS_PAGE
        beq     @sets
        cmp     #DIAG_PAGE
        beq     @diag
        cmp     #DIAG_PAGE + 1
        beq     @diag
        cmp     #SPLASH_PAGE
        beq     @splash
        cmp     #BOOTSND_PAGE
        JEQ     @bsnd
        cmp     #BOOTSND_PAGE + 1
        JEQ     @bsnd10
        jmp     @ok                    ; 11-31: free
@iie:   A16                            ; whole images on their boundaries
        lda     fl_ps
        and     #IIE_SIZE - 1
        bne     @badiie
        lda     fl_pl
        and     #IIE_SIZE - 1
        cmp     #IIE_SIZE - 1
        bne     @badiie
        lda     fl_pl
        sec
        sbc     fl_ps
        xba
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a                      ; (part's bytes - 1) >> 14: the images, less one
        and     #$0003
        tax
        A8
        I16
        ldy     #IIE_ID_AT
@mark:  lda     [fl_sp],y
        cmp     #IIE_ID
        bne     @badiie16
        A16
        tya
        clc
        adc     #IIE_SIZE
        tay
        A8
        dex
        bpl     @mark
        I8
        bra     @ok
@badiie16:
        I8
@badiie:
        A8
        jmp     bad_iie
@sets:  A16
        lda     fl_pl
        cmp     #SETS_END
        A8
        bcc     @ok
        jmp     bad_sets
@diag:  A16
        lda     fl_ps
        bne     @baddiag
        lda     fl_pl
        cmp     #$FFFF
        bne     @baddiag
        A8
        bra     @ok
@baddiag:
        A8
        jmp     bad_diag
@splash:
        A16
        lda     fl_ps
        A8
        bne     @badspl
        ldy     #3
:       tyx
        lda     [fl_sp],y
        cmp     f:s_magic,x
        bne     @badspl
        dey
        bpl     :-
        bra     @ok
@badspl:
        jmp     bad_splash
@bsnd:  A16                            ; page 9: from its start, an OOBS object
        lda     fl_ps
        A8
        bne     @badbs
        ldy     #3
:       tyx
        lda     [fl_sp],y
        cmp     f:s_bsmagic,x
        bne     @badbs
        dey
        bpl     :-
        bra     @ok
@bsnd10:
        lda     fl_dst                 ; page 10: only the rest of a write from page 9's start
        ora     fl_dst + 1
        bne     @badbs
        lda     fl_dst + 2
        cmp     #BOOTSND_PAGE
        bne     @badbs
        bra     @ok
@badbs: jmp     bad_bootsnd
@ok:    lda     fl_pg
        cmp     fl_last
        beq     ask
        inc     fl_pg
        jmp     @page

; Every check passed: say what, and ask. A write of the BIOS asks twice.
ask:    PUTS    s_ask1
        PUT24   fl_dst
        lda     #'-'
        jsl     putc
        A16
        lda     fl_end
        sec
        sbc     #1
        sta     fl_cur
        A8
        lda     fl_end + 2
        sbc     #0
        sta     fl_cur + 2
        PUT24   fl_cur
        PUTS    s_ask2
        PUT24   fl_src
        PUTS    s_yn
        jsr     yes
        bcs     :+
        jmp     not_written            ; (out of a branch's reach since BIOS 0.10's read-modify-write of KBCFG)
:       bit     fl_bios
        bpl     write
        PUTS    s_ask_bios
        jsr     yes
        bcc     not_written
        ; on into the write

; The writer into SECBUF, and run with interrupts off and Pause/Break's NMI off.
write:  sei
        lda     f:USB_ID
        CARD_AT_LEAST USB_ID_V2        ; (BIOS 0.11: $B2 or a later revision)
        bcs     :+
        lda     f:USB_KBCFG
        and     #<~USB_NMI_PAUSE
        sta     f:USB_KBCFG            ; Pause/Break: no NMI while the flash is busy (the layout kept)
:       AXY16
        ldx     #.loword(__FLRAM_LOAD__)
        ldy     #.loword(__FLRAM_RUN__)
        lda     #__FLRAM_SIZE__ - 1
        mvn     #^__FLRAM_LOAD__, #^__FLRAM_RUN__
        AXY8
        jsl     fl_write               ; (a write of the BIOS doesn't come back)
        pha
        lda     f:USB_ID
        CARD_AT_LEAST USB_ID_V2
        bcs     :+
        lda     f:USB_KBCFG
        ora     #USB_NMI_PAUSE
        sta     f:USB_KBCFG            ; as core.s's boot left it
:       cli
        pla
        asl     a
        tax
        lda     f:results,x
        sta     ptr
        lda     f:results + 1,x
        sta     ptr + 1
        lda     #^results
        sta     ptr + 2
        jsl     puts
        cpx     #0
        beq     :+
        PUT24   fl_cur                 ; where it failed
        jsl     crlf
:       rtl

not_written:
        PUTS    s_notw
        rtl

; yes: a key, echoed on its own line: carry set for Y (either case).
yes:    jsl     getc
        pha
        cmp     #' '
        bcc     :+
        jsl     putc
:       jsl     crlf
        pla
        and     #$DF
        cmp     #'Y'
        beq     @y
        clc
        rts
@y:     sec
        rts

; part: page fl_pg's part of the write: fl_ps its first offset in the page, fl_pl its last, fl_sp the RAM it comes
; from (fl_src + fl_pg:fl_ps - fl_dst).
part:   A16
        stz     fl_ps                  ; from the page's start
        lda     #$FFFF
        sta     fl_pl                  ;   to its end
        A8
        lda     fl_pg
        cmp     fl_dst + 2
        bne     :+
        A16
        lda     fl_dst                 ; the first page: from fl_dst
        sta     fl_ps
        A8
:       lda     fl_pg
        cmp     fl_last
        bne     :+
        A16
        lda     fl_end                 ; the last: to fl_end - 1 (in this page: $FFFF if fl_end starts the next)
        dec     a
        sta     fl_pl
        A8
:       A16
        lda     fl_ps
        sec
        sbc     fl_dst
        sta     fl_sp
        A8
        lda     fl_pg
        sbc     fl_dst + 2
        sta     fl_sp + 2
        A16
        lda     fl_sp
        clc
        adc     fl_src
        sta     fl_sp
        A8
        lda     fl_sp + 2
        adc     fl_src + 2
        sta     fl_sp + 2
        rts

; The refusals: why, and nothing changed.
bad_len:    PUTS    s_len
            rtl
bad_align:  PUTS    s_align
            rtl
bad_src:    PUTS    s_src
            rtl
bad_bios:   PUTS    s_bios
            rtl
bad_iie:    PUTS    s_iie
            rtl
bad_sets:   PUTS    s_sets
            rtl
bad_diag:   PUTS    s_diag
            rtl
bad_splash: PUTS    s_splash
            rtl
bad_bootsnd: PUTS   s_bootsnd
            rtl

s_magic:    .byte   "OOES"
s_bsmagic:  .byte   "OOBS"
s_len:      .byte   "flash: nothing to write, or past the flash's end (200000)", $0D, $0A, 0
s_align:    .byte   "flash: the flash offset must start an 8 KB sector (a multiple of 2000)", $0D, $0A, 0
s_src:      .byte   "flash: the source must be RAM below F00000, clear of 00F800-00FFFF", $0D, $0A, 0
s_bios:     .byte   "flash: pages 0-3 are the BIOS: one write of them all from 000000, its page 0 a BIOS's", $0D, $0A, 0
s_iie:      .byte   "flash: page 4 is the IIe ROM images: whole 16 KB images, each a IIe's", $0D, $0A, 0
s_sets:     .byte   "flash: page 5 is the IIe character sets: its first 32 KB", $0D, $0A, 0
s_diag:     .byte   "flash: pages 6-7 are the diagnostics: whole pages", $0D, $0A, 0
s_splash:   .byte   "flash: page 8 is the splash's image: from its start, an OOES image", $0D, $0A, 0
s_bootsnd:  .byte   "flash: pages 9-10 are the splash's sound: from page 9's start, an OOBS object", $0D, $0A, 0
s_ask1:     .byte   "flash: erase and write ", 0
s_ask2:     .byte   " from RAM ", 0
s_yn:       .byte   "? (Y/N) ", 0
s_ask_bios: .byte   "this rewrites the BIOS: a power cut before it ends leaves the machine unable to start."
            .byte   $0D, $0A, "Sure? (Y/N) ", 0
s_notw:     .byte   "flash: not written", $0D, $0A, 0
s_done:     .byte   "flash: written and verified", $0D, $0A, 0
s_erase:    .byte   "flash: an erase didn't finish, at ", 0
s_prog:     .byte   "flash: a byte didn't program, at ", 0
s_verify:   .byte   "flash: a byte doesn't read back as written, at ", 0
results:    .word   .loword(s_done), .loword(s_erase), .loword(s_prog), .loword(s_verify)

; --- the writer: linked to run at SECBUF ($00FC00), copied there by `write` -----------------------------------------
; Entered by JSL with interrupts off, A, X and Y 8 bits, D = BIOS_DP. It fetches nothing from the flash: its code,
; the direct page and the stack are bank 0's RAM, and it reaches the flash, the bridge, the clock and COM1 by long
; addresses. RTL with A: FE_OK, or FE_* and fl_cur the offset. A write of the BIOS never comes back (above).
        .segment "FLRAM"
fl_write:
        lda     #TRIES
        sta     fl_try
@again: lda     #NB_ROM_FLWE
        sta     f:NB_ROMCTL            ; the flash's writes on, for the erase and the program alone
        ; Both chips back to reading: $FF ends a program sequence left half-sent (it programs nothing), then $F0.
        jsr     fl_start
        ldx     #1
@read:  lda     #$FF
        txy
        sta     [fl_fp],y
        jsr     fl_poll
        lda     #$F0
        sta     [fl_fp],y
        dex
        bpl     @read
        ; The erase: every sector the write touches, both chips at once.
@sector:
        ldx     #0
@chip:  jsr     fl_unlock
        lda     #$80
        sta     f:WSLOT + CMD1,x
        jsr     fl_unlock
        lda     #$30
        txy
        sta     [fl_fp],y              ; in the sector, the chip's own byte
        inx
        cpx     #2
        bne     @chip
        ldy     #0
        jsr     fl_poll
        bcs     @erase_late
        ldy     #1
        jsr     fl_poll
        bcs     @erase_late
        A16
        lda     fl_cur
        clc
        adc     #SECTOR
        sta     fl_cur
        A8
        lda     fl_cur + 2
        adc     #0
        sta     fl_cur + 2
        jsr     fl_at
        jsr     fl_past
        bcc     @sector
        ; The program: each byte by its own chip, the offset's parity; $FF bytes are left as the erase left them.
        jsr     fl_start
@byte:  lda     [fl_sp]
        cmp     #$FF
        beq     @next
        pha
        lda     fl_cur
        and     #1
        tax
        jsr     fl_unlock
        lda     #$A0
        sta     f:WSLOT + CMD1,x
        pla
        sta     [fl_fp]
        ldy     #0
        jsr     fl_poll
        bcs     @prog_late
@next:  jsr     fl_next
        bcc     @byte
        lda     #0
        sta     f:NB_ROMCTL            ; the flash's writes off again
        ; Read back: every byte as the RAM has it.
        jsr     fl_start
@verify:
        lda     [fl_fp]
        cmp     [fl_sp]
        bne     @mismatch
        jsr     fl_next
        bcc     @verify
        lda     #FE_OK
        bra     @out
@erase_late:
        lda     #FE_ERASE
        bra     @out
@prog_late:
        lda     #FE_PROGRAM
        bra     @out
@mismatch:
        lda     #FE_VERIFY
@out:   pha
        lda     #0
        sta     f:NB_ROMCTL
        lda     #WSLOT_PAGE
        sta     f:NB_ROMPG2
        pla
        bit     fl_bios
        bmi     @bios
        rtl
@bios:  cmp     #FE_OK
        bne     :+
        jml     BIOS_COLD              ; the new BIOS, from its start
:       dec     fl_try
        beq     :+
        jmp     @again
:       ldx     #0                     ; the BIOS's pages are broken: say so on COM1, and stop
@say:   lda     f:s_dead,x
        beq     @stop
@thre:  lda     f:COM1 + UART_LSR
        and     #UART_LSR_THRE
        beq     @thre
        lda     f:s_dead,x
        sta     f:COM1 + UART_THR
        inx
        bra     @say
@stop:  stp

; fl_start: fl_cur at the write's start, fl_sp at the RAM's, and slot 2 showing the page.
fl_start:
        A16
        lda     fl_dst
        sta     fl_cur
        lda     fl_src
        sta     fl_sp
        A8
        lda     fl_dst + 2
        sta     fl_cur + 2
        lda     fl_src + 2
        sta     fl_sp + 2
        ; on into fl_at
; fl_at: slot 2 showing fl_cur's page, and fl_fp at fl_cur through it.
fl_at:  lda     fl_cur + 2
        sta     f:NB_ROMPG2            ; from the next cycle
        A16
        lda     fl_cur
        sta     fl_fp
        A8
        lda     #^WSLOT
        sta     fl_fp + 2
        rts

; fl_next: fl_cur and fl_sp on by one, fl_fp with them. Carry set once fl_cur reaches fl_end (fl_past).
fl_next:
        A16
        inc     fl_sp
        bne     :+
        A8
        inc     fl_sp + 2
        A16
:       inc     fl_cur
        A8
        bne     :+
        inc     fl_cur + 2             ; the next page
:       jsr     fl_at
        ; on into fl_past
; fl_past: carry set if fl_cur is at fl_end or past it.
fl_past:
        lda     fl_cur + 2
        cmp     fl_end + 2
        bne     :+
        A16
        lda     fl_cur
        cmp     fl_end
        A8
:       rts

; fl_unlock: the unlock pair to chip X (0 even, 1 odd), in the page slot 2 shows.
fl_unlock:
        lda     #$AA
        sta     f:WSLOT + CMD1,x
        lda     #$55
        sta     f:WSLOT + CMD2,x
        rts

; fl_poll: [fl_fp],y read until two reads in a row agree (the toggle bit still): the chip is done. Carry set if
; TIMEOUT ms pass first. X and Y kept.
fl_poll:
        lda     f:NB_MS0               ; (MS0 latches MS1)
        sta     fl_t
        lda     f:NB_MS1
        sta     fl_t + 1
@read:  lda     [fl_fp],y
        cmp     [fl_fp],y
        beq     @done
        lda     f:NB_MS0
        sta     fl_ms
        lda     f:NB_MS1
        sta     fl_ms + 1
        A16
        lda     fl_ms
        sec
        sbc     fl_t
        cmp     #TIMEOUT
        A8
        bcc     @read
        rts
@done:  clc
        rts

s_dead: .byte   $0D, $0A, "flash: the BIOS's write failed; the flash needs the bus spy or a programmer", $0D, $0A, 0
