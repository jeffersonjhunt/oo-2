; diag7.s: flash page 7, in slot 2 ($FE0000) while the diagnostics run: stages 7-14, the device protocol's tests,
; the screen, what the end puts back, and the flash's sums (hw/diag.md; diag.inc).
;
; Each stage is a JSL from page 6's run (diag6.s) and returns by RTL, A, X and Y 8 bits, D the diagnostics' direct
; page. A stage writes its tests' lines through page 6's library (dg_test, dg_pass_t, ...), and a card that isn't there
; (its ID byte not read twice alike) makes its tests SKIP.

        .include "diag.inc"

        .import font

; --- page 7's own direct page variables (the DGZP segment, after page 6's) ------------------------------------------
        .segment "DGZP": zeropage
st_ms:          .res    4              ; a timebase stamp (stamp, elapsed)
st_sub:         .res    2
pr_cls:         .res    1              ; the card's class, as its module says
pr_id:          .res    1              ;   and ID byte
pr_feat:        .res    1              ;   DP_FEATURES byte 0
pr_ok:          .res    1              ;   bit 7: READY came, so the commands' tests run
k_cyc:          .res    2              ; NB6: the cycles between two latches with no tick between
c11:            .res    4              ; NB7: the cycles of 11 ticks
sec1:           .res    1              ; NB5: SEC at the first change
ms1:            .res    4              ;   and the timebase then
nbsec:          .res    1              ; bit 7: NB5 saw SEC change, so NB6 and NB7 have their second
dms:            .res    2              ; NB6: the timebase's ms in a DS3231 second
mss1:           .res    2              ; NB6: MSS just after the change
tbmax:          .res    2              ; NB6: the largest TBSUB seen
a_ms:           .res    1              ; a pair of latches: the first's MS0 and TBSUB,
a_sub:          .res    2
b_ms:           .res    1              ;   the second's
b_sub:          .res    2
dmaok:          .res    1              ; bit 7: stage 8's copies work, so stages 9-12 may use DMA
sd_wide:        .res    1              ; DMA_WIDE if the SD card's word port works
save:           .res    8              ; COM2's registers, kept across SR3
cnt:            .res    2              ; a loop's count
keep_tc:        .res    1              ; bit 7: tc_of leaves the terminal count set (NB3)
sub1:           .res    2              ; NB5: TBSUB at the first change (after ms1)
sub2:           .res    2              ;   and at the second
snd_ok:         .res    1              ; bit 7: stage 10 found the sound card up, so stage 14 may play its tones
md_case:        .res    1              ; NB10: the case, from 0
md_nb:          .res    1              ;   its width's bytes, 2, 4 or 8
md_at:          .res    1              ;   a failure's byte, from NB_MDP

; --- the page's header -----------------------------------------------------------------------------------------------
        .segment "DIAG7"
dg7_head:
        .byte   "OO2DIAG7", DG_MAJOR, DG_MINOR, BIOS_MAJOR, BIOS_MINOR, 0, 0, 0, 0

        .a8
        .i8

; A test's failure with a detail line: FAIL, then the string.
.macro FAILS str
        jsl     dg_fail_t
        DPUTS   .concat("      ", str)
        jsl     dg_crlf
.endmacro
; A test's skip, with its reason.
.macro SKIPS str
        jsl     dg_skip_t
        DPUTS   .concat("      ", str)
        jsl     dg_crlf
.endmacro
; A test's failure with a detail line: FAIL, then the string and A as two hex digits.
.macro FAILH str
        pha
        jsl     dg_fail_t
        DPUTS   .concat("      ", str)
        pla
        jsl     dg_hex
        jsl     dg_crlf
.endmacro
; A detail line: the string, then A as two hex digits, then the line's end.
.macro DETAILH str
        pha
        DPUTS   .concat("      ", str)
        pla
        jsl     dg_hex
        jsl     dg_crlf
.endmacro

; --- time ------------------------------------------------------------------------------------------------------------
; stamp: the timebase now, kept (st_ms, st_sub). elapsed: the native cycles since, at the timebase's nominal rate:
; ms x 10,227 3/11 + the change in TBSUB, into dg_v (32 bits). A real time, as the DS3231's crystal and OSC keep it.
stamp:  jsl     dg_ms_now
; restamp: the timebase last read (dg_ms_now's, as elapsed leaves it), kept as the stamp.
restamp:
        ldx     #5
:       lda     dg_ms,x                ; dg_ms then dg_sub, together
        sta     st_ms,x
        dex
        bpl     :-
        rts
        .assert dg_sub = dg_ms + 4 && st_sub = st_ms + 4, error, "stamp copies the ms and TBSUB together"

elapsed:
        jsl     dg_ms_now
        A16
        lda     dg_ms
        sec
        sbc     st_ms                  ; the ms between (16 bits: a stage times less than a minute)
        sta     dg_w
        jsr     mul_cyc                ; x 10,227 into dg_v
        lda     dg_w                   ; + ms x 3 / 11
        asl     a
        clc
        adc     dg_w
        ldx     #0
:       cmp     #11
        bcc     :+
        sbc     #11
        inx
        bra     :-
:       txa
        and     #$00FF
        jsr     add_v
        lda     dg_sub                 ; + TBSUB's change (it may be less now: signed)
        sec
        sbc     st_sub
        jsr     add_v_signed
        A8
        rts

; dg_v = A (16 bits) x DG_CYC_MS. A16 in and out.
        .a16
mul_cyc:
        sta     dg_t
        stz     dg_v
        stz     dg_v + 2
        lda     #DG_CYC_MS
        sta     dg_u
        stz     dg_u + 2
        ldx     #16
@bit:   lsr     dg_t
        bcc     @next
        lda     dg_v
        clc
        adc     dg_u
        sta     dg_v
        lda     dg_v + 2
        adc     dg_u + 2
        sta     dg_v + 2
@next:  asl     dg_u
        rol     dg_u + 2
        dex
        bne     @bit
        rts
; dg_v += A (16 bits, unsigned); add_v_signed: A as a signed 16-bit number.
add_v:  clc
        adc     dg_v
        sta     dg_v
        bcc     :+
        inc     dg_v + 2
:       rts
add_v_signed:
        cmp     #$8000
        bcc     add_v
        clc
        adc     dg_v
        sta     dg_v
        bcs     :+
        dec     dg_v + 2
:       rts
        .a8

; in_range: carry clear if dg_v is within dg_u (32 bits) +/- dg_t (16 bits); else set.
in_range:
        A16
        lda     dg_v
        sec
        sbc     dg_u
        sta     dg_w
        lda     dg_v + 2
        sbc     dg_u + 2
        bpl     :+
        eor     #$FFFF                 ; negative: its magnitude (one's complement, near enough for a limit)
        pha
        lda     dg_w
        eor     #$FFFF
        sta     dg_w
        pla
:       bne     @out                   ; 65,536 or more away
        lda     dg_w
        cmp     dg_t
        bcs     @out
        A8
        clc
        rts
@out:   A8
        sec
        rts

; Set dg_u to a 32-bit constant, dg_t to a 16-bit one.
.macro LIMIT value, tol
        A16
        lda     #.loword(value)
        sta     dg_u
        lda     #.hiword(value)
        sta     dg_u + 2
        lda     #tol
        sta     dg_t
        A8
.endmacro

; print_v: dg_v in decimal (used up).
print_v = dg_dec

; dg_v from dg_w (16 bits).
v16:    A16
        lda     dg_w
        sta     dg_v
        stz     dg_v + 2
        A8
        rts

; --- buffers ---------------------------------------------------------------------------------------------------------
; pattern: the 4 KB at DG_BUF, byte i = i's low byte XOR its high byte XOR $5A XOR seed (dg_n).
pattern:
        AXY16
        ldx     #0
:       txa
        xba
        sta     dg_t
        txa
        eor     dg_t
        eor     #$5A5A
        eor     dg_n
        A8
        sta     f:DG_BUF,x
        A16
        inx
        cpx     #$1000
        bne     :-
        AXY8
        rts

; compare: dg_xlen bytes at [dg_p] and [dg_q] (dg_xlen 0: 65,536). Carry set at the first that differs, the address
; (dg_q's side) in dg_faddr, dg_q's byte in dg_fread and dg_p's in dg_fwrote.
compare:
        AXY16
        ldy     #0
@next:  A8
        lda     [dg_p],y
        cmp     [dg_q],y
        bne     @bad
        A16
        iny
        cpy     dg_xlen
        bne     @next
        AXY8
        clc
        rts
        .a8
@bad:   sta     dg_fwrote
        lda     [dg_q],y
        sta     dg_fread
        A16
        tya
        clc
        adc     dg_q
        sta     dg_faddr
        A8
        lda     dg_q + 2
        adc     #0
        sta     dg_faddr + 2
        AXY8
        sec
        rts

; crc32: the CRC-32 (the standard one: reflected, $EDB88320, from and to $FFFFFFFF) of the 4 KB at DG_BUF, in dg_crc.
crc32:  AXY16
        lda     #$FFFF
        sta     dg_crc
        sta     dg_crc + 2
        ldx     #0
@byte:  lda     f:DG_BUF,x
        and     #$00FF
        eor     dg_crc
        sta     dg_crc
        ldy     #8
@bit:   lsr     dg_crc + 2
        ror     dg_crc
        bcc     :+
        lda     dg_crc + 2
        eor     #$EDB8
        sta     dg_crc + 2
        lda     dg_crc
        eor     #$8320
        sta     dg_crc
:       dey
        bne     @bit
        inx
        cpx     #$1000
        bne     @byte
        lda     dg_crc
        eor     #$FFFF
        sta     dg_crc
        lda     dg_crc + 2
        eor     #$FFFF
        sta     dg_crc + 2
        AXY8
        rts

; --- DMA, as the stages use it ---------------------------------------------------------------------------------------
; copy3: channel 3 memory to memory: dg_p to dg_q, dg_xlen bytes (0: 65,536), MODE A (M2M and DEC or HOLD), CARD X
; (DMA_NONE, or with DMA_WIDE), ASPACE and DSPACE Y. Carry set if no terminal count came within 1 s (the channel then
; aborted, COUNT left in dg_w).
copy3:  pha
        tya
        sta     f:DMA_ASPACE + DMA_B3
        sta     f:DMA_DSPACE + DMA_B3
        pla
; copy3_nosp: the same, ASPACE and DSPACE as they are.
copy3_nosp:
        sta     f:DMA_MODE + DMA_B3
        txa
        sta     f:DMA_CARD + DMA_B3
        ldx     #2
:       lda     dg_p,x
        sta     f:DMA_ADDR + DMA_B3,x
        lda     dg_q,x
        sta     f:DMA_DEST + DMA_B3,x
        dex
        bpl     :-
        lda     dg_xlen
        sta     f:DMA_COUNT + DMA_B3
        lda     dg_xlen + 1
        sta     f:DMA_COUNT + DMA_B3 + 1
        lda     #DMA_CH3
        sta     f:DMA_STATUS
        lda     #DMA_GO
        sta     f:DMA_CTRL + DMA_B3
        ; fall into tc_wait
; tc_wait: channel 3's terminal count, or carry set after 1 s.
tc_wait:
        lda     #DMA_CH3
; tc_of: channel A's (a bit) terminal count, or carry set after 1 s, the channel aborted and its COUNT in dg_w.
tc_of:  sta     dg_ch
        jsl     ms_start
@wait:  lda     f:DMA_STATUS
        and     dg_ch
        bne     @tc
        jsl     ms_late
        bcc     @wait
        stz     keep_tc
        lda     dg_ch
        sta     f:DMA_ABORT
        ldx     #0                     ; the channel's number, for its COUNT
:       lsr     a
        bcs     :+
        inx
        bra     :-
:       txa
        asl     a
        asl     a
        asl     a
        asl     a
        tax
        lda     f:DMA_COUNT,x
        sta     dg_w
        lda     f:DMA_COUNT + 1,x
        sta     dg_w + 1
        sec
        rts
@tc:    bit     keep_tc
        bmi     :+
        sta     f:DMA_STATUS
:       stz     keep_tc
        clc
        rts

; --- the device protocol --------------------------------------------------------------------------------------------
; A command record, as cards.s writes them: the op, the arguments' length, the tag, no flags; the arguments follow.
.macro CMD op, tag, len
        .byte   op, len, tag, 0
.endmacro
; Send the record at `rec` and wait for its REPLY: carry clear with status 0.
.macro CALL rec
        SETP    dg_q, rec
        jsr     p_call
.endmacro

H_TEST          = $7D01                ; the handles the tests use, freed after
H_AP            = $7D02
H_PAL           = 1                    ; the screen's, as cards.s's
H_FONT          = 2
H_TEXT          = 3
TEXT_SIZE       = 80 * 30 * 2
PAL_SIZE        = 256 * 2
FONT_FLASH      = (FONT_PAGE << 16) | .loword(font)

; p_open: dg_blk at module dg_mod's block.
p_open: stz     dg_blk
        lda     dg_mod
        asl     a
        asl     a
        asl     a
        asl     a
        sta     dg_blk + 1
        lda     #^IO_BASE
        sta     dg_blk + 2
        rts

; p_reset: CTRL's RESET (the rings emptied) and the BIOS's view of them afresh.
p_reset:
        ldy     #DP_CTRL
        lda     #DP_CTRL_RESET
        sta     [dg_blk],y
        stz     dg_head
        stz     dg_head + 1
        stz     dg_tail
        stz     dg_tail + 1
        rts

; p_call: send the record at [dg_q], then its REPLY (DG_EV). Carry clear: a REPLY with status 0.
p_call: jsr     p_send
        jsr     p_event
        cmp     #DP_EV_REPLY
        bne     @no
        lda     f:DG_EV + DP_ER_STATUS
        bne     @no
        clc
        rts
@no:    sec
        rts

; p_send: the record at [dg_q] into the command ring at dg_head (a wrap marker first if it wouldn't fit), then
; DP_CMDHEAD, its high byte the doorbell. One command at a time, each reply waited for, so there is always room.
p_send: ldy     #DP_CR_LEN
        lda     [dg_q],y
        clc
        adc     #DP_CR_HDR + DP_ALIGN - 1
        and     #<(-DP_ALIGN)
        sta     dg_rec
        lda     #0
        rol     a
        sta     dg_rec + 1
        A16
        lda     dg_head
        clc
        adc     dg_rec
        cmp     #DP_CMD_SIZE + 1
        A8
        bcc     @fits
        jsr     ring_ptr
        lda     #DP_WRAP
        sta     [dg_p]
        stz     dg_head
        stz     dg_head + 1
@fits:  jsr     ring_ptr
        ldy     #DP_CR_LEN
        lda     [dg_q],y
        clc
        adc     #DP_CR_HDR
        tax
        ldy     #0
:       lda     [dg_q],y
        sta     [dg_p],y
        iny
        dex
        bne     :-
        A16
        lda     dg_head
        clc
        adc     dg_rec
        and     #DP_CMD_SIZE - 1
        sta     dg_head
        A8
        ldy     #DP_CMDHEAD
        lda     dg_head
        sta     [dg_blk],y
        iny
        lda     dg_head + 1
        sta     [dg_blk],y
        rts
ring_ptr:
        A16
        lda     dg_head
        clc
        adc     #DP_CMDRING
        adc     dg_blk
        sta     dg_p
        A8
        lda     dg_blk + 2
        sta     dg_p + 2
        rts

; p_event: the next event, whole, into DG_EV, DP_EVTTAIL moved past it. A its kind; 0 if none came within 1 s.
p_event:
        jsl     ms_start
@poll:  ldy     #DP_EVTHEAD
        lda     [dg_blk],y             ; the low byte latches the high
        cmp     dg_tail
        bne     @got
        iny
        lda     [dg_blk],y
        cmp     dg_tail + 1
        bne     @got
        jsl     ms_late
        bcc     @poll
        lda     #0
        sta     f:DG_EV
        rts
@got:   A16
        lda     dg_tail
        clc
        adc     #DP_EVTRING
        adc     dg_blk
        sta     dg_p
        A8
        lda     dg_blk + 2
        sta     dg_p + 2
        lda     [dg_p]
        cmp     #DP_WRAP
        bne     @rec
        stz     dg_tail
        stz     dg_tail + 1
        bra     @poll
@rec:   ldy     #DP_ER_LEN
        lda     [dg_p],y
        clc
        adc     #DP_ER_HDR + DP_ALIGN - 1
        and     #<(-DP_ALIGN)
        sta     dg_rec
        lda     #0
        rol     a
        sta     dg_rec + 1
        AXY16
        ldy     #0
:       lda     [dg_p],y               ; (16 bits a time: a record is 4-byte aligned)
        tyx
        sta     f:DG_EV,x
        iny
        iny
        cpy     dg_rec
        bcc     :-
        lda     dg_tail
        clc
        adc     dg_rec
        and     #DP_EVT_SIZE - 1
        sta     dg_tail
        AXY8
        ldy     #DP_EVTTAIL
        lda     dg_tail
        sta     [dg_blk],y
        iny
        lda     dg_tail + 1
        sta     [dg_blk],y
        lda     f:DG_EV + DP_ER_KIND
        rts

; p_xfer: a transfer opened by the last command, fed or drained by channel 4 (CARD the module, WIDE if the card's
; DP_DATA takes words): 4 KB from DG_BUF (A = DMA_DEMAND_OUT) or into DG_BUF2 (DMA_DEMAND_IN). Then the XFERDONE.
; Carry clear: the terminal count, and XFERDONE with status 0.
p_xfer: sta     f:DMA_MODE + DMA_B4
        ldx     #<DG_BUF
        ldy     #>DG_BUF
        cmp     #DMA_DEMAND_OUT
        beq     :+
        ldx     #<DG_BUF2
        ldy     #>DG_BUF2
:       txa
        sta     f:DMA_ADDR + DMA_B4
        tya
        sta     f:DMA_ADDR + DMA_B4 + 1
        lda     #^DG_BUF
        sta     f:DMA_ADDR + DMA_B4 + 2
        lda     #0
        sta     f:DMA_ASPACE + DMA_B4
        sta     f:DMA_COUNT + DMA_B4
        lda     #>$1000
        sta     f:DMA_COUNT + DMA_B4 + 1
        lda     pr_feat
        and     #DP_F_WIDE
        beq     :+
        lda     #DMA_WIDE
:       ora     dg_mod
        sta     f:DMA_CARD + DMA_B4
        lda     #DMA_CH4
        sta     f:DMA_STATUS
        lda     #DMA_ENABLE
        sta     f:DMA_CTRL + DMA_B4
        ldy     #DP_CTRL
        lda     #DP_CTRL_DRQ
        sta     [dg_blk],y
        lda     #DMA_CH4
        jsr     tc_of
        php
        ldy     #DP_CTRL
        lda     #0
        sta     [dg_blk],y
        lda     #DMA_NONE
        sta     f:DMA_CARD + DMA_B4
        plp
        bcs     @no
        jsr     p_event
        cmp     #DP_EV_XFERDONE
        bne     @no
        lda     f:DG_EV + DP_ER_STATUS
        bne     @no
        clc
        rts
@no:    sec
        rts

; p_reg: the protocol register at Y, in A.
p_reg:  lda     [dg_blk],y
        rts

; --- the protocol cards' common tests, P1-P6 (P7 is p_end) ---------------------------------------------------------
; proto: the card in module dg_mod, of class pr_cls, ID byte pr_id. Carry set if it isn't there (its tests then
; SKIP, the caller's line). pr_ok's bit 7: it came up, so its class's tests can go on.
proto:  stz     pr_ok
        jsr     p_open
        lda     dg_mod
        jsl     dg_probe
        bcs     :+
        rts                            ; carry clear... set below
:       sta     dg_t
        TEST    "P1 ID, DP_MAGIC, VERSION, CLASS, VENDOR"
        lda     dg_t
        cmp     pr_id
        beq     :+
        FAILH   "THE ID BYTE: $"
        jmp     @p1bad
:       ldy     #DP_MAGIC
        jsr     p_reg
        cmp     #<DP_MAGIC_V
        bne     @magic
        iny
        jsr     p_reg
        cmp     #>DP_MAGIC_V
        beq     :+
@magic: jsl     dg_fail_t
        DPUTS   "      DP_MAGIC $"
        ldy     #DP_MAGIC + 1
        jsr     p_reg
        jsl     dg_hex
        ldy     #DP_MAGIC
        jsr     p_reg
        jsl     dg_hex
        DPUTS   ", NOT A PROTOCOL CARD"
        jsl     dg_crlf
        clc
        rts
:       ldy     #DP_VERSION
        jsr     p_reg
        bne     :+
        FAILH   "DP_VERSION $"
        brl     @p1bad
:       ldy     #DP_CLASS
        jsr     p_reg
        cmp     pr_cls
        beq     :+
        FAILH   "DP_CLASS, NOT THE MODULE'S: $"
        bra     @p1bad
:       ldy     #DP_VENDOR
        jsr     p_reg
        cmp     #<DP_VENDOR_OO
        bne     :+
        iny
        jsr     p_reg
        cmp     #>DP_VENDOR_OO
        beq     @p1ok
:       FAILH   "DP_VENDOR $"
@p1bad: clc
        rts
@p1ok:  jsl     dg_pass_t
        ldy     #DP_FEATURES
        jsr     p_reg
        sta     pr_feat
        ; P2: READY within 1 s of CTRL's RESET; the firmware's slot.
        TEST    "P2 READY WITHIN 1 S OF THE RESET"
        jsr     p_reset
        jsl     ms_start
@rdy:   ldy     #DP_STATUS
        jsr     p_reg
        and     #DP_ST_READY
        bne     :+
        jsl     ms_late
        bcc     @rdy
        FAILS   "READY NEVER CAME"
        clc
        rts
:       jsl     dg_pass_t
        lda     #$80
        sta     pr_ok
        TEST    "P2 FIRMWARE, SLOT "
        ldy     #DP_FWSLOT
        jsr     p_reg
        pha
        and     #DP_FW_B
        clc
        adc     #'A'
        jsl     dg_putc
        DPUTS   ", VERSION "
        ldy     #DP_FWVER
        jsr     p_reg
        ora     #'0'
        jsl     dg_putc
        lda     #'.'
        jsl     dg_putc
        ldy     #DP_FWVER + 1
        jsr     p_reg
        jsl     dg_hex
        pla
        bpl     :+                     ; FELLBACK, bit 7
        jsl     dg_warn_t
        DPUTS   "      FELLBACK: THE IMAGE MARKED TO BOOT FAILED; THE OTHER RUNS"
        jsl     dg_crlf
        bra     @p3
:       jsl     dg_info_t
@p3:    ; P3: IDENTIFY, against the registers.
        TEST    "P3 IDENTIFY AGREES WITH THE REGISTERS"
        CALL    c_ident
        bcc     :+
        jmp     @nocmd
:       ldx     #0
@cmp3:  lda     f:ident_off,x          ; IDENTIFY's byte, the register's offset
        sta     dg_t
        lda     f:ident_reg,x
        tay
        jsr     p_reg
        sta     dg_fwrote
        phx
        ldx     dg_t
        lda     f:DG_EV + DP_ER_DATA,x
        plx
        sta     dg_fread
        cmp     dg_fwrote
        bne     @p3bad
        inx
        cpx     #IDENT_N
        bne     @cmp3
        jsl     dg_pass_t
        bra     @p4
@p3bad: jsl     dg_fail_t
        DPUTS   "      IDENTIFY +"
        lda     dg_t
        jsl     dg_hex
        DPUTS   " $"
        lda     dg_fread
        jsl     dg_hex
        DPUTS   ", THE REGISTER $"
        lda     dg_fwrote
        jsl     dg_hex
        jsl     dg_crlf
@p4:    ; P4: card memory: MEM_INFO, a handle, 4 KB written by DMA, its CHECKSUM, read back, freed.
        TEST    "P4 MEM_INFO: FREE "
        CALL    c_freeall
        bcc     :+
        jmp     @nocmd
:       CALL    c_meminfo
        bcc     :+
        jmp     @nocmd
:       ldx     #3
:       lda     f:DG_EV + DP_ER_DATA + 4,x
        sta     dg_v,x
        dex
        bpl     :-
        jsl     dg_dec
        DPUTS   " BYTES"
        jsl     dg_info_t
        TEST    "P4 4 KB BY DMA, ITS CRC-32, READ BACK"
        lda     dg_mod
        sta     dg_n
        sta     dg_n + 1
        jsr     pattern
        jsr     crc32
        CALL    c_alloc
        bcc     :+
        jmp     @nocmd
:       CALL    c_write
        bcc     :+
        jmp     @nocmd
:       lda     #DMA_DEMAND_OUT
        jsr     p_xfer
        bcc     :+
        FAILS   "MEM_WRITE'S TRANSFER DIDN'T END"
        brl     @p4free
:       CALL    c_sum
        bcc     :+
        jmp     @nocmd
:       ldx     #3
:       lda     f:DG_EV + DP_ER_DATA,x
        cmp     dg_crc,x
        beq     * + 5
        jmp     @crcbad
        dex
        bpl     :-
        lda     pr_feat
        and     #DP_F_READ
        bne     * + 5
        jmp     @p4ok
        CALL    c_read
        bcc     :+
        jmp     @nocmd
:       lda     #DMA_DEMAND_IN
        jsr     p_xfer
        bcc     :+
        FAILS   "MEM_READ'S TRANSFER DIDN'T END"
        brl     @p4free
:       SETP    dg_p, DG_BUF
        SETP    dg_q, DG_BUF2
        stz     dg_xlen
        lda     #>$1000
        sta     dg_xlen + 1
        jsr     compare
        bcs     * + 5
        jmp     @p4ok
        jsl     dg_fail_t
        DPUTS   "      READ BACK, AT"
        jsl     dg_memfail
        bra     @p4free
@crcbad:
        jsl     dg_fail_t
        DPUTS   "      CHECKSUM $"
        ldx     #3
:       lda     f:DG_EV + DP_ER_DATA,x
        jsl     dg_hex
        dex
        bpl     :-
        DPUTS   ", THE HOST'S $"
        ldx     #3
:       lda     dg_crc,x
        jsl     dg_hex
        dex
        bpl     :-
        jsl     dg_crlf
        bra     @p4free
@p4ok:  jsl     dg_pass_t
@p4free:
        CALL    c_free
        ; P5: SELFTEST, every part the card has.
        TEST    "P5 SELFTEST"
        lda     pr_feat
        and     #DP_F_SELFTEST
        bne     :+
        SKIPS   "THE CARD HAS NONE"
        brl     @p6
:       CALL    c_selftest
        bcc     :+
        jmp     @nocmd
:       lda     f:DG_EV + DP_ER_DATA + 4
        ora     f:DG_EV + DP_ER_DATA + 5
        ora     f:DG_EV + DP_ER_DATA + 6
        ora     f:DG_EV + DP_ER_DATA + 7
        bne     @p5bad
        lda     dg_cls                 ; sound's: every one of its four parts tested
        cmp     #DP_CLASS_SOUND
        bne     @p5ok
        lda     f:DG_EV + DP_ER_DATA
        and     #SOUND_PARTS
        cmp     #SOUND_PARTS
        beq     @p5ok
        FAILH   "SELFTEST TESTED ONLY THESE OF ITS FOUR PARTS: $"
        bra     @p6
@p5ok:  jsl     dg_pass_t
        bra     @p6
@p5bad: jsl     dg_fail_t
        jsr     st_parts
@p6:    ; P6: the event path: DP_IEN's EVT, a NOP's REPLY pulls the line (the poll's bit, IRQWHO the module); read,
        ; the line lets go.
        TEST    "P6 AN EVENT PULLS THE LINE; READ, IT LETS GO"
        ldy     #DP_IEN
        lda     #DP_IRQ_EVT
        sta     [dg_blk],y
        CALL    c_nopq
        jsr     p_send
        jsl     ms_start
@line:  jsr     poll_low
        bcs     :+
        jsl     ms_late
        bcc     @line
        ldy     #DP_IEN
        lda     #0
        sta     [dg_blk],y
        jsr     p_event                ; the REPLY, taken
        FAILS   "THE LINE NEVER CAME"
        brl     @p6end
:       lda     f:NB_IRQWHO
        sta     dg_t
        and     #$8F
        cmp     dg_mod
        beq     :+
        ldy     #DP_IEN
        lda     #0
        sta     [dg_blk],y
        jsr     p_event
        lda     dg_t
        FAILH   "IRQWHO, NOT THE MODULE: $"
        bra     @p6end
:       jsr     p_event
        jsr     poll_low
        ldy     #DP_IEN
        lda     #0
        sta     [dg_blk],y
        bcc     :+
        FAILS   "THE LINE STAYED LOW, THE EVENT READ"
        bra     @p6end
:       jsl     dg_pass_t
@p6end: clc
        rts
@nocmd: jsl     dg_fail_t
        DPUTS   "      A COMMAND FAILED: EVENT $"
        lda     f:DG_EV + DP_ER_KIND
        jsl     dg_hex
        DPUTS   ", STATUS $"
        lda     f:DG_EV + DP_ER_STATUS
        jsl     dg_hex
        jsl     dg_crlf
        clc
        rts

; poll_low: carry set if module dg_mod's bit in the interrupt poll is low (it interrupts).
poll_low:
        lda     dg_mod
        and     #7
        tax
        lda     f:bits7,x
        ldx     dg_mod
        cpx     #8
        bcs     :+
        and     f:NB_IRQL
        bra     :++
:       and     f:NB_IRQH
:       cmp     #1                     ; 0: low, carry clear... so invert
        rol     a
        eor     #1
        lsr     a
        rts
bits7:  .byte   $01, $02, $04, $08, $10, $20, $40, $80

; st_parts: SELFTEST's failed parts, a line each by name where the class has one (video's three, sound's four).
st_parts:
        lda     f:DG_EV + DP_ER_DATA + 4
        sta     dg_t
        ldx     #0
@bit:   lsr     dg_t
        bcc     @next
        DPUTS   "      PART "
        stx     dg_u                   ; the part's number, and its name's index in parts (video's 0-2, sound's 3-6)
        lda     dg_cls
        cmp     #DP_CLASS_VIDEO
        bne     :+
        cpx     #3
        bcs     @num
        bra     @name
:       cmp     #DP_CLASS_SOUND
        bne     @num
        cpx     #4
        bcs     @num
        txa
        clc
        adc     #3
        sta     dg_u
@name:  phx
        lda     dg_u
        asl     a
        tax
        lda     f:parts,x
        sta     ptr
        lda     f:parts + 1,x
        sta     ptr + 1
        lda     #^parts
        sta     ptr + 2
        jsl     dg_puts
        plx
        bra     @fail
@num:   txa
        jsl     dg_hex
@fail:  DPUTS   ": FAILED"
        jsl     dg_crlf
@next:  inx
        cpx     #8
        JNE     @bit
        lda     f:DG_EV + DP_ER_DATA + 5
        ora     f:DG_EV + DP_ER_DATA + 6
        ora     f:DG_EV + DP_ER_DATA + 7
        beq     :+
        DPUTS   "      AND PARTS PAST 7"
        jsl     dg_crlf
:       rts
parts:      .word   .loword(vp0), .loword(vp1), .loword(vp2)
            .word   .loword(sp0), .loword(sp1), .loword(sp2), .loword(sp3)
vp0:        .byte   "VIDEO_T_MEMORY (CARD MEMORY)", 0
vp1:        .byte   "VIDEO_T_LINES (THE LINE BUFFERS, THE PALETTE)", 0
vp2:        .byte   "VIDEO_T_DRAW (THE DRAW ENGINE)", 0
sp0:        .byte   "SOUND_T_STORE (THE STORE, 8 MB)", 0
sp1:        .byte   "SOUND_T_WAVE (THE ES5503'S WAVE RAM)", 0
sp2:        .byte   "SOUND_T_SIDS (THE SIDS)", 0
sp3:        .byte   "SOUND_T_CODEC (THE CODEC'S LOOP)", 0
SOUND_PARTS = SOUND_T_STORE | SOUND_T_WAVE | SOUND_T_SIDS | SOUND_T_CODEC

; p_end: P7: FREEALL, then CTRL's RESET, so the boot finds the card as a power-on leaves it.
p_end:  TEST    "P7 FREEALL AND RESET"
        CALL    c_freeall
        php
        jsr     p_reset
        plp
        bcc     :+
        FAILS   "FREEALL FAILED"
        rts
:       jsl     dg_pass_t
        rts

; IDENTIFY's bytes and the registers they should agree with: the vendor, the device, the class, MEMSIZE, features.
ident_off:  .byte   0, 1, 2, 3, 4, 16, 17, 20, 21, 22, 23, 24, 25, 26, 27
ident_reg:  .byte   DP_VENDOR, DP_VENDOR + 1, DP_DEVICE, DP_DEVICE + 1, DP_CLASS, DP_MEMSIZE, DP_MEMSIZE + 1
            .byte   DP_FEATURES, DP_FEATURES + 1, DP_FEATURES + 2, DP_FEATURES + 3, DP_FEATURES + 4
            .byte   DP_FEATURES + 5, DP_FEATURES + 6, DP_FEATURES + 7
IDENT_N = * - ident_reg

c_ident:    CMD     DP_IDENTIFY, $D1, 0
c_freeall:  CMD     DP_FREEALL, $D2, 0
c_meminfo:  CMD     DP_MEM_INFO, $D3, 0
c_alloc:    CMD     DP_MEM_ALLOC, $D4, 8
            .word   H_TEST
            .dword  $1000
            .byte   0, 0
c_write:    CMD     DP_MEM_WRITE, $D5, 10
            .word   H_TEST
            .dword  0, $1000
c_sum:      CMD     DP_CHECKSUM, $D6, 10
            .word   H_TEST
            .dword  0, $1000
c_read:     CMD     DP_MEM_READ, $D7, 10
            .word   H_TEST
            .dword  0, $1000
c_free:     CMD     DP_MEM_FREE, $D8, 2
            .word   H_TEST
c_selftest: CMD     DP_SELFTEST, $D9, 4
            .dword  $FFFFFFFF
c_nopq:     CMD     DP_NOP, $DA, 0
c_apalloc:  CMD     DP_MEM_ALLOC, $DB, 8
            .word   H_AP
            .dword  $1000
            .byte   DP_MA_MAPPABLE, 0
c_aphost:   CMD     DP_MEM_HOST, $DC, 2
            .word   H_AP
c_apsum:    CMD     DP_CHECKSUM, $DD, 10
            .word   H_AP
            .dword  0, $1000
c_apfree:   CMD     DP_MEM_FREE, $DE, 2
            .word   H_AP
c_pal:      CMD     DP_MEM_ALLOC, $E1, 8
            .word   H_PAL
            .dword  PAL_SIZE
            .byte   DP_MA_MAPPABLE | DP_MA_CLEAR, 0
c_palhost:  CMD     DP_MEM_HOST, $E2, 2
            .word   H_PAL
c_font:     CMD     DP_MEM_ALLOC, $E3, 8
            .word   H_FONT
            .dword  FONT_SIZE
            .byte   0, 0
c_fontw:    CMD     DP_MEM_WRITE, $E4, 10
            .word   H_FONT
            .dword  0, FONT_SIZE
c_text:     CMD     DP_MEM_ALLOC, $E5, 8
            .word   H_TEXT
            .dword  TEXT_SIZE
            .byte   DP_MA_MAPPABLE, 0
c_texthost: CMD     DP_MEM_HOST, $E6, 2
            .word   H_TEXT

; --- stages 9, 10 and 11: the protocol cards -------------------------------------------------------------------------
dg_stage9:
        lda     #9
        jsl     dg_stage_begin
        lda     #9
        sta     dg_mod
        lda     #DP_CLASS_VIDEO
        sta     pr_cls
        sta     dg_cls
        lda     #VIDEO_ID_V3
        sta     pr_id
        stz     dg_scr                 ; the screen is the card's again until it is brought back up
        stz     scr_on
        jsr     card_present
        bcs     :+
        jml     dg_stage_end
:       jsr     proto
        bit     pr_ok
        bpl     @end
        jsr     video_tests
        jsr     p_end
        jsr     screen_up
        jml     dg_stage_end
@end:   jsr     p_reset
        jml     dg_stage_end

dg_stage10:
        lda     #10
        jsl     dg_stage_begin
        stz     snd_ok
        lda     #10
        sta     dg_mod
        lda     #DP_CLASS_SOUND
        sta     pr_cls
        sta     dg_cls
        lda     #SOUND_ID_V3
        sta     pr_id
        jsr     card_present
        bcs     :+
        jml     dg_stage_end
:       jsr     proto                  ; P1-P6, P5 the four parts by name
        bit     pr_ok
        bpl     :+
        lda     #$80
        sta     snd_ok
        jsr     sound_tests
        jsr     p_end
        jml     dg_stage_end
:       jsr     p_reset
        jml     dg_stage_end
dg_stage11:
        lda     #11
        jsl     dg_stage_begin
        lda     #5
        sta     dg_mod
        lda     #DP_CLASS_MATH
        sta     pr_cls
        sta     dg_cls
        lda     #OOAP_ID_V1
        sta     pr_id
generic:
        jsr     card_present
        bcs     :+
        jml     dg_stage_end
:       jsr     proto
        bit     pr_ok
        bpl     :+
        TEST    "THE CLASS'S OWN TESTS"
        SKIPS   "NOT YET WRITTEN (HW/DIAG.MD, WHAT IS LEFT)"
        jsr     p_end
        jml     dg_stage_end
:       jsr     p_reset
        jml     dg_stage_end

; card_present: carry set if module dg_mod answers (its ID byte read twice alike); else its line SKIPs, the two
; readings shown when they disagreed (a floating bus).
card_present:
        lda     dg_mod
        jsl     dg_probe
        bcc     :+
        rts
:       TEST    "THE CARD"
        SKIPS   "NOT THERE: ITS ID BYTE ISN'T READ TWICE ALIKE"
        clc
        rts

; --- sound's own tests --------------------------------------------------------------------------------------------
; S1: a short stream's rate. S_MS of 48 kHz 16-bit mono silence (S_BYTES, from stage 8's RAM, zeroed) by STREAM_OPEN,
; STREAM_DATA (fed by DMA channel 4, WIDE) and STREAM_END, which starts it: the card plays it on the codec's clock,
; and its STREAM_ENDED comes when the last frame has played. The native cycles from STREAM_END's REPLY to it, by the
; timebase, against S_MS's at HZ, within S_TOL; and its frames all played. A codec whose clock is wrong plays it
; early or late by as much (25% fast: about 160 ms).
S_MS            = 200                              ; the stream's length, ms
S_RATE          = 48000                            ; its rate (the codec's), mono, 16-bit
S_FRAMES        = S_RATE * S_MS / 1000             ; 9,600
S_BYTES         = S_FRAMES * 2                     ; 19,200
S_CYC           = (HZ * S_MS + 500) / 1000         ; 2,045,454 native cycles
S_TOL           = (HZ + 100) / 200                 ; 5 ms: 51,136 cycles (2.5%), past the card's start and its event
H_STREAM        = $7D03
        .assert S_BYTES < $10000, error, "S1's stream is one DMA run"
        .assert S_TOL < $10000, error, "in_range's tolerance is 16 bits"

sound_tests:
        TEST    "S1 A STREAM: 200 MS AT 48 KHZ, AGAINST THE TIMEBASE"
        AXY16                          ; its data: silence
        lda     #0
        ldx     #S_BYTES - 2
:       sta     f:DG_DMA_A,x
        dex
        dex
        bpl     :-
        AXY8
        SETP    dg_q, c_sopen
        jsr     p_reply
        JCS     @cmd
        SETP    dg_q, c_sdata
        jsr     p_reply
        JCS     @cmd
        jsr     s_xfer
        bcc     :+
        FAILS   "STREAM_DATA'S TRANSFER DIDN'T END"
        brl     @close
:       SETP    dg_q, c_send
        jsr     p_reply
        JCS     @cmd
        jsr     stamp                  ; it plays from here
        lda     #SOUND_EV_STREAM_ENDED
        jsr     p_until
        bcc     :+
        FAILS   "NO STREAM_ENDED"
        brl     @close
:       jsr     elapsed
        lda     f:DG_EV + DP_ER_DATA + 2 ; its frames played: all of them
        cmp     #<S_FRAMES
        JNE     @frames
        lda     f:DG_EV + DP_ER_DATA + 3
        cmp     #>S_FRAMES
        bne     @frames
        LIMIT   S_CYC, S_TOL
        jsr     in_range
        bcc     :+
        jsl     dg_fail_t
        DPUTS   "      IT TOOK "
        jsl     dg_dec
        DPUTS   " CYCLES (THE CODEC'S CLOCK)"
        jsl     dg_crlf
        bra     @close
:       jsl     dg_pass_t
        bra     @close
@frames:
        FAILS   "NOT EVERY FRAME PLAYED"
        bra     @close
@cmd:   FAILS   "A COMMAND FAILED"
@close: SETP    dg_q, c_sclose
        jsr     p_reply
        rts

; s_xfer: the open transfer (STREAM_DATA's) fed S_BYTES from DG_DMA_A by channel 4 (WIDE where the card takes words),
; then its XFERDONE (NEEDs passed over). Carry clear: the terminal count, and XFERDONE with status 0.
s_xfer: lda     #<DG_DMA_A
        sta     f:DMA_ADDR + DMA_B4
        lda     #>DG_DMA_A
        sta     f:DMA_ADDR + DMA_B4 + 1
        lda     #^DG_DMA_A
        sta     f:DMA_ADDR + DMA_B4 + 2
        lda     #0
        sta     f:DMA_ASPACE + DMA_B4
        lda     #<S_BYTES
        sta     f:DMA_COUNT + DMA_B4
        lda     #>S_BYTES
        sta     f:DMA_COUNT + DMA_B4 + 1
        lda     #DMA_DEMAND_OUT
        sta     f:DMA_MODE + DMA_B4
        lda     pr_feat
        and     #DP_F_WIDE
        beq     :+
        lda     #DMA_WIDE
:       ora     dg_mod
        sta     f:DMA_CARD + DMA_B4
        lda     #DMA_CH4
        sta     f:DMA_STATUS
        lda     #DMA_ENABLE
        sta     f:DMA_CTRL + DMA_B4
        ldy     #DP_CTRL
        lda     #DP_CTRL_DRQ
        sta     [dg_blk],y
        lda     #DMA_CH4
        jsr     tc_of
        php
        ldy     #DP_CTRL
        lda     #0
        sta     [dg_blk],y
        lda     #DMA_NONE
        sta     f:DMA_CARD + DMA_B4
        plp
        bcs     :+
        lda     #DP_EV_XFERDONE
        jmp     p_until
:       rts

; p_reply: send the record at [dg_q], then wait for its REPLY, the class's events (a stream's NEED) passed over.
; Carry clear: the REPLY, status 0. p_until: the same wait for an event of kind A, without the send.
p_reply:
        jsr     p_send
        lda     #DP_EV_REPLY
p_until:
        sta     dg_w
:       jsr     p_event
        beq     @none                  ; none within 1 s
        cmp     dg_w
        bne     :-
        lda     f:DG_EV + DP_ER_STATUS
        cmp     #1                     ; carry set: a status not 0
        rts
@none:  sec
        rts

c_sopen:    CMD     SOUND_STREAM_OPEN, $C1, 15
            .word   H_STREAM
            .byte   0                  ; raw PCM
            .word   S_RATE
            .byte   $02                ; 16-bit, mono
            .dword  $10000             ; the ring: 64 KB
            .faraddr 0                 ; the chunk: the default, 32 KB
            .word   0                  ; the prebuffer: the default (STREAM_END starts it sooner)
c_sdata:    CMD     SOUND_STREAM_DATA, $C2, 6
            .word   H_STREAM
            .dword  S_BYTES
c_send:     CMD     SOUND_STREAM_END, $C3, 2
            .word   H_STREAM
c_sclose:   CMD     SOUND_STREAM_CLOSE, $C4, 2
            .word   H_STREAM

; --- video's own tests --------------------------------------------------------------------------------------------
; V1: the aperture: a mappable handle given an address by MEM_HOST, 4 KB written and read back through it, and its
; CHECKSUM against the host's. V2: the frame and the line by VIDEO_STATUS's VBLANK and VIDEO_LINE, timed.
VIDEO_FRAME_CYC = (HZ * 800 * 525 + 12587500) / 25175000   ; 800 dots x 525 lines at 25.175 MHz: 170,620
VIDEO_BLANK_CYC = (HZ * 800 * 45 + 12587500) / 25175000    ; VBLANK's 45 lines, 480 to the frame's end: 14,624

video_tests:
        TEST    "V1 THE APERTURE: 4 KB WRITTEN, READ BACK, CHECKSUM"
        CALL    c_apalloc
        bcc     :+
        jmp     @vcmd
:       CALL    c_aphost
        bcc     :+
        jmp     @vcmd
:       lda     f:DG_EV + DP_ER_DATA
        sta     dg_q
        lda     f:DG_EV + DP_ER_DATA + 1
        sta     dg_q + 1
        lda     f:DG_EV + DP_ER_DATA + 2
        sta     dg_q + 2
        lda     #$A5
        sta     dg_n
        sta     dg_n + 1
        jsr     pattern
        jsr     crc32
        AXY16
        ldy     #0
:       tyx
        lda     f:DG_BUF,x
        sta     [dg_q],y
        iny
        iny
        cpy     #$1000
        bne     :-
        AXY8
        SETP    dg_p, DG_BUF
        stz     dg_xlen
        lda     #>$1000
        sta     dg_xlen + 1
        jsr     compare
        bcc     :+
        jsl     dg_fail_t
        jsl     dg_memfail
        bra     @free
:       CALL    c_apsum
        bcc     :+
        jmp     @vcmd
:       ldx     #3
:       lda     f:DG_EV + DP_ER_DATA,x
        cmp     dg_crc,x
        bne     :+
        dex
        bpl     :-
        jsl     dg_pass_t
        bra     @free
:       FAILS   "THE CARD'S CHECKSUM ISN'T WHAT WAS WRITTEN"
@free:  CALL    c_apfree
        ; V2: two vertical blanks' starts apart, and the blank's 45 lines to the next frame's line 0.
        TEST    "V2 THE FRAME: 16.683 MS; THE BLANK: 45 LINES"
        jsr     vb_edge
        bcc     * + 5
        jmp     @vlate
        jsr     stamp
        jsr     vb_edge
        bcc     * + 5
        jmp     @vlate
        jsr     elapsed
        LIMIT   VIDEO_FRAME_CYC, VIDEO_FRAME_CYC / 200
        jsr     in_range
        bcc     :+
        jsl     dg_fail_t
        DPUTS   "      THE FRAME: "
        jsl     dg_dec
        DPUTS   " CYCLES"
        jsl     dg_crlf
        rts
:       jsr     restamp                ; the blank's start: the second edge, elapsed's reading of it
        jsl     ms_start
:       ldy     #<(VIDEO_LINE - VIDEO)
        lda     [dg_blk],y
        iny
        ora     [dg_blk],y
        beq     :+
        jsl     ms_late
        bcc     :-
        brl     @vlate
:       jsr     elapsed
        LIMIT   VIDEO_BLANK_CYC, VIDEO_BLANK_CYC / 50
        jsr     in_range
        bcc     :+
        jsl     dg_fail_t
        DPUTS   "      THE BLANK: "
        jsl     dg_dec
        DPUTS   " CYCLES"
        jsl     dg_crlf
        rts
:       jsl     dg_pass_t
        rts
@vlate: FAILS   "VBLANK NEVER CAME"
        rts
@vcmd:  FAILS   "A COMMAND FAILED"
        rts

; vb_edge: wait for VIDEO_STATUS's VBLANK to rise (out of it, then into it). Carry set after 1 s.
vb_edge:
        jsl     ms_start
@out:   ldy     #<(VIDEO_STATUS - VIDEO)
        lda     [dg_blk],y
        bpl     @in
        jsl     ms_late
        bcc     @out
        rts
@in:    ldy     #<(VIDEO_STATUS - VIDEO)
        lda     [dg_blk],y
        bmi     @done
        jsl     ms_late
        bcc     @in
        rts
@done:  clc
        rts

; screen_up: the console's screen, as cards.s's video_init makes it (its palette, the font by DMA from its flash page,
; the text layer's cells through the aperture), then the form drawn. Nothing if a step fails: the report is on COM1.
screen_up:
        CALL    c_pal
        JCS     @no
        CALL    c_palhost
        JCS     @no
        jsr     ev_ptr
        ldy     #0
:       tyx
        lda     f:palette,x
        sta     [dg_q],y
        iny
        cpy     #PALETTE_BYTES
        bne     :-
        CALL    c_font
        bcc     * + 5
        jmp     @no
        CALL    c_fontw
        bcc     * + 5
        jmp     @no
        lda     #<FONT_FLASH           ; channel 1 from the font's flash page into the card
        sta     f:DMA_ADDR + DMA_B1
        lda     #>FONT_FLASH
        sta     f:DMA_ADDR + DMA_B1 + 1
        lda     #^FONT_FLASH
        sta     f:DMA_ADDR + DMA_B1 + 2
        lda     #DMA_SP_FLASH
        sta     f:DMA_ASPACE + DMA_B1
        lda     #<FONT_SIZE
        sta     f:DMA_COUNT + DMA_B1
        lda     #>FONT_SIZE
        sta     f:DMA_COUNT + DMA_B1 + 1
        lda     #DMA_MOD_VIDEO | DMA_WIDE
        sta     f:DMA_CARD + DMA_B1
        lda     #DMA_DEMAND_OUT
        sta     f:DMA_MODE + DMA_B1
        lda     #DMA_ENABLE
        sta     f:DMA_CTRL + DMA_B1
        ldy     #DP_CTRL
        lda     #DP_CTRL_DRQ
        sta     [dg_blk],y
        lda     #DMA_CH1
        jsr     tc_of
        php
        ldy     #DP_CTRL
        lda     #0
        sta     [dg_blk],y
        sta     f:DMA_ASPACE + DMA_B1
        plp
        bcs     @no
        jsr     p_event
        cmp     #DP_EV_XFERDONE
        bne     @no
        CALL    c_text
        bcs     @no
        CALL    c_texthost
        bcs     @no
        jsr     ev_ptr
        ldx     #2
:       lda     dg_q,x
        sta     scr_cells,x
        lda     dg_blk,x
        sta     vblk,x
        dex
        bpl     :-
        stz     scr_top
        jsl     scr_clear
        ldx     #0
:       lda     f:regs,x
        tay
        lda     f:regs + 1,x
        sta     [dg_blk],y
        inx
        inx
        cpx     #REGS_SIZE
        bne     :-
        lda     #$80
        sta     scr_on
        sta     dg_scr
        jsl     dg_screen_redraw
@no:    rts

; dg_q from the last REPLY's +0-2 (MEM_HOST's aperture address).
ev_ptr: ldx     #2
:       lda     f:DG_EV + DP_ER_DATA,x
        sta     dg_q,x
        dex
        bpl     :-
        rts

regs:       .byte   VIDEO_PAL - VIDEO, <H_PAL, VIDEO_PAL - VIDEO + 1, >H_PAL
            .byte   VIDEO_BORDER - VIDEO, 0
            .byte   VIDEO_L0_CONFIG - VIDEO, VIDEO_TEXT80
            .byte   VIDEO_L0_MAP - VIDEO, <H_TEXT, VIDEO_L0_MAP - VIDEO + 1, >H_TEXT
            .byte   VIDEO_L0_TILE - VIDEO, <H_FONT, VIDEO_L0_TILE - VIDEO + 1, >H_FONT
            .byte   VIDEO_L0_HSCROLL - VIDEO, 0, VIDEO_L0_HSCROLL - VIDEO + 1, 0
            .byte   VIDEO_L0_VSCROLL - VIDEO, 0, VIDEO_L0_VSCROLL - VIDEO + 1, 0
            .byte   VIDEO_L0_PALOFS - VIDEO, 0
            .byte   VIDEO_CTRL - VIDEO, VIDEO_ON_L0
REGS_SIZE = * - regs
palette:    .word   $0000, $000A, $00A0, $00AA, $0A00, $0A0A, $0A50, $0AAA
            .word   $0555, $055F, $05F5, $05FF, $0F55, $0F5F, $0FF5, $0FFF
PALETTE_BYTES = * - palette

; --- stage 7: the north bridge and the clock ------------------------------------------------------------------------
IV_DMA          = $00FF80 + 4 * 8      ; IVBASE's entry for ID 8, the DMA controller (IVBASE at its reset $FF80)

dg_stage7:
        lda     #7
        jsl     dg_stage_begin
        lda     #DMA_ON                ; DMA's master enable: NB3's terminal count and NB6's mirror use channels
        sta     f:DMA_CONTROL
        stz     keep_tc
        ; NB1
        ; NB1: the ID byte, revision 5 ($D5), the dual-816 card's revision 6 ($D6, BIOS 0.16) or revision 7 with the
        ; multiplier and divider ($D7, BIOS 0.17), and STATUS's bits 7-4 the same revision.
        TEST    "NB1 ID $D5, $D6 OR $D7, STATUS'S REVISION 5-7"
        lda     f:NB_ID
        cmp     #NB_ID_V5
        beq     :+
        cmp     #NB_ID_V6
        beq     :+
        cmp     #NB_ID_V7
        beq     :+
        FAILH   "THE ID BYTE: $"
        bra     @nb2
:       asl     a                      ; the ID's revision digit into bits 7-4, as STATUS has it
        asl     a
        asl     a
        asl     a
        sta     dg_m
        lda     f:NB_STATUS
        and     #$F0
        cmp     dg_m
        beq     :+
        FAILH   "STATUS'S REVISION: $"
        bra     @nb2
:       jsl     dg_pass_t
@nb2:   ; NB2: IVBASE and ROMPG0 written and read back, put back; ROMCTL 0.
        TEST    "NB2 IVBASE, ROMPG0 WRITTEN AND READ BACK; ROMCTL 0"
        ldx     #0
:       lda     f:nb2_v,x              ; IVBASEL, IVBASEH, ROMPG0: a value each, two rounds
        sta     f:NB_IVBASEL
        cmp     f:NB_IVBASEL
        bne     @nb2bad
        lda     f:nb2_v + 1,x
        sta     f:NB_IVBASEH
        cmp     f:NB_IVBASEH
        bne     @nb2bad
        lda     f:nb2_v + 2,x
        sta     f:NB_ROMPG0
        cmp     f:NB_ROMPG0
        bne     @nb2bad
        inx
        inx
        inx
        cpx     #9
        bne     :-
        lda     f:NB_ROMCTL
        bne     @nb2bad
        jsl     dg_pass_t
        bra     @nb3
@nb2bad:
        FAILH   "READ $"
@nb3:   lda     #<IVTABLE_AT           ; put back as the BIOS has them
        sta     f:NB_IVBASEL
        lda     #>IVTABLE_AT
        sta     f:NB_IVBASEH
        lda     #PAGE_MONITOR
        sta     f:NB_ROMPG0
        ; NB3: the interrupt poll quiet; then channel 3's terminal count with its IEN: IRQH's bit 0, IRQWHO 8, one
        ; vectored IRQ taken at IVBASE + 32; STATUS cleared lets the line go.
        TEST    "NB3 THE POLL QUIET: IRQL, IRQH $FF, IRQWHO NONE"
        lda     f:NB_IRQL
        and     f:NB_IRQH
        cmp     #$FF
        bne     * + 5
        jmp     :+
        jsl     dg_fail_t
        DPUTS   "      IRQL $"
        lda     f:NB_IRQL
        jsl     dg_hex
        DPUTS   ", IRQH $"
        lda     f:NB_IRQH
        jsl     dg_hex
        DPUTS   ": A LINE LOW WITH EVERY CARD QUIET"
        jsl     dg_crlf
        jmp     @nb5                   ; (no vectored IRQ with a line stuck low)
:       lda     f:NB_IRQWHO
        bmi     :+
        FAILH   "IRQWHO $"
        jmp     @nb5
:       jsl     dg_pass_t
        TEST    "NB3 CHANNEL 3'S TERMINAL COUNT: IRQH BIT 0, IRQWHO 8, ONE IRQ"
        SETP    dg_p, DG_SMALL
        SETP    dg_q, DG_SMALL + $10
        lda     #$10
        sta     dg_xlen
        stz     dg_xlen + 1
        lda     #DMA_CH3
        sta     f:DMA_IEN
        lda     #DMA_M2M
        ldx     #DMA_NONE
        ldy     #0
        jsr     copy3
        bcc     :+
        FAILS   "NO TERMINAL COUNT"
        jmp     @nb3off
:       lda     #$80                   ; again, the terminal count left set: its line pulled
        sta     keep_tc
        lda     #DMA_M2M
        ldx     #DMA_NONE
        ldy     #0
        jsr     copy3
        lda     f:NB_IRQH
        and     #NB_IRQ_DMA
        beq     :+
        FAILS   "IRQH'S BIT 0 NOT LOW"
        jmp     @nb3off
:       lda     f:NB_IRQWHO
        cmp     #8
        beq     :+
        FAILH   "IRQWHO, NOT 8: $"
        jmp     @nb3off
:       ldx     #3                     ; IVBASE's entry 8: a JML to dg_irq, for this IRQ alone
:       lda     f:jml_irq,x
        sta     f:IV_DMA,x
        dex
        bpl     :-
        stz     dg_irqn
        cli
        ldx     #0
:       dex
        bne     :-
        sei
        ldx     #3
:       lda     f:ROM_FIXED + .loword(IV_DMA),x ; the BIOS's entry back, from its image
        sta     f:IV_DMA,x
        dex
        bpl     :-
        lda     dg_irqn
        cmp     #1
        beq     :+
        FAILH   "VECTORED IRQS TAKEN: $"
        bra     @nb3off
:       lda     f:NB_IRQH
        and     #NB_IRQ_DMA
        bne     :+
        FAILS   "THE LINE STAYED LOW, STATUS CLEARED"
        bra     @nb3off
:       jsl     dg_pass_t
@nb3off:
        lda     #0
        sta     f:DMA_IEN
        lda     #DMA_CH3
        sta     f:DMA_STATUS
        ; NB4 is retired (EMUCTL removed, 2026-12-04): its number is left unused.
@nb5:   jsr     nb_clock
        jsr     nb_rng
        jsr     nb_cpu1
        jsr     nb_muldiv
        jml     dg_stage_end

nb2_v:      .byte   $C0, $FE, $1F, $40, $00, $00, <IVTABLE_AT, >IVTABLE_AT, PAGE_MONITOR
IVTABLE_AT      = $FF80
jml_irq:    jml     dg_irq

; dg_irq: NB3's vectored IRQ (native mode, from IVBASE + 32): counted, channel 3's count cleared, which lets the line go.
dg_irq: pha
        lda     #DMA_CH3
        sta     f:DMA_STATUS
        inc     dg_irqn
        pla
        rti

; NB5-NB7: the clock and the timebase.
nb_clock:
        TEST    "NB5 THE CLOCK: BUSY CLEARS WITHIN 1 MS"
        stz     nbsec
        lda     #0
        sta     f:NB_RTCREG            ; DS3231 register 0 read: BUSY while the bridge talks to it
        jsr     stamp
:       lda     f:NB_RTCCTL
        and     #NB_RTC_BUSY
        bne     * + 5
        jmp     :+
        jsr     elapsed
        LIMIT   0, DG_CYC_MS
        jsr     in_range
        bcc     :-
        FAILS   "BUSY STAYED SET"
        TEST    "NB5-NB7 THE SECOND, THE TIMEBASE, THE CLOCK"
        SKIPS   "THE CLOCK DIDN'T ANSWER"
        jmp     nb6_tick
:       jsl     dg_pass_t
        lda     f:NB_RTCCTL
        and     #NB_RTC_LOST
        beq     :+
        TEST    "NB5 LOST"
        jsl     dg_warn_t
        DPUTS   "      THE CLOCK'S OSCILLATOR STOPPED: SET THE TIME"
        jsl     dg_crlf
:       ; SEC: two changes, a second apart, the timebase at each.
        TEST    "NB5 SEC STEPS BY ONE A SECOND"
        jsr     sec_change
        bcc     :+
        FAILS   "SEC DIDN'T CHANGE IN 1.1 S"
        jmp     nb6_tick
:       sta     sec1
        ldx     #3
:       lda     dg_ms,x
        sta     ms1,x
        dex
        bpl     :-
        lda     dg_sub
        sta     sub1
        lda     dg_sub + 1
        sta     sub1 + 1
        lda     f:NB_MSSL
        sta     mss1
        lda     f:NB_MSSH
        sta     mss1 + 1
        jsr     sec_change
        bcc     :+
        FAILS   "SEC DIDN'T CHANGE AGAIN IN 1.1 S"
        jmp     nb6_tick
:       sta     dg_t                   ; SEC: sec1 + 1 in BCD, 59 to 0
        lda     sec1
        sed
        clc
        adc     #1
        cld
        cmp     #$60
        bne     :+
        lda     #0
:       cmp     dg_t
        beq     :+
        jsl     dg_fail_t
        DPUTS   "      SEC $"
        lda     sec1
        jsl     dg_hex
        DPUTS   ", THEN $"
        lda     dg_t
        jsl     dg_hex
        jsl     dg_crlf
        jmp     nb6_tick
:       jsl     dg_pass_t
        lda     #$80
        sta     nbsec
        A16
        lda     dg_ms
        sec
        sbc     ms1
        sta     dms
        lda     dg_sub
        sta     sub2
        A8
        ; NB6: the ms in that second; MSS restarted at it.
        TEST    "NB6 MS0-MS3: 1,000 IN A DS3231 SECOND"
        A16
        lda     dms
        sta     dg_w
        A8
        jsr     v16
        LIMIT   1000, DG_MS_SEC_TOL + 1
        jsr     in_range
        bcc     :+
        jsl     dg_fail_t
        DPUTS   "      "
        jsr     v16
        jsl     dg_dec
        DPUTS   " MS"
        jsl     dg_crlf
        bra     :++
:       jsl     dg_pass_t
:       TEST    "NB6 MSS RESTARTS AT THE SECOND"
        A16
        lda     mss1
        cmp     #3
        A8
        bcs     * + 5
        jmp     :+
        jsl     dg_fail_t
        DPUTS   "      MSS JUST AFTER SEC CHANGED: $"
        lda     mss1 + 1
        jsl     dg_hex
        lda     mss1
        jsl     dg_hex
        jsl     dg_crlf
        bra     nb6_tick
:       jsl     dg_pass_t
nb6_tick:
        ; NB6: TBSUB within 0-10,227; MSF set by a tick, cleared by a 1; the cycles of a tick, for NB7.
        TEST    "NB6 TBSUB 0-10,227; MSF SET BY A TICK, CLEARED BY A 1"
        jsr     ticks11
        bcc     :+
        FAILS   "MS0 DIDN'T COUNT"
        jmp     nb6_mirror
:       A16
        lda     tbmax
        cmp     #DG_CYC_MS + 1
        A8
        bcc     :+
        lda     tbmax + 1
        FAILH   "TBSUB REACHED $"
        jmp     nb6_mirror
:       lda     #NB_TB_MSF | NB_TB_OVR
        sta     f:NB_TBCTL
        lda     #2                     ; a tick or two
        sta     dg_n
        stz     dg_n + 1
        jsl     dg_wait_ms
        lda     f:NB_TBCTL
        bmi     :+
        FAILS   "MSF NEVER SET"
        bra     nb6_mirror
:       lda     #NB_TB_MSF
        sta     f:NB_TBCTL
        lda     f:NB_TBCTL
        bpl     :+
        FAILS   "MSF NOT CLEARED BY A 1"
        bra     nb6_mirror
:       jsl     dg_pass_t
nb6_mirror:
        ; The mirror: channel 7 writes MS0-MS3 at DG_SMALL each tick.
        TEST    "NB6 THE MIRROR: CHANNEL 7 WRITES MS0-MS3"
        ldx     #3
        lda     #$FF
:       sta     f:DG_SMALL,x
        dex
        bpl     :-
        lda     #<DG_SMALL
        sta     f:DMA_ADDR + DMA_B7
        lda     #>DG_SMALL
        sta     f:DMA_ADDR + DMA_B7 + 1
        lda     #^DG_SMALL
        sta     f:DMA_ADDR + DMA_B7 + 2
        lda     #4
        sta     f:DMA_COUNT + DMA_B7
        lda     #0
        sta     f:DMA_COUNT + DMA_B7 + 1
        sta     f:DMA_ASPACE + DMA_B7
        lda     #DMA_MOD_NB
        sta     f:DMA_CARD + DMA_B7
        lda     #DMA_MIRROR
        sta     f:DMA_MODE + DMA_B7
        lda     #DMA_ENABLE
        sta     f:DMA_CTRL + DMA_B7
        lda     #NB_MIR_MIRE
        sta     f:NB_MIRCTL
        lda     #3
        sta     dg_n
        stz     dg_n + 1
        jsl     dg_wait_ms
        lda     #0
        sta     f:NB_MIRCTL
        sta     f:DMA_CTRL + DMA_B7
        lda     #DMA_NONE
        sta     f:DMA_CARD + DMA_B7
        lda     #0
        sta     f:DMA_MODE + DMA_B7
        lda     #DMA_CH7
        sta     f:DMA_STATUS
        jsl     dg_ms_now              ; what it wrote: within 2 ms of the count now
        A16
        lda     dg_ms
        sec
        sbc     f:DG_SMALL
        cmp     #3
        A8
        bcc     :+
        FAILS   "THE MIRROR'S COUNT ISN'T THE TIMEBASE'S"
        bra     nb7
:       jsl     dg_pass_t
nb7:    ; NB7: the clock: a tick's native cycles (11 of them, NB6's), times the ms in a DS3231 second.
        TEST    "NB7 THE CLOCK AGAINST HZ, 0.1%"
        bit     nbsec
        bmi     :+
        SKIPS   "NO SECOND FROM NB5"
        rts
:       lda     c11 + 3
        ora     c11 + 2
        ora     c11 + 1
        ora     c11
        bne     :+
        SKIPS   "NO TICKS FROM NB6"
        rts
:       jsr     clock_hz               ; dg_hz = c11 x dms / 11
        ldx     #3
:       lda     dg_hz,x
        sta     dg_v,x
        dex
        bpl     :-
        LIMIT   HZ, DG_HZ_TOL
        jsr     in_range
        bcc     @hzok
        jsl     dg_fail_t
        DPUTS   "      "
        ldx     #3
:       lda     dg_hz,x
        sta     dg_v,x
        dex
        bpl     :-
        jsl     dg_dec
        DPUTS   " HZ, NOT "
        LIMIT   HZ, 0
        ldx     #3
:       lda     dg_u,x
        sta     dg_v,x
        dex
        bpl     :-
        jsl     dg_dec
        jsl     dg_crlf
        rts
@hzok:  jsl     dg_pass_t
        rts

; sec_change: wait for SEC to change (1.1 s at most, by the timebase): carry clear, A the new SEC, dg_ms the timebase
; at once after the read that saw it (MSS latched by that read).
sec_change:
        lda     f:NB_SEC
        sta     dg_t
        jsr     stamp
@poll:  lda     f:NB_SEC
        cmp     dg_t
        bne     @new
        jsl     dg_ms_now
        A16
        lda     dg_ms
        sec
        sbc     st_ms
        cmp     #1100
        A8
        bcc     @poll
        sec
        rts
@new:   pha
        jsl     dg_ms_now
        pla
        clc
        rts

; ticks11: pairs of latches (MS0, then TBSUB) a fixed sequence apart: one with no tick between gives the sequence's
; cycles (k_cyc), each with a tick between gives that tick's cycles (k_cyc + the first's TBSUB - the second's). Eleven
; ticks summed into c11; tbmax the largest TBSUB seen. Carry set if MS0 didn't count.
ticks11:
        stz     k_cyc
        stz     k_cyc + 1
        ldx     #3
:       stz     c11,x
        dex
        bpl     :-
        stz     tbmax
        stz     tbmax + 1
        lda     #11
        sta     cnt
        ldy     #0                     ; Y, X: the tries, 65,536
        ldx     #0
@pair:  lda     f:NB_MS0
        sta     a_ms
        lda     f:NB_TBSUBL
        sta     a_sub
        lda     f:NB_TBSUBH
        sta     a_sub + 1
        lda     f:NB_MS0
        sta     b_ms
        lda     f:NB_TBSUBL
        sta     b_sub
        lda     f:NB_TBSUBH
        sta     b_sub + 1
        A16
        lda     a_sub
        cmp     tbmax
        bcc     :+
        sta     tbmax
:       lda     b_sub
        cmp     tbmax
        bcc     :+
        sta     tbmax
:       A8
        lda     b_ms
        cmp     a_ms
        bne     @tick
        A16                            ; no tick: the sequence's cycles
        lda     b_sub
        sec
        sbc     a_sub
        sta     k_cyc
        A8
        bra     @try
@tick:  A16
        lda     k_cyc
        beq     @try8                  ; not known yet
        clc
        adc     a_sub
        sec
        sbc     b_sub
        clc
        adc     c11
        sta     c11
        bcc     :+
        inc     c11 + 2
:       A8
        dec     cnt
        beq     @done
        bra     @try
@try8:  A8
@try:   inx
        bne     @pair
        iny
        bne     @pair
        sec                            ; no ticks in 65,536 tries
        rts
@done:  clc
        rts

; clock_hz: dg_hz = c11 x dms / 11 (dms the ms in a DS3231 second: the clock's cycles in that second).
clock_hz:
        A16
        stz     dg_hz
        stz     dg_hz + 2
        lda     c11
        sta     dg_u
        lda     c11 + 2
        sta     dg_u + 2
        lda     dms
        sta     dg_t
        ldx     #16
@mul:   lsr     dg_t
        bcc     :+
        lda     dg_hz
        clc
        adc     dg_u
        sta     dg_hz
        lda     dg_hz + 2
        adc     dg_u + 2
        sta     dg_hz + 2
:       asl     dg_u
        rol     dg_u + 2
        dex
        bne     @mul
        stz     dg_t                   ; / 11: 32 bits shifted through a remainder
        ldx     #32
@div:   asl     dg_hz
        rol     dg_hz + 2
        rol     dg_t
        lda     dg_t
        cmp     #11
        bcc     :+
        sbc     #11
        sta     dg_t
        inc     dg_hz
:       dex
        bne     @div
        lda     sub2                   ; + the cycles between the changes' TBSUBs
        sec
        sbc     sub1
        sta     dg_v
        stz     dg_v + 2
        cmp     #$8000
        bcc     :+
        dec     dg_v + 2
:       lda     dg_hz
        clc
        adc     dg_v
        sta     dg_hz
        lda     dg_hz + 2
        adc     dg_v + 2
        sta     dg_hz + 2
        A8
        rts

; NB8: the random source.
nb_rng: TEST    "NB8 THE RANDOM SOURCE: CHIP, LOCKED; 32 BYTES"
        lda     f:NB_RNGST
        and     #NB_RNG_CHIP | NB_RNG_LOCKED
        cmp     #NB_RNG_CHIP | NB_RNG_LOCKED
        beq     :+
        lda     f:NB_RNGST
        FAILH   "RNGST $"
        rts
:       lda     #NB_RNG_DRAW
        sta     f:NB_RNGST
        jsl     ms_start
:       lda     f:NB_RNGST
        and     #NB_RNG_BUSY
        beq     :+
        jsl     ms_late
        bcc     :-
        FAILS   "THE DRAW DIDN'T END IN 1 S"
        rts
:       lda     f:NB_RNGCNT
        cmp     #32
        beq     :+
        FAILH   "RNGCNT AFTER A DRAW: $"
        rts
:       lda     f:NB_RNGDATA
        sta     dg_t
        stz     dg_u                   ; bit 7: a byte unlike the first
        ldx     #31
:       lda     f:NB_RNGDATA
        cmp     dg_t
        beq     :+
        lda     #$80
        sta     dg_u
:       dex
        bne     :--
        lda     f:NB_RNGCNT
        beq     :+
        FAILH   "RNGCNT AFTER 32 READ: $"
        rts
:       bit     dg_u
        bmi     :+
        FAILS   "THE 32 BYTES ALL ALIKE"
        rts
:       jsl     dg_pass_t
        rts

; NB9: CPU 1, on the dual-816 card (north bridge revision 6; hw/design.md, "Starting CPU 1"). Its program copied into
; bank 0 and START1 set, then RUN1; SEEN within 2 ms, or the socket is empty (or the emulator's CPU 1 switch off: the
; two look the same), and the test says "NOT FITTED", RUN1 cleared, and the run goes on. Started: its count moves by
; the timebase's next millisecond (within 1 ms); an IPI it polls for (its I flag set, so it takes no interrupt) and acknowledges; then both CPUs add 1 to one
; shared word C1_ADDS times each, each addition three instructions inside LOCK0, and the sum must be both CPUs' (an
; addition the other CPU came between would be lost). CPU 1 is held in reset again at the end, whatever the result.
C1_CODE         = DG_CPU1              ; CPU 1's program
C1_COUNT        = DG_CPU1 + $100       ; 16 bits: its count, until the IPI
C1_GOT          = DG_CPU1 + $102       ; $01: it saw its IPI
C1_DONE         = DG_CPU1 + $103       ; $01: its additions are done
C1_SUM          = DG_CPU1 + $104       ; 16 bits: the shared word both CPUs add to
C1_ADDS         = 2000                 ; each CPU's additions

nb_cpu1:
        TEST    "NB9 CPU 1: STARTED, COUNTING, AN IPI, LOCK0 SHARED"
        lda     f:NB_ID
        CARD_AT_LEAST NB_ID_V6
        bcc     :+
        SKIPS   "NORTH BRIDGE REVISION 5: NO CPU 1"
        rts
:       ldx     #0                     ; the program into bank 0
:       lda     f:c1_prog,x
        sta     f:C1_CODE,x
        inx
        cpx     #C1_PROG_SIZE
        bne     :-
        A16
        lda     #0
        sta     f:C1_COUNT
        sta     f:C1_GOT               ; C1_GOT and C1_DONE
        sta     f:C1_SUM
        A8
        lda     #<C1_CODE
        sta     f:NB_START1L
        lda     #>C1_CODE
        sta     f:NB_START1H
        lda     #NB_CPU_RUN1
        sta     f:NB_CPUCTL
        lda     #2                     ; SEEN within 2 ms (the design gives an empty socket about 1 ms)
        sta     dg_n
        stz     dg_n + 1
        jsl     dg_wait_ms
        lda     f:NB_CPUCTL
        and     #NB_CPU_SEEN
        bne     :+
        lda     #0
        sta     f:NB_CPUCTL            ; held in reset again: one CPU
        SKIPS   "CPU 1 NOT FITTED"
        rts
:       A16                            ; counting: its count read, then again at the next millisecond
        lda     f:C1_COUNT
        sta     cnt
        A8
        lda     #1
        sta     dg_n
        jsl     dg_wait_ms
        A16
        lda     f:C1_COUNT
        cmp     cnt
        A8
        bne     :+
        FAILS   "STARTED (SEEN), BUT NOT COUNTING"
        jmp     @stop
:       lda     #NB_IPI_CPU1           ; its IPI, then CPU 0's own additions
        sta     f:NB_IPI
        rep     #$10
        .i16
        ldx     #C1_ADDS
        jsl     ms_start               ; the additions within 1 s: a lock never free is a FAIL, not a hang
@add:   lda     f:NB_LOCK0             ; NB_LOCK_TAKEN, or held: again
        beq     @took
        jsl     ms_late
        bcc     @add
        sep     #$10
        .i8
        FAILS   "LOCK0 NEVER FREE IN 1 S"
        jmp     @stop
        .i16
@took:  A16
        lda     f:C1_SUM
        inc     a
        sta     f:C1_SUM
        A8
        sta     f:NB_LOCK0             ; dropped
        dex
        bne     @add
        sep     #$10
        .i8
        jsl     ms_start               ; CPU 1's end, within 1 s
@wait:  lda     f:C1_DONE
        beq     :+
        jmp     @done
:       jsl     ms_late
        bcc     @wait
        lda     f:C1_GOT
        bne     :+
        FAILS   "CPU 1 DIDN'T SEE ITS IPI"
        jmp     @stop
:       FAILS   "CPU 1'S ADDITIONS DIDN'T END IN 1 S"
        jmp     @stop
@done:  A16
        lda     f:C1_SUM
        cmp     #2 * C1_ADDS
        A8
        beq     :+
        FAILS   "LOCK0: ADDITIONS LOST, THE SUM ISN'T BOTH CPUS'"
        jmp     @stop
:       jsl     dg_pass_t
@stop:  lda     #0
        sta     f:NB_CPUCTL            ; CPU 1 held in reset again
        rts

; c1_prog: CPU 1's program, run at C1_CODE (so its branches are relative, and its data bank 0's absolute addresses):
; from its reset vector, in emulation mode with I set, the data bank and D 0. It counts until its IPI, acknowledges
; it, adds to C1_SUM under LOCK0 C1_ADDS times, says it is done and waits to be stopped. No stack, no interrupts.
        .a8
        .i8
c1_prog:
        clc
        xce                            ; native, A and X 8 bits
@count: rep     #$20
        .a16
        inc     a:.loword(C1_COUNT)
        sep     #$20
        .a8
        lda     f:NB_IPI               ; bit 0: its own IPI, pending
        lsr     a
        bcc     @count
        sta     f:NB_IPIACK            ; acknowledged
        lda     #1
        sta     a:.loword(C1_GOT)
        rep     #$10
        .i16
        ldx     #C1_ADDS
@add:   lda     f:NB_LOCK0
        bne     @add
        rep     #$20
        .a16
        lda     a:.loword(C1_SUM)      ; three instructions the other CPU could come between, but for the lock
        inc     a
        sta     a:.loword(C1_SUM)
        sep     #$20
        .a8
        sta     f:NB_LOCK0             ; dropped
        dex
        bne     @add
        sep     #$10
        .i8
        lda     #1
        sta     a:.loword(C1_DONE)
@idle:  bra     @idle
C1_PROG_SIZE = * - c1_prog
        .assert C1_PROG_SIZE <= $100, error, "CPU 1's program fits below its counts"

; NB10: the multiplier and divider, on north bridge revision 7 (hw/design.md, "Revision 7: the multiplier and divider";
; revisions 5 and 6: SKIP). Each case of md_cases written to CPU 0's copy with interrupts off (MDCTL, A's 16 bytes,
; then B's bytes past the width, then B's low bytes up to its high byte at the width, which starts it), and all 16
; result bytes ($120-$12F) and MDST read back against the case's: so the products, quotients and remainders at 16, 32
; and 64 bits, divide by zero and overflow with what the results read then, each start clearing the flags, A's and
; B's bytes past the width ignored, the result's bytes past it reading 0 after a wider case, and (MD_POST) B's other
; bytes written after a start starting nothing. Then each CPU's own copy, when CPU 1 is fitted (SEEN within 2 ms, as
; NB9; not fitted, the test says so and passes on CPU 0's cases): CPU 0 starts a 32-bit multiply in its copy, CPU 1 another in its own and puts its product in RAM, and CPU 0's
; product and operand A, read again after CPU 1's, are still its own, and CPU 1's is right (its end bounded at 1 s).
MD_CASE         = 3 + 16 + 8 + 16      ; a case: MDCTL, MDST, its flags, A, B, the result's 16 bytes
MD_FLAGS        = 2                    ;   the offsets in it
MD_A            = 3
MD_B            = MD_A + 16
MD_R            = MD_B + 8
MD_POST         = $80                  ; a case's flag: after the start, B's other bytes written again, complemented
M1_CODE         = DG_CPU1              ; CPU 1's program
M1_DONE         = DG_CPU1 + $100       ; $01: its product is in
M1_P            = DG_CPU1 + $108       ; 8 bytes: its product

nb_muldiv:
        TEST    "NB10 MULTIPLY AND DIVIDE, 16-64 BITS; EACH CPU'S COPY"
        lda     f:NB_ID
        CARD_AT_LEAST NB_ID_V7
        bcc     :+
        SKIPS   "NORTH BRIDGE REVISION 5 OR 6: NO MULTIPLIER"
        rts
:       SETP    dg_p, md_cases
        stz     md_case
@case:  php
        sei                            ; this CPU's copy is the test's until PLP
        lda     [dg_p]                 ; MDCTL
        sta     f:NB_MDCTL
        and     #NB_MD_WIDTH           ; the width's bytes, 2 << WIDTH
        tax
        lda     #2
:       dex
        bmi     :+
        asl     a
        bra     :-
:       sta     md_nb
        ldy     #MD_A                  ; A, all 16 bytes
        ldx     #0
:       lda     [dg_p],y
        sta     f:NB_MDA,x
        iny
        inx
        cpx     #16
        bne     :-
        ldx     md_nb                  ; B's bytes past the width: they start nothing
:       cpx     #8
        beq     :+
        txa
        clc
        adc     #MD_B
        tay
        lda     [dg_p],y
        sta     f:NB_MDB,x
        inx
        bra     :-
:       ldy     #MD_B                  ; then its low bytes, the high byte at the width last: the start
        ldx     #0
:       lda     [dg_p],y
        sta     f:NB_MDB,x
        iny
        inx
        cpx     md_nb
        bne     :-
        ldy     #MD_FLAGS              ; MD_POST: B's other bytes, within the width and past it, written again after
        lda     [dg_p],y               ;   the start, complemented: none of them starts, so the results stay
        bpl     @check
        ldx     #0
@post:  txa
        inc     a
        cmp     md_nb                  ; the start's byte, nb - 1: not written again
        beq     @pnext
        txa
        clc
        adc     #MD_B
        tay
        lda     [dg_p],y
        eor     #$FF
        sta     f:NB_MDB,x
@pnext: inx
        cpx     #8
        bne     @post
@check: ldy     #MD_R                  ; the result's 16 bytes
        ldx     #0
:       lda     f:NB_MDP,x
        sta     dg_fread
        lda     [dg_p],y
        sta     dg_fwrote
        cmp     dg_fread
        bne     @bad
        iny
        inx
        cpx     #16
        bne     :-
        ldy     #1                     ; and MDST
        lda     [dg_p],y
        sta     dg_fwrote
        lda     f:NB_MDST
        sta     dg_fread
        ldx     #NB_MDST - NB_MDP
        cmp     dg_fwrote
        bne     @bad
        plp
        A16
        lda     dg_p
        clc
        adc     #MD_CASE
        sta     dg_p
        A8
        inc     md_case
        lda     md_case
        cmp     #MD_CASES
        beq     :+
        jmp     @case
:       jmp     md_copies
@bad:   plp
        stx     md_at
        jsl     dg_fail_t
        DPUTS   "      CASE "
        lda     md_case                ; its number, from 1
        inc     a
        sta     dg_v
        stz     dg_v + 1
        stz     dg_v + 2
        stz     dg_v + 3
        jsl     dg_dec
        DPUTS   ": $F8D1"
        lda     md_at
        clc
        adc     #<(NB_MDP - NB)
        jsl     dg_hex
        DPUTS   " READ $"
        lda     dg_fread
        jsl     dg_hex
        DPUTS   ", WANTED $"
        lda     dg_fwrote
        jsl     dg_hex
        jsl     dg_crlf
        rts

; Each CPU's copy.
md_copies:
        php
        sei
        lda     #NB_MD_W32 | NB_MD_MUL ; CPU 0's 32-bit multiply
        sta     f:NB_MDCTL
        ldx     #0
:       lda     f:md_c0a,x
        sta     f:NB_MDA,x
        inx
        cpx     #4
        bne     :-
        ldx     #0
:       lda     f:md_c0b,x
        sta     f:NB_MDB,x             ; $113 last: the start
        inx
        cpx     #4
        bne     :-
        ldx     #0                     ; CPU 1's program into bank 0
:       lda     f:m1_prog,x
        sta     f:M1_CODE,x
        inx
        cpx     #M1_PROG_SIZE
        bne     :-
        lda     #0
        sta     f:M1_DONE
        lda     #<M1_CODE
        sta     f:NB_START1L
        lda     #>M1_CODE
        sta     f:NB_START1H
        lda     #NB_CPU_RUN1
        sta     f:NB_CPUCTL
        lda     #2                     ; SEEN within 2 ms, as NB9
        sta     dg_n
        stz     dg_n + 1
        jsl     dg_wait_ms
        lda     f:NB_CPUCTL
        and     #NB_CPU_SEEN
        bne     :+
        lda     #0
        sta     f:NB_CPUCTL            ; held in reset again
        plp
        jsl     dg_pass_t
        DPUTS   "      CPU 1 NOT FITTED: ITS COPY NOT TRIED"
        jsl     dg_crlf
        rts
:       jsl     ms_start               ; CPU 1's product, within 1 s
@wait:  lda     f:M1_DONE
        bne     @got
        jsl     ms_late
        bcc     @wait
        lda     #0
        sta     f:NB_CPUCTL
        plp
        FAILS   "CPU 1'S MULTIPLY DIDN'T END IN 1 S"
        rts
@got:   lda     #0
        sta     f:NB_CPUCTL            ; CPU 1 held in reset again
        ldx     #7
:       lda     f:M1_P,x
        cmp     f:md_c1p,x
        bne     @bad1
        dex
        bpl     :-
        ldx     #7                     ; CPU 0's product, still its own
:       lda     f:NB_MDP,x
        cmp     f:md_c0p,x
        bne     @bad0
        dex
        bpl     :-
        ldx     #3                     ; and its operand A
:       lda     f:NB_MDA,x
        cmp     f:md_c0a,x
        bne     @bad0
        dex
        bpl     :-
        plp
        jsl     dg_pass_t
        rts
@bad1:  plp
        FAILS   "CPU 1'S PRODUCT WRONG"
        rts
@bad0:  plp
        FAILS   "CPU 0'S COPY CHANGED BY CPU 1'S"
        rts

; m1_prog: CPU 1's program, run at M1_CODE (its branches relative, its data bank 0's absolute addresses) from its
; reset vector, in emulation mode with I set: a 32-bit multiply in its own copy, the product into M1_P, then M1_DONE,
; and it waits to be stopped. No stack, no interrupts.
        .a8
        .i8
m1_prog:
        clc
        xce                            ; native, A and X 8 bits
        lda     #NB_MD_W32 | NB_MD_MUL
        sta     f:NB_MDCTL
        ldx     #3
@a:     lda     a:.loword(M1_CODE + m1_a - m1_prog),x
        sta     f:NB_MDA,x
        dex
        bpl     @a
        ldx     #0
@b:     lda     a:.loword(M1_CODE + m1_b - m1_prog),x
        sta     f:NB_MDB,x             ; $113 last: the start
        inx
        cpx     #4
        bne     @b
        ldx     #7
@p:     lda     f:NB_MDP,x
        sta     a:.loword(M1_P),x
        dex
        bpl     @p
        lda     #1
        sta     a:.loword(M1_DONE)
@idle:  bra     @idle
m1_a:   .dword  $12345678
m1_b:   .dword  $9ABCDEF0
M1_PROG_SIZE = * - m1_prog
        .assert M1_PROG_SIZE <= $100, error, "CPU 1's program fits below its product"

md_c0a: .dword  $89ABCDEF              ; CPU 0's operands
md_c0b: .dword  $FEDCBA98
md_c0p: .dword  $AD05EBE8, $890F2A50   ;   and product
md_c1p: .dword  $242D2080, $0B00EA4E   ; CPU 1's product, $12345678 x $9ABCDEF0

; The cases: MDCTL, the MDST wanted, the flags (MD_POST), A's 16 bytes and B's 8 as written (the bytes past the width
; not 0, but for a divide by 0's), and the 16 result bytes wanted ($120-$12F, those past the width 0). Each overflow
; and divide by 0 is followed by a case that wants MDST 0, so a flag that never clears fails. Worked out apart from
; the ROM, by Python's integers.
md_cases:
        ; 1: 64-bit multiply
        .byte   $02, $00, $00
        .byte   $EF, $CD, $AB, $89, $67, $45, $23, $01, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5
        .byte   $10, $32, $54, $76, $98, $BA, $DC, $FE
        .byte   $F0, $8C, $61, $E5, $8F, $D8, $36, $22, $42, $D7, $77, $AD, $00, $FA, $21, $01
        ; 2: 64-bit multiply, all ones: the carries
        .byte   $02, $00, $00
        .byte   $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $5A, $5A, $5A, $5A, $5A, $5A, $5A, $5A
        .byte   $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .byte   $01, $00, $00, $00, $00, $00, $00, $00, $FE, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        ; 3: 32-bit multiply; A's and B's bytes past it ignored; the product's past it 0
        .byte   $01, $00, $00
        .byte   $EF, $CD, $AB, $89, $A5, $A5, $A5, $A5, $5A, $5A, $5A, $5A, $5A, $5A, $5A, $5A
        .byte   $98, $BA, $DC, $FE, $C3, $C3, $C3, $C3
        .byte   $E8, $EB, $05, $AD, $50, $2A, $0F, $89, $00, $00, $00, $00, $00, $00, $00, $00
        ; 4: 16-bit multiply
        .byte   $00, $00, $00
        .byte   $CD, $AB, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C
        .byte   $FF, $FF, $96, $96, $96, $96, $96, $96
        .byte   $33, $54, $CC, $AB, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        ; 5: 64-bit overflow
        .byte   $82, $02, $00
        .byte   $00, $00, $00, $00, $00, $00, $00, $00, $88, $96, $A5, $B4, $C3, $D2, $E1, $F0
        .byte   $87, $96, $A5, $B4, $C3, $D2, $E1, $F0
        .byte   $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00
        ; 6: 64-bit divide after it: OVF cleared
        .byte   $82, $00, $00
        .byte   $10, $32, $54, $76, $98, $BA, $DC, $FE, $EF, $CD, $AB, $89, $67, $45, $23, $01
        .byte   $87, $96, $A5, $B4, $C3, $D2, $E1, $F0
        .byte   $5C, $80, $29, $41, $2A, $8D, $35, $01, $8C, $99, $EF, $5C, $0D, $1B, $17, $8A
        ; 7: 32-bit overflow
        .byte   $81, $02, $00
        .byte   $00, $00, $00, $00, $22, $43, $65, $87, $5A, $5A, $5A, $5A, $5A, $5A, $5A, $5A
        .byte   $21, $43, $65, $87, $5A, $5A, $5A, $5A
        .byte   $FF, $FF, $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        ; 8: 32-bit divide after it: OVF cleared
        .byte   $81, $00, $00
        .byte   $F0, $DE, $BC, $9A, $78, $56, $34, $12, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5
        .byte   $21, $43, $65, $87, $5A, $5A, $5A, $5A
        .byte   $22, $90, $6B, $22, $00, $00, $00, $00, $8E, $64, $BC, $38, $00, $00, $00, $00
        ; 9: 16-bit overflow: the high half equal to B
        .byte   $80, $02, $00
        .byte   $01, $00, $CD, $AB, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C
        .byte   $CD, $AB, $96, $96, $96, $96, $96, $96
        .byte   $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        ; 10: 16-bit divide after it: OVF cleared
        .byte   $80, $00, $00
        .byte   $78, $56, $34, $12, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C
        .byte   $CD, $AB, $96, $96, $96, $96, $96, $96
        .byte   $20, $1B, $00, $00, $00, $00, $00, $00, $D8, $3D, $00, $00, $00, $00, $00, $00
        ; 11: 16-bit divide by 0 (B's bytes past it not 0)
        .byte   $80, $01, $00
        .byte   $78, $56, $34, $12, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C
        .byte   $00, $00, $96, $96, $96, $96, $96, $96
        .byte   $FF, $FF, $00, $00, $00, $00, $00, $00, $78, $56, $00, $00, $00, $00, $00, $00
        ; 12: 16-bit multiply after it: DZ cleared
        .byte   $00, $00, $00
        .byte   $34, $12, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C
        .byte   $02, $00, $96, $96, $96, $96, $96, $96
        .byte   $68, $24, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
        ; 13: 32-bit divide by 0
        .byte   $81, $01, $00
        .byte   $F0, $DE, $BC, $9A, $78, $56, $34, $12, $00, $00, $00, $00, $00, $00, $00, $00
        .byte   $00, $00, $00, $00, $00, $00, $00, $00
        .byte   $FF, $FF, $FF, $FF, $00, $00, $00, $00, $F0, $DE, $BC, $9A, $00, $00, $00, $00
        ; 14: 64-bit divide by 0
        .byte   $82, $01, $00
        .byte   $10, $32, $54, $76, $98, $BA, $DC, $FE, $EF, $CD, $AB, $89, $67, $45, $23, $01
        .byte   $00, $00, $00, $00, $00, $00, $00, $00
        .byte   $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $10, $32, $54, $76, $98, $BA, $DC, $FE
        ; 15: 16-bit divide, then B's $110 and $112-$117 written again: no start, the results kept
        .byte   $80, $00, $80
        .byte   $65, $87, $21, $43, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C, $3C
        .byte   $A5, $C3, $96, $96, $96, $96, $96, $96
        .byte   $D7, $57, $00, $00, $00, $00, $00, $00, $D2, $24, $00, $00, $00, $00, $00, $00
MD_CASES = (* - md_cases) / MD_CASE
        .assert (* - md_cases) = MD_CASES * MD_CASE, error, "md_cases is whole cases"

; --- stage 8: DMA ----------------------------------------------------------------------------------------------------
; D1's registers, offset in a channel's block and the bits that read back.
d1_reg:     .byte   $00, $01, $02, $03, $04, $05, $06, $08, $09, $0A, $0B, $0C
d1_mask:    .byte   $FF, $FF, $FF, $03, $FF, $FF, $7F, $FF, $FF, $FF, $03, $1F
D1_N = * - d1_mask
card_reset: .byte   DMA_MOD_SD, DMA_MOD_VIDEO, DMA_MOD_SOUND, DMA_NONE, DMA_NONE, DMA_NONE, DMA_NONE, DMA_NONE

dg_stage8:
        lda     #8
        jsl     dg_stage_begin
        stz     dmaok
        stz     keep_tc
        TEST    "D1 ID $84 OR $85; EVERY CHANNEL'S REGISTERS; BURST"
        lda     f:DMA_ID
        cmp     #DMA_ID_V4
        beq     :+
        cmp     #DMA_ID_V5             ; the dual-816 card's, alongside the CPUs (BIOS 0.16)
        beq     :+
        FAILH   "THE ID BYTE: $"
        jmp     @d2
:       SETP    dg_p, DMA
        lda     #$55
        sta     dg_m                   ; the pattern: $55, then $AA
@pat:   stz     dg_ch                  ; each channel's block
@chan:  ldx     #0                     ; X the register's index, Y its offset
@reg:   lda     dg_ch
        ora     f:d1_reg,x
        tay
        lda     dg_m
        and     f:d1_mask,x
        sta     dg_fwrote
        sta     [dg_p],y
        lda     [dg_p],y
        sta     dg_fread
        cmp     dg_fwrote
        bne     @d1bad
        inx
        cpx     #D1_N
        bne     @reg
        lda     dg_ch
        clc
        adc     #DMA_BLOCK
        sta     dg_ch
        cmp     #8 * DMA_BLOCK
        bne     @chan
        lda     dg_m
        eor     #$FF
        sta     dg_m
        bmi     @pat                   ; $AA next; then done
        ldx     #0                     ; BURST: 0-7, the master enable on
:       txa
        asl     a
        asl     a
        asl     a
        asl     a
        ora     #DMA_MASTER
        sta     dg_fwrote
        sta     f:DMA_CONTROL
        lda     f:DMA_CONTROL
        sta     dg_fread
        cmp     dg_fwrote
        bne     @burst
        inx
        cpx     #8
        bne     :-
        jsr     dma_reset
        jsl     dg_pass_t
        jmp     @d2
@d1bad: jsl     dg_fail_t
        DPUTS   "      CHANNEL "
        lda     dg_ch
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        ora     #'0'
        jsl     dg_putc
        DPUTS   ", REGISTER $"
        lda     f:d1_reg,x
        jsl     dg_hex
        jsr     wrote_read
        jsr     dma_reset
        jmp     @d2
@burst: jsl     dg_fail_t
        DPUTS   "      CONTROL"
        jsr     wrote_read
        jsr     dma_reset
@d2:    ; D2: channel 3, HOLD: a 64 KB fill of DG_DMA_A from one byte, checked by the CPU.
        TEST    "D2 A 64 KB FILL, HOLD, CHECKED BY THE CPU"
        lda     #$A5
        sta     f:DG_SMALL
        SETP    dg_p, DG_SMALL
        SETP    dg_q, DG_DMA_A
        stz     dg_xlen
        stz     dg_xlen + 1
        lda     #DMA_M2M | DMA_HOLD
        ldx     #DMA_NONE
        ldy     #0
        jsr     copy3
        bcc     :+
        lda     dg_w + 1
        FAILH   "NO TERMINAL COUNT: COUNT LEFT $"
        jmp     @end                   ; a channel that never ends: the rest would wait on it too
:       AXY16
        ldx     #0
:       lda     f:DG_DMA_A,x
        cmp     #$A5A5
        bne     @d2bad
        inx
        inx
        bne     :-
        AXY8
        jsl     dg_pass_t
        bra     @d3
        .a16
        .i16
@d2bad: stx     dg_faddr
        AXY8
        lda     #^DG_DMA_A
        sta     dg_faddr + 2
        lda     [dg_faddr]
        sta     dg_fread
        lda     #$A5
        sta     dg_fwrote
        jsl     dg_fail_t
        jsl     dg_memfail
@d3:    ; D3: 4 KB copied up, then down (DEC), then WIDE (the odd bytes on D8-D15), each checked.
        TEST    "D3 COPIES: UP, DOWN (DEC), WIDE (D8-D15)"
        lda     #$33
        sta     dg_n
        sta     dg_n + 1
        jsr     pattern
        SETP    dg_p, DG_BUF
        SETP    dg_q, DG_DMA_B
        lda     #DMA_M2M
        ldx     #DMA_NONE
        jsr     d3_copy
        bcs     @d3end
        SETP    dg_p, DG_BUF + $FFF
        SETP    dg_q, DG_DMA_C + $FFF
        lda     #DMA_M2M | DMA_DEC
        ldx     #DMA_NONE
        jsr     d3_copy
        bcs     @d3end
        SETP    dg_p, DG_BUF
        SETP    dg_q, DG_DMA_B + $1000
        lda     #DMA_M2M
        ldx     #DMA_NONE | DMA_WIDE
        jsr     d3_copy
        bcs     @d3end
        jsl     dg_pass_t
        lda     #$80
        sta     dmaok
@d3end: ; D4: 4 KB of flash page 7 (ASPACE's FLASH) against the CPU's read through slot 0.
        TEST    "D4 A COPY FROM THE FLASH, PAGE 7, AGAINST SLOT 0"
        SETP    dg_p, PAGE_DIAG7 << 16
        SETP    dg_q, DG_DMA_C
        stz     dg_xlen
        lda     #>$1000
        sta     dg_xlen + 1
        lda     #DMA_SP_FLASH
        sta     f:DMA_ASPACE + DMA_B3
        lda     #0
        sta     f:DMA_DSPACE + DMA_B3
        lda     #DMA_M2M
        ldx     #DMA_NONE
        jsr     copy3_nosp
        lda     #0
        sta     f:DMA_DSPACE + DMA_B3
        sta     f:DMA_ASPACE + DMA_B3
        bcc     :+
        FAILS   "NO TERMINAL COUNT"
        bra     @d5
:       lda     #PAGE_DIAG7
        sta     f:NB_ROMPG0
        SETP    dg_p, ROM_SLOT0
        jsr     compare
        lda     #PAGE_MONITOR
        sta     f:NB_ROMPG0
        bcc     :+
        jsl     dg_fail_t
        jsl     dg_memfail
        bra     @d5
:       jsl     dg_pass_t
@d5:    jsr     d5_top
        ; D6: ABORT part way through a 64 KB copy (BURST 0: the CPU a cycle a transfer; on revision 5 the copy runs
        ; alongside the CPU, BURST or not), COUNT what was left.
        TEST    "D6 ABORT PART WAY: COUNT LEFT, NO TERMINAL COUNT"
        lda     #DMA_MASTER            ; BURST 0
        sta     f:DMA_CONTROL
        SETP    dg_p, DG_DMA_A
        SETP    dg_q, DG_DMA_B
        jsr     copy3_go               ; started, not waited for
        nop
        nop
        lda     #DMA_CH3
        sta     f:DMA_ABORT
        lda     #DMA_ON
        sta     f:DMA_CONTROL
        lda     f:DMA_COUNT + DMA_B3
        sta     dg_w
        lda     f:DMA_COUNT + DMA_B3 + 1
        sta     dg_w + 1
        lda     f:DMA_STATUS
        and     #DMA_CH3
        bne     @d6bad
        lda     f:DMA_ACTIVE
        and     #DMA_CH3
        bne     @d6bad
        lda     dg_w
        ora     dg_w + 1
        beq     @d6bad
        jsl     dg_pass_t
        bra     @d7
@d6bad: lda     dg_w + 1
        FAILH   "STOPPED WRONG: COUNT LEFT $"
        lda     #DMA_CH3
        sta     f:DMA_STATUS
@d7:    ; D7: 64 KB WIDE copied, timed: about 6.4 ms.
        TEST    "D7 64 KB WIDE, TIMED: "
        SETP    dg_p, DG_DMA_A
        SETP    dg_q, DG_DMA_B
        stz     dg_xlen
        stz     dg_xlen + 1
        jsr     stamp
        lda     #DMA_M2M
        ldx     #DMA_NONE | DMA_WIDE
        ldy     #0
        jsr     copy3
        php
        jsr     elapsed
        plp
        bcc     :+
        FAILS   "NO TERMINAL COUNT"
        bra     @end
:       jsr     us_of_v
        jsl     dg_dec
        DPUTS   " US"
        LIMIT   D7_CYC, D7_CYC / 5
        jsr     elapsed_again
        jsr     in_range
        bcc     :+
        FAILS   "NOT ABOUT 6.4 MS"
        bra     @end
:       jsl     dg_pass_t
@end:   jsr     dma_reset
        jml     dg_stage_end

D7_CYC          = 65536                ; 32,768 word transfers of two cycles each: 6.4 ms

; copy3_go: channel 3, 64 KB memory to memory from dg_p to dg_q, GO, not waited for.
copy3_go:
        ldx     #2
:       lda     dg_p,x
        sta     f:DMA_ADDR + DMA_B3,x
        lda     dg_q,x
        sta     f:DMA_DEST + DMA_B3,x
        dex
        bpl     :-
        lda     #0
        sta     f:DMA_COUNT + DMA_B3
        sta     f:DMA_COUNT + DMA_B3 + 1
        sta     f:DMA_ASPACE + DMA_B3
        sta     f:DMA_DSPACE + DMA_B3
        lda     #DMA_NONE
        sta     f:DMA_CARD + DMA_B3
        lda     #DMA_M2M
        sta     f:DMA_MODE + DMA_B3
        lda     #DMA_CH3
        sta     f:DMA_STATUS
        lda     #DMA_GO
        sta     f:DMA_CTRL + DMA_B3
        rts

; us_of_v: dg_v's cycles (kept in save, for elapsed_again) as microseconds: x 100 / 1,023 (10.23 cycles a us).
us_of_v:
        A16
        lda     dg_v
        sta     save
        lda     dg_v + 2
        sta     save + 2
        stz     dg_v
        stz     dg_v + 2
        ldx     #100
:       lda     dg_v
        clc
        adc     save
        sta     dg_v
        lda     dg_v + 2
        adc     save + 2
        sta     dg_v + 2
        dex
        bne     :-
        stz     dg_w                   ; / 1,023 by subtraction (the quotient below 65,536)
        stz     dg_w + 2
:       lda     dg_v
        sec
        sbc     #1023
        sta     dg_w + 2
        lda     dg_v + 2
        sbc     #0
        bcc     :+
        sta     dg_v + 2
        lda     dg_w + 2
        sta     dg_v
        inc     dg_w
        bra     :-
:       lda     dg_w
        sta     dg_v
        stz     dg_v + 2
        A8
        rts
elapsed_again:
        A16
        lda     save
        sta     dg_v
        lda     save + 2
        sta     dg_v + 2
        A8
        rts

; d3_copy: 4 KB from dg_p to dg_q by channel 3 (MODE A, CARD X), then compared with DG_BUF. Carry set at a failure,
; its line written.
d3_copy:
        stz     dg_xlen
        ldy     #>$1000
        sty     dg_xlen + 1
        ldy     #0
        jsr     copy3
        bcc     :+
        FAILS   "NO TERMINAL COUNT"
        sec
        rts
:       A16                            ; compared from the start: DEC's copy ended at its first byte
        lda     dg_q
        and     #$F000
        sta     dg_q
        A8
        SETP    dg_p, DG_BUF
        jsr     compare
        bcc     :+
        jsl     dg_fail_t
        jsl     dg_memfail
        sec
:       rts

; wrote_read: ": WROTE ww, READ rr" and the line's end.
wrote_read:
        DPUTS   ": WROTE $"
        lda     dg_fwrote
        jsl     dg_hex
        DPUTS   ", READ $"
        lda     dg_fread
        jsl     dg_hex
        jsl     dg_crlf
        rts

; dma_reset: every channel as /RESET leaves it (ADDR, COUNT, MODE, DEST 0; ASPACE, DSPACE 0; CARD its own), the
; master enable on.
dma_reset:
        lda     #DMA_ALL
        sta     f:DMA_ABORT
        sta     f:DMA_STATUS
        ldx     #0
        ldy     #0
:       lda     #0
        sta     f:DMA_ADDR,x
        sta     f:DMA_ADDR + 1,x
        sta     f:DMA_ADDR + 2,x
        sta     f:DMA_ASPACE,x
        sta     f:DMA_COUNT,x
        sta     f:DMA_COUNT + 1,x
        sta     f:DMA_MODE,x
        sta     f:DMA_CTRL,x
        sta     f:DMA_DEST,x
        sta     f:DMA_DEST + 1,x
        sta     f:DMA_DEST + 2,x
        sta     f:DMA_DSPACE,x
        phx
        tyx
        lda     f:card_reset,x
        plx
        sta     f:DMA_CARD,x
        txa
        clc
        adc     #DMA_BLOCK
        tax
        iny
        cpy     #8
        bne     :-
        lda     #0
        sta     f:DMA_IEN
        lda     #DMA_ON
        sta     f:DMA_CONTROL
        rts

; D5: the RAM under the top megabyte, by DSPACE's and ASPACE's RAM bit: each 64 KB block filled by DMA (its own
; byte), copied back into DG_DMA_A, checked by the CPU. The first block ($F00000, under the video card's aperture)
; first, and the CPU's view there read before and after: a /TOPRAM that is never pulled shows there, before any block
; under the I/O or the ROM is written.
d5_top: TEST    "D5 THE RAM UNDER THE TOP MEGABYTE, BY /TOPRAM"
        ldx     #15
:       lda     f:$F00000,x            ; the CPU's view of the first block
        sta     f:DG_SMALL + $20,x
        dex
        bpl     :-
        lda     #$F0
        sta     dg_bank
@blk:   lda     dg_bank                ; its byte: the bank XOR $5A
        eor     #$5A
        sta     f:DG_SMALL
        SETP    dg_p, DG_SMALL
        stz     dg_q
        stz     dg_q + 1
        lda     dg_bank
        sta     dg_q + 2
        stz     dg_xlen
        stz     dg_xlen + 1
        lda     #DMA_M2M | DMA_HOLD
        ldx     #DMA_NONE
        ldy     #0
        jsr     copy3_sp               ; DSPACE RAM
        bcc     * + 5
        jmp     @late
        lda     dg_bank
        cmp     #$F0
        bne     @back
        ldx     #15                    ; the CPU's view unchanged by it
:       lda     f:$F00000,x
        cmp     f:DG_SMALL + $20,x
        beq     * + 5
        jmp     @view
        dex
        bpl     :-
@back:  stz     dg_p                   ; back into DG_DMA_A, ASPACE RAM
        stz     dg_p + 1
        lda     dg_bank
        sta     dg_p + 2
        SETP    dg_q, DG_DMA_A
        lda     #DMA_M2M
        ldx     #DMA_NONE
        ldy     #$80                   ; ASPACE RAM
        jsr     copy3_sp
        bcc     * + 5
        jmp     @late
        lda     dg_bank
        eor     #$5A
        sta     dg_fwrote
        rep     #$10
        .i16
        ldx     #0
:       lda     f:DG_DMA_A,x
        cmp     dg_fwrote
        bne     @bad
        inx
        bne     :-
        sep     #$10
        .i8
        inc     dg_bank
        beq     * + 5
        jmp     @blk
        jsl     dg_pass_t
        rts
        .a8
        .i16
@bad:   sta     dg_fread
        stx     dg_faddr
        sep     #$10
        .i8
        lda     dg_bank
        sta     dg_faddr + 2
        jsl     dg_fail_t
        DPUTS   "      UNDER THE TOP MEGABYTE, BY DMA:"
        jsl     dg_crlf
        jsl     dg_memfail
        rts
@view:  FAILS   "THE CPU'S VIEW AT $F00000 CHANGED: /TOPRAM NOT PULLED"
        rts
@late:  FAILS   "NO TERMINAL COUNT"
        rts

; copy3_sp: copy3 with DSPACE RAM (Y 0) or ASPACE RAM (Y $80), the other the CPU's view. Both put back to 0 after.
copy3_sp:
        sta     dg_t
        tya
        bmi     @a
        lda     #DMA_SP_RAM
        sta     f:DMA_DSPACE + DMA_B3
        lda     #0
        sta     f:DMA_ASPACE + DMA_B3
        bra     @go
@a:     lda     #DMA_SP_RAM
        sta     f:DMA_ASPACE + DMA_B3
        lda     #0
        sta     f:DMA_DSPACE + DMA_B3
@go:    lda     dg_t
        jsr     copy3_nosp
        php
        lda     #0
        sta     f:DMA_ASPACE + DMA_B3
        sta     f:DMA_DSPACE + DMA_B3
        plp
        rts

; --- stage 12: storage, read only -------------------------------------------------------------------------------------
dg_stage12:
        lda     #12
        jsl     dg_stage_begin
        lda     #7
        sta     dg_mod
        lda     #7
        jsl     dg_probe
        bcs     :+
        TEST    "SD1 THE SD CARD MODULE"
        SKIPS   "NOT THERE"
        jmp     dk1
:       sta     pr_id                  ; (TEST's string takes A)
        TEST    "SD1 ID $72; A CARD PRESENT AND READY"
        lda     pr_id
        cmp     #SD_ID_V2
        beq     :+
        FAILH   "THE ID BYTE: $"
        jmp     dk1
:       lda     f:SD_STATUS
        and     #SD_PRESENT
        bne     :+
        SKIPS   "NO CARD IN THE SLOT"
        jmp     dk1
:       jsl     ms_start
:       lda     f:SD_STATUS
        and     #SD_READY
        bne     :+
        jsl     ms_late
        bcc     :-
        FAILS   "THE CARD DIDN'T START IN 1 S"
        jmp     dk1
:       jsl     dg_pass_t
        ; SD2: IDENTIFY, by the CPU through DATA, a byte a read.
        TEST    "SD2 IDENTIFY: TYPE, SIZE "
        jsr     sd_idle
        bcs     @late2
        lda     #SD_IDENTIFY
        sta     f:SD_CMD
        SETP    dg_q, DG_BUF
        jsr     sd_cpu
        bcc     :+
@late2: jsr     sd_fail
        jmp     dk1
:       ldx     #3
:       lda     f:DG_BUF,x
        sta     dg_v,x
        dex
        bpl     :-
        lda     dg_v
        ora     dg_v + 1
        ora     dg_v + 2
        ora     dg_v + 3
        sta     dg_t
        jsl     dg_dec
        DPUTS   " SECTORS"
        lda     f:DG_BUF + 5
        and     #$02
        beq     :+
        DPUTS   ", FAT"
:       stz     sd_wide
        lda     f:DG_BUF + 5
        and     #SD_IDENT_WORD
        beq     :+
        lda     #DMA_WIDE
        sta     sd_wide
        DPUTS   ", WORD PORT"
:       lda     f:DG_BUF + 4
        beq     :+
        cmp     #4
        bcs     :+
        lda     dg_t
        beq     :+
        jsl     dg_pass_t
        bra     @sd3
:       lda     f:DG_BUF + 4
        FAILH   "TYPE (1-3) $"
        jmp     dk1
@sd3:   ; SD3: LBA 0 three ways: the CPU through DATA, channel 0 in bytes, channel 0 WIDE.
        TEST    "SD3 LBA 0: THE CPU, DMA IN BYTES, DMA WIDE, ALIKE"
        jsr     sd_read0
        bcc     * + 5
        jmp     @sdfail
        SETP    dg_q, DG_SEC
        jsr     sd_cpu
        bcc     * + 5
        jmp     @sdfail
        jsr     sd_read0
        bcc     * + 5
        jmp     @sdfail
        SETP    dg_q, DG_SEC + $200
        lda     #DMA_MOD_SD
        jsr     sd_dma
        bcc     * + 5
        jmp     @sdfail
        lda     sd_wide
        beq     :+
        jsr     sd_read0
        bcc     * + 5
        jmp     @sdfail
        SETP    dg_q, DG_SEC + $400
        lda     #DMA_MOD_SD | DMA_WIDE
        jsr     sd_dma
        bcs     @sdfail
:       SETP    dg_p, DG_SEC
        SETP    dg_q, DG_SEC + $200
        lda     #<$200
        sta     dg_xlen
        lda     #>$200
        sta     dg_xlen + 1
        jsr     compare
        bcs     @sdcmp
        lda     sd_wide
        beq     :+
        SETP    dg_q, DG_SEC + $400
        jsr     compare
        bcs     @sdcmp
:       jsl     dg_pass_t
        bra     @sd4
@sdcmp: jsl     dg_fail_t
        DPUTS   "      THE READS DISAGREE, AT"
        jsl     dg_crlf
        jsl     dg_memfail
        jmp     dk1
@sdfail:
        jsr     sd_fail
        jmp     dk1
@sd4:   ; SD4: 64 KB by channel 0 WIDE (or bytes), timed.
        TEST    "SD4 64 KB READ, TIMED: "
        lda     f:DG_BUF + 2           ; 128 sectors or more
        ora     f:DG_BUF + 3
        bne     :+
        lda     f:DG_BUF + 1
        bne     :+
        lda     f:DG_BUF
        bmi     :+
        SKIPS   "THE CARD HAS FEWER THAN 128 SECTORS"
        jmp     dk1
:       jsr     stamp
        lda     #128
        jsr     sd_read
        bcc     * + 5
        jmp     @sdfail
        SETP    dg_q, DG_DMA_A
        lda     #DMA_MOD_SD
        ora     sd_wide
        stz     dg_xlen
        stz     dg_xlen + 1
        jsr     sd_dma_n
        bcc     * + 5
        jmp     @sdfail
        jsr     elapsed
        jsr     us_of_v                ; KB a second: 64 x 1,000,000 / us
        A16
        lda     dg_v
        sta     dg_t
        lda     #.loword(64000000)
        sta     dg_v
        lda     #.hiword(64000000)
        sta     dg_v + 2
        stz     dg_w
        stz     dg_w + 2
:       lda     dg_v                   ; (by subtraction: below 65,536 KB a second)
        sec
        sbc     dg_t
        sta     dg_w + 2
        lda     dg_v + 2
        sbc     #0
        bcc     :+
        sta     dg_v + 2
        lda     dg_w + 2
        sta     dg_v
        inc     dg_w
        bne     :-
:       lda     dg_w
        sta     dg_v
        stz     dg_v + 2
        A8
        jsl     dg_dec
        DPUTS   " KB A SECOND"
        jsl     dg_info_t
dk1:    lda     #0
        sta     f:SD_CTRL
        TEST    "DK1 THE DISK II: ITS ID BYTE"
        lda     #$0C
        jsl     dg_probe
        bcs     :+
        SKIPS   "NOT THERE"
        jml     dg_stage_end
:       cmp     #DISK2_ID_V1
        beq     :+
        FAILH   "THE ID BYTE: $"
        jml     dg_stage_end
:       jsl     dg_pass_t
        jml     dg_stage_end

; sd_idle: BUSY clear within 1 s: carry clear, else set.
sd_idle:
        jsl     ms_start
:       lda     f:SD_STATUS
        and     #SD_BUSY
        beq     :+
        jsl     ms_late
        bcc     :-
        rts
:       clc
        rts

; sd_cpu: a sector at DATA (the command just given) read by the CPU, a byte a read, to [dg_q]. Carry set: it didn't
; come within 1 s, or ERR.
sd_cpu: jsl     ms_start
:       lda     f:SD_STATUS
        and     #SD_DATA_READY | SD_ERR
        bne     :+
        jsl     ms_late
        bcc     :-
        rts
:       and     #SD_ERR
        beq     :+
        sec
        rts
:       rep     #$10
        .i16
        ldy     #0
:       lda     f:SD_DATA
        sta     [dg_q],y
        iny
        cpy     #SECTOR_SIZE
        bne     :-
        sep     #$10
        .i8
        jmp     sd_idle

; sd_read0: READ of LBA 0, one sector, unit 0 (the whole card). sd_read: of A sectors from LBA 0. Carry set: the card
; stayed busy.
sd_read0:
        lda     #1
sd_read:
        pha
        jsr     sd_idle
        pla
        bcs     :+
        sta     f:SD_COUNT
        lda     #0
        sta     f:SD_COUNT + 1
        sta     f:SD_UNIT
        sta     f:SD_LBA
        sta     f:SD_LBA + 1
        sta     f:SD_LBA + 2
        sta     f:SD_LBA + 3
        lda     #SD_READ
        sta     f:SD_CMD
        clc
:       rts

; sd_dma: one sector by channel 0 (CARD A) to [dg_q]; sd_dma_n: dg_xlen bytes. CTRL's DMA set for it, then cleared.
; Carry set: no terminal count in 1 s, or ERR.
sd_dma: pha
        lda     #<SECTOR_SIZE
        sta     dg_xlen
        lda     #>SECTOR_SIZE
        sta     dg_xlen + 1
        pla
sd_dma_n:
        sta     f:DMA_CARD + DMA_B0
        ldx     #2
:       lda     dg_q,x
        sta     f:DMA_ADDR + DMA_B0,x
        dex
        bpl     :-
        lda     #0
        sta     f:DMA_ASPACE + DMA_B0
        lda     dg_xlen
        sta     f:DMA_COUNT + DMA_B0
        lda     dg_xlen + 1
        sta     f:DMA_COUNT + DMA_B0 + 1
        lda     #DMA_DEMAND_IN
        sta     f:DMA_MODE + DMA_B0
        lda     #DMA_CH0
        sta     f:DMA_STATUS
        lda     #DMA_ENABLE
        sta     f:DMA_CTRL + DMA_B0
        lda     #SD_CTRL_DMA
        sta     f:SD_CTRL
        lda     #DMA_CH0
        jsr     tc_of
        php
        lda     #0
        sta     f:SD_CTRL
        lda     #DMA_MOD_SD
        sta     f:DMA_CARD + DMA_B0
        plp
        bcs     :+
        jsr     sd_idle
        bcs     :+
        lda     f:SD_STATUS
        and     #SD_ERR
        cmp     #1
:       rts

; sd_fail: the test's FAIL, with the card's ERROR.
sd_fail:
        jsl     dg_fail_t
        lda     f:SD_STATUS
        and     #SD_ERR
        bne     :+
        DPUTS   "      THE CARD DIDN'T ANSWER IN 1 S"
        jsl     dg_crlf
        rts
:       lda     f:SD_ERROR
        DETAILH "THE CARD'S ERROR $"
        lda     #SD_CTRL_RESET
        sta     f:SD_CTRL
        lda     #0
        sta     f:SD_CTRL
        rts

; --- stage 13: USB, serial and the panel -----------------------------------------------------------------------------
dg_stage13:
        lda     #13
        jsl     dg_stage_begin
        ; U1, U2: the USB card.
        lda     #$0B
        jsl     dg_probe
        bcs     :+
        TEST    "U1 THE USB CARD"
        SKIPS   "NOT THERE"
        jmp     sr1
:       sta     pr_id                  ; (TEST's string takes A)
        TEST    "U1 ID $B2-$BF"
        lda     pr_id
        CARD_AT_LEAST USB_ID_V2        ; (BIOS 0.11: $B2 or a later revision)
        bcc     :+
        lda     pr_id
        FAILH   "THE ID BYTE: $"
        jmp     sr1
:       jsl     dg_pass_t
        TEST    "U1 DEVICES $"
        lda     f:USB_DEVICES
        jsl     dg_hex
        DPUTS   ", PADS $"
        lda     f:USB_PADS
        jsl     dg_hex
        jsl     dg_info_t
        TEST    "U2 THE PADDLES SETTLE: TWO READS 20 MS APART"
        jsr     paddles
        ldx     #3
:       lda     dg_t,x
        sta     dg_u,x
        dex
        bpl     :-
        lda     #20
        sta     dg_n
        stz     dg_n + 1
        jsl     dg_wait_ms
        jsr     paddles
        ldx     #3
:       lda     dg_t,x
        cmp     dg_u,x
        bne     :+
        dex
        bpl     :-
        jsl     dg_pass_t
        bra     sr1
:       FAILS   "A PADDLE READ DIFFERENTLY"
sr1:    ; SR1-SR3: the serial card, its VIA, COM2.
        lda     #6
        jsl     dg_probe
        bcs     :+
        TEST    "SR1 THE SERIAL CARD"
        SKIPS   "NOT THERE"
        jmp     c1
:       sta     pr_id                  ; (TEST's string takes A)
        TEST    "SR1 ID $61"
        lda     pr_id
        cmp     #SER_ID_V1
        beq     :+
        FAILH   "THE ID BYTE: $"
        jmp     c1
:       jsl     dg_pass_t
        jsr     via_timers
        jsr     com2_loop
c1:     ; C1, C2: the Console card.
        lda     #$0E
        jsl     dg_probe
        bcs     :+
        TEST    "C1 THE CONSOLE CARD"
        SKIPS   "NOT THERE"
        jml     dg_stage_end
:       sta     pr_id                  ; (TEST's string takes A)
        TEST    "C1 ID $E2"
        lda     pr_id
        cmp     #CONSOLE_ID_V2
        beq     :+
        FAILH   "THE ID BYTE: $"
        jml     dg_stage_end
:       jsl     dg_pass_t
        TEST    "C1 THE SWITCHES $"
        lda     f:CONSOLE_SWR + 2
        jsl     dg_hex
        lda     f:CONSOLE_SWR + 1
        jsl     dg_hex
        lda     f:CONSOLE_SWR
        jsl     dg_hex
        DPUTS   ", PANEL $"
        lda     f:CONSOLE_PANEL
        jsl     dg_hex
        jsl     dg_info_t
        TEST    "C2 A WALKING BIT ON THE LIGHTS, 0.2 S A STEP"
        lda     #1
:       jsl     dg_lights
        pha
        lda     #200
        sta     dg_n
        stz     dg_n + 1
        jsl     dg_wait_ms
        pla
        asl     a
        bne     :-
        lda     #13
        jsl     dg_lights
        jsl     dg_info_t
        jml     dg_stage_end

; paddles: PTRIG, 5 ms for the timers to run out, PADDLE0-3 into dg_t.
paddles:
        lda     f:USB_PTRIG
        lda     #5
        sta     dg_n
        stz     dg_n + 1
        jsl     dg_wait_ms
        ldx     #3
:       lda     f:USB_PADDLE0,x
        sta     dg_t,x
        dex
        bpl     :-
        rts

; SR2: the VIA's timers 1 and 2 (they count PHI2, the native cycles): each started from $FFFF, then over its run
; every counter bit seen both 1 and 0, and its count across a known stretch against TBSUB's in the same millisecond.
via_timers:
        TEST    "SR2 THE VIA'S TIMERS 1 AND 2: EVERY BIT; THE RATE"
        lda     #0
        sta     f:VIA_ACR              ; timer 1 one-shot, timer 2 counting PHI2
        ldx     #0                     ; X: the timer's register offset, 0 timer 1 ($04), 4 timer 2 ($08)
@timer: jsr     via_start
        stz     dg_t                   ; the OR of the counter's bytes seen, then the AND
        stz     dg_t + 1
        lda     #$FF
        sta     dg_u
        sta     dg_u + 1
        rep     #$10
        .i16
        ldy     #12000                 ; some 12,000 samples, past the counter's 65,536 cycles
@samp:  lda     f:VIA_T1CL,x           ; (16-bit X: the same offset)
        pha
        ora     dg_t
        sta     dg_t
        pla
        and     dg_u
        sta     dg_u
        lda     f:VIA_T1CH,x
        pha
        ora     dg_t + 1
        sta     dg_t + 1
        pla
        and     dg_u + 1
        sta     dg_u + 1
        tya                            ; one cycle more on odd samples, so they fall on every phase
        lsr     a
        bcc     :+
:       dey
        bne     @samp
        sep     #$10
        .i8
        lda     dg_t                   ; the low byte both ways; the high byte the same
        and     dg_t + 1
        cmp     #$FF
        bne     @bits
        lda     dg_u
        ora     dg_u + 1
        bne     @bits
        ; The rate: counter and TBSUB latched at either end of a stretch, inside one millisecond.
        jsr     via_rate
        bcs     @rate
        inx
        inx
        inx
        inx
        cpx     #8
        bne     @timer
        jsl     dg_pass_t
        rts
@bits:  jsl     dg_fail_t
        jsr     timer_n
        DPUTS   ": BITS SEEN 1 $"
        lda     dg_t + 1
        jsl     dg_hex
        lda     dg_t
        jsl     dg_hex
        DPUTS   ", SEEN 0 $"
        lda     dg_u + 1
        eor     #$FF
        jsl     dg_hex
        lda     dg_u
        eor     #$FF
        jsl     dg_hex
        jsl     dg_crlf
        rts
@rate:  jsl     dg_fail_t
        jsr     timer_n
        DPUTS   ": "
        lda     dg_w + 1
        jsl     dg_hex
        lda     dg_w
        jsl     dg_hex
        DPUTS   " COUNTS IN $"
        lda     dg_m + 1
        jsl     dg_hex
        lda     dg_m
        jsl     dg_hex
        DPUTS   " CYCLES"
        jsl     dg_crlf
        rts
timer_n:
        DPUTS   "      TIMER "
        txa
        lsr     a
        lsr     a
        clc
        adc     #'1'
        jsl     dg_putc
        rts

; via_start: timer X ($00 timer 1, $04 timer 2) from $FFFF, one-shot.
via_start:
        lda     #$FF
        sta     f:VIA_T1CL,x
        sta     f:VIA_T1CH,x           ; (timer 2's high byte too: written, it starts)
        rts

; via_rate: the timer restarted, then twice: its counter (high, low, high again) and the timebase; the counts
; between (dg_w) against TBSUB's (dg_m), within 16. Carry set if they differ, or no stretch fell inside a millisecond
; in 16 tries.
via_rate:
        lda     #16
        sta     cnt
@try:   jsr     via_start
        jsr     via_snap
        A16
        lda     dg_v
        sta     dg_w
        lda     dg_v + 2
        sta     dg_m
        A8
        lda     dg_ms
        sta     dg_n
        ldy     #0                     ; a stretch: some 1,300 cycles
:       dey
        bne     :-
        jsr     via_snap
        lda     dg_ms
        cmp     dg_n
        bne     @again                 ; a tick between: once more
        A16
        lda     dg_w                   ; the timer counts down, TBSUB up
        sec
        sbc     dg_v
        sta     dg_w
        lda     dg_v + 2
        sec
        sbc     dg_m
        sta     dg_m
        sec
        sbc     dg_w
        bpl     :+
        eor     #$FFFF
        inc     a
:       cmp     #16
        A8
        rts                            ; carry set: 16 or more apart
@again: dec     cnt
        bne     @try
        sec
        rts

; via_snap: timer X's counter (dg_v, 16 bits) and TBSUB (dg_v + 2), MS0 in dg_ms: the timebase latched between the
; counter's two halves' reads (the high read again: a borrow between them means the low byte wrapped).
via_snap:
        lda     f:VIA_T1CH,x
        sta     dg_v + 1
        lda     f:VIA_T1CL,x
        sta     dg_v
        lda     f:NB_MS0
        sta     dg_ms
        lda     f:NB_TBSUBL
        sta     dg_v + 2
        lda     f:NB_TBSUBH
        sta     dg_v + 3
        lda     f:VIA_T1CH,x
        cmp     dg_v + 1
        beq     :+
        bit     dg_v                   ; the low byte wrapped between the reads: before the low's read (it reads
        bpl     :+                     ;   high, $80 or more) the new high is its; after (low) the first is
        sta     dg_v + 1
:       rts

; SR3: COM2 in its internal loopback at 115,200 baud, 256 bytes, then put back as it was. COM1 is never touched.
com2_loop:
        TEST    "SR3 COM2 IN LOOPBACK, 115,200 BAUD, 256 BYTES"
        lda     f:COM2 + UART_LCR
        sta     save
        lda     f:COM2 + UART_MCR
        sta     save + 1
        lda     f:COM2 + UART_IER
        sta     save + 2
        lda     #UART_LCR_DLAB
        sta     f:COM2 + UART_LCR
        lda     f:COM2 + UART_DLL
        sta     save + 3
        lda     f:COM2 + UART_DLM
        sta     save + 4
        lda     #1                     ; 1,843,200 / 16 / 1
        sta     f:COM2 + UART_DLL
        lda     #0
        sta     f:COM2 + UART_DLM
        lda     #UART_LCR_8N1
        sta     f:COM2 + UART_LCR
        lda     #0
        sta     f:COM2 + UART_IER
        lda     #UART_FCR_ON | UART_FCR_RXRST | UART_FCR_TXRST
        sta     f:COM2 + UART_FCR
        lda     #UART_MCR_LOOP
        sta     f:COM2 + UART_MCR
        ldx     #0
@byte:  txa
        sta     f:COM2 + UART_THR
        jsl     ms_start
:       lda     f:COM2 + UART_LSR
        and     #UART_LSR_DR
        bne     :+
        jsl     ms_late
        bcc     :-
        stx     dg_fwrote
        jsr     com2_back
        FAILS   "A BYTE DIDN'T COME BACK IN 1 S"
        rts
:       lda     f:COM2 + UART_RBR
        sta     dg_fread
        stx     dg_fwrote
        cpx     dg_fread
        bne     @bad
        inx
        bne     @byte
        jsr     com2_back
        jsl     dg_pass_t
        rts
@bad:   jsr     com2_back
        jsl     dg_fail_t
        DPUTS   "      SENT"
        jmp     wrote_read_sent
com2_back:
        lda     #UART_LCR_DLAB
        sta     f:COM2 + UART_LCR
        lda     save + 3
        sta     f:COM2 + UART_DLL
        lda     save + 4
        sta     f:COM2 + UART_DLM
        lda     save
        sta     f:COM2 + UART_LCR
        lda     save + 2
        sta     f:COM2 + UART_IER
        lda     save + 1
        sta     f:COM2 + UART_MCR
        lda     #UART_FCR_ON | UART_FCR_RXRST | UART_FCR_TXRST
        sta     f:COM2 + UART_FCR
        rts
wrote_read_sent:
        DPUTS   " $"
        lda     dg_fwrote
        jsl     dg_hex
        DPUTS   ", RECEIVED $"
        lda     dg_fread
        jsl     dg_hex
        jsl     dg_crlf
        rts

; --- stage 14: the interactive tests ---------------------------------------------------------------------------------
; Only with DG_ASK (switch 16, the monitor's T A). Each waits up to 10 s for what it asks; Y or N answers those that
; need a person's word; Esc skips the rest.
dg_stage14:
        lda     #14
        jsl     dg_stage_begin
        lda     dg_opt
        and     #DG_ASK
        bne     :+
        TEST    "THE INTERACTIVE TESTS"
        SKIPS   "NOT ASKED FOR (SWITCH 16, OR THE MONITOR'S T A)"
        jml     dg_stage_end
:       jsr     flush
        ; The USB keyboard.
        lda     #$0B
        jsl     dg_probe
        bcs     * + 5
        jmp     @bp
        TEST    "I1 A KEY ON THE USB KEYBOARD"
        jsr     ask_line
        DPUTS   "PRESS A KEY ON THE USB KEYBOARD"
        jsl     dg_crlf
        jsl     ms_start
        lda     #10
        sta     cnt
:       lda     f:USB_KEY
        bmi     @key
        jsl     ms_late
        bcc     :-
        jsl     ms_start
        dec     cnt
        bne     :-
        TEST    "I1 A KEY ON THE USB KEYBOARD"
        FAILS   "NONE IN 10 S"
        bra     @spkr
@key:   sta     f:USB_KEYCLR
        TEST    "I1 A KEY ON THE USB KEYBOARD"
        jsl     dg_pass_t
@spkr:  ; The speaker: 1 kHz for a second through SPKR, then asked.
        TEST    "I2 THE SPEAKER, 1 KHZ FOR 1 S"
        jsr     ask_line
        DPUTS   "LISTEN"
        jsl     dg_crlf
        rep     #$10
        .i16
        ldx     #2000                  ; a toggle every 0.5 ms
:       lda     f:USB_SPKR
        jsr     half_ms
        dex
        bne     :-
        sep     #$10
        .i8
        jsr     yes_no
        ; The sound card's tones, if stage 10 found it up: 500 Hz, 1 kHz and 2 kHz, 0.3 s each, then asked.
        bit     snd_ok
        bmi     :+
        jmp     @bp
:
        TEST    "I4 THE SOUND CARD: 500 HZ, 1 KHZ, 2 KHZ, 0.3 S EACH"
        jsr     ask_line
        DPUTS   "LISTEN"
        jsl     dg_crlf
        lda     #10
        sta     dg_mod
        jsr     p_open
        jsr     p_reset
        ldx     #0
@tone:  phx
        lda     f:tones,x
        sta     f:DG_CMD + DP_CR_ARGS
        lda     f:tones + 1,x
        sta     f:DG_CMD + DP_CR_ARGS + 1
        ldx     #DP_CR_ARGS - 1        ; BEEP's header, its length and volume (the pitch just set)
:       lda     f:c_tone,x
        sta     f:DG_CMD,x
        dex
        bpl     :-
        ldx     #2
:       lda     f:c_tone + DP_CR_ARGS + 2,x
        sta     f:DG_CMD + DP_CR_ARGS + 2,x
        dex
        bpl     :-
        SETP    dg_q, DG_CMD
        jsr     p_reply
        bcs     :+
        lda     #SOUND_EV_BEEP_DONE    ; its end
        jsr     p_until
:       plx
        inx
        inx
        cpx     #6
        bne     @tone
        jsr     p_reset
        jsr     yes_no
@bp:    ; The breakpoint: armed for a read at DG_BP_ADDR, the read halts the CPU until CONT; then HIT, LADDR, LDATA.
        lda     #$0E
        jsl     dg_probe
        bcs     :+
        jml     dg_stage_end
:       TEST    "I3 THE BREAKPOINT: PRESS CONT WHEN THE CPU HALTS"
        jsl     dg_crlf
        lda     #$C3
        sta     f:DG_BP_ADDR
        lda     #CONSOLE_ST_HIT
        sta     f:CONSOLE_STATUS
        lda     #<DG_BP_ADDR
        sta     f:CONSOLE_BPADDR
        lda     #>DG_BP_ADDR
        sta     f:CONSOLE_BPADDR + 1
        lda     #^DG_BP_ADDR
        sta     f:CONSOLE_BPADDR + 2
        lda     #CONSOLE_BP_ENABLE | CONSOLE_BP_READ
        sta     f:CONSOLE_BPCTRL
        lda     f:DG_BP_ADDR           ; halts here until CONT
        lda     #0
        sta     f:CONSOLE_BPCTRL
        TEST    "I3 THE BREAKPOINT: HIT, LADDR, LDATA"
        lda     f:CONSOLE_STATUS
        and     #CONSOLE_ST_HIT
        beq     @bpbad
        lda     f:CONSOLE_LADDR
        cmp     #<DG_BP_ADDR
        bne     @bpbad
        lda     f:CONSOLE_LADDR + 1
        cmp     #>DG_BP_ADDR
        bne     @bpbad
        lda     f:CONSOLE_LADDR + 2
        cmp     #^DG_BP_ADDR
        bne     @bpbad
        lda     f:CONSOLE_LDATA
        cmp     #$C3
        bne     @bpbad
        lda     #CONSOLE_ST_HIT
        sta     f:CONSOLE_STATUS
        jsl     dg_pass_t
        jml     dg_stage_end
@bpbad: jsl     dg_fail_t
        DPUTS   "      STATUS $"
        lda     f:CONSOLE_STATUS
        jsl     dg_hex
        DPUTS   ", LADDR $"
        lda     f:CONSOLE_LADDR + 2
        jsl     dg_hex
        lda     f:CONSOLE_LADDR + 1
        jsl     dg_hex
        lda     f:CONSOLE_LADDR
        jsl     dg_hex
        DPUTS   ", LDATA $"
        lda     f:CONSOLE_LDATA
        jsl     dg_hex
        jsl     dg_crlf
        lda     #CONSOLE_ST_HIT
        sta     f:CONSOLE_STATUS
        jml     dg_stage_end

tones:      .word   500, 1000, 2000
c_tone:     CMD     SOUND_BEEP, $C5, 5
            .word   0                  ; the pitch (tones')
            .word   300                ; 0.3 s
            .byte   0                  ; the default volume

CONSOLE_ST_HIT    = $02                ; STATUS: the breakpoint matched (write 1 to clear)
CONSOLE_BP_ENABLE = $01                ; BPCTRL: armed
CONSOLE_BP_READ   = $04                ;   on a read of BPADDR (no NMI bit: the CPU halts until CONT)

; half_ms: 0.5 ms by TBSUB's... simply by cycles: DG_CYC_MS / 2 in a counted loop (5 cycles a turn). X kept (16).
        .i16
half_ms:
        phx
        ldx     #DG_CYC_MS / 2 / 5
:       dex
        bne     :-
        plx
        rts
        .i8

; flush: the keys already waiting, gone.
flush:  jsl     dg_key
        bcs     flush
        rts

; ask_line: a line on COM1 for a question: indented.
ask_line:
        jsl     dg_crlf
        DPUTS   "      "
        rts

; yes_no: "Y OR N?" and the answer (10 s): the test's PASS for Y, FAIL for N, SKIP for none or Esc.
yes_no: TEST    "      Y OR N? "
        jsl     ms_start
        lda     #10
        sta     cnt
@wait:  jsl     dg_key
        bcs     @got
        jsl     ms_late
        bcc     @wait
        jsl     ms_start
        dec     cnt
        bne     @wait
        SKIPS   "NO ANSWER"
        rts
@got:   and     #$DF
        cmp     #'Y'
        bne     :+
        jsl     dg_pass_t
        rts
:       cmp     #'N'
        bne     :+
        jsl     dg_fail_t
        rts
:       SKIPS   "SKIPPED"
        rts

; --- the end: what the run changed, put back as /RESET leaves it ----------------------------------------------------
dg_restore7:
        sei
        lda     #0
        sta     f:NB_MIRCTL
        sta     f:NB_ROMCTL
        lda     #NB_TB_MSF | NB_TB_OVR
        sta     f:NB_TBCTL
        lda     #1                     ; TBDIV: 1, the plain tick
        sta     f:NB_TBDIVL
        lda     #0
        sta     f:NB_TBDIVH
        lda     #PAGE_MONITOR
        sta     f:NB_ROMPG0
        jsr     dma_reset
        lda     #$70                   ; CONTROL as /RESET leaves it: DMA off
        sta     f:DMA_CONTROL
        lda     #$7F
        sta     f:VIA_IER
        lda     #0
        sta     f:VIA_ACR
        sta     f:SD_CTRL
        lda     #$0E                   ; the Console card: lights, breakpoint
        jsl     dg_probe
        bcc     :+
        lda     #0
        sta     f:CONSOLE_CTRL
        sta     f:CONSOLE_BPCTRL
        lda     #CONSOLE_ST_HIT
        sta     f:CONSOLE_STATUS
:       ldx     #0                     ; each protocol card: FREEALL, then CTRL's RESET
@card:  stx     dg_mod
        txa
        jsl     dg_probe
        bcc     @next
        jsr     p_open
        ldy     #DP_MAGIC
        lda     [dg_blk],y
        cmp     #<DP_MAGIC_V
        bne     @next
        iny
        lda     [dg_blk],y
        cmp     #>DP_MAGIC_V
        bne     @next
        ldy     #DP_STATUS
        lda     [dg_blk],y
        and     #DP_ST_READY
        beq     :+
        jsr     p_reset
        CALL    c_freeall
:       jsr     p_reset
@next:  ldx     dg_mod
        inx
        cpx     #15
        bne     @card
        stz     scr_on
        rtl

; --- the flash's sums: romsums.py writes them here, page 7 + $FFC0, 12 pages of 4 bytes ------------------------------
        .segment "DGSUMS"
dg_sums:
        .res    12 * 4, $FF
