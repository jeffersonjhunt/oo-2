; diag6.s: flash page 6, in slot 1 ($FD0000) while the diagnostics run: the entry, stages 0-6, the run's driver and
; the report (hw/diag.md; diag.inc).
;
; Stages 0-2 need no RAM (diag.inc): stage 0 quiets the machine, stage 1 sums the flash's pages through slot 0 against
; page 7's table, stage 2 turns the boot shadow off and proves bank 0's system area and a direct page and stack. A
; failure there that stops the run goes to dg_fatal, which says so on COM1 and blinks the lights for ever. Then the
; run: stages 3-6 here (the CPU and the data lines, the address lines, address in address, the march), 7-14 in page
; 7, 15 the summary here; the loop from stage 3, or the end, which waits for a key and starts the BIOS afresh.
;
; The memory stages' inner loops (the kernels) run from bank 0's $FB00-$FF7F, copied there from this page, so the
; ROM's wait state isn't on every fetch: they are a few hundred bytes, and stage 2 proved that RAM with the system area.

        .include "diag.inc"

        .export diag_start, dg_run_stage3

; --- the diagnostics' direct page, from $40 ($00-$3F are the core's: putc, puts, the screen, ms_start) ----------------
        .segment "DGZP": zeropage
dg_opt:         .res    1              ; DG_ASK, DG_LOOP, DG_FULL
dg_flags:       .res    1              ; DF_*: what stages 1 and 2 found
dg_cand:        .res    2              ; the direct page's and stack's base (bank 0)
dg_pass:        .res    2              ; the pass, from 1
dg_stage:       .res    1              ; the stage running
dg_res:         .res    16             ; each stage's result, DR_*
dg_nfail:       .res    1              ; stages failed this pass
dg_sfail:       .res    1              ; this stage's tests: failed,
dg_sskip:       .res    1              ;   skipped,
dg_spass:       .res    1              ;   and passed
dg_fstage:      .res    1              ; the first memory failure this pass, for the screen: its stage (0 none)
dg_faddr:       .res    3              ; a memory failure: where,
dg_fread:       .res    1              ;   what was read,
dg_fwrote:      .res    1              ;   and what was written
dg_fset:        .res    1              ; bit 7: the screen's failure line is taken
dg_col:         .res    1              ; the line's column (for the dots)
dg_out:         .res    1              ; DO_COM, DO_BOTH, DO_SCREEN
dg_cards:       .res    2              ; bit n: a card answers in module n (its ID read twice)
dg_parts:       .res    1              ; bit p: RAM part p doesn't answer
dg_memok:       .res    1              ; 0: stages 3-4 found the addressing wrong, so 5 and 6 don't run
dg_hz:          .res    4              ; NB7's measured clock
dg_t:           .res    4              ; scratch
dg_u:           .res    4
dg_p:           .res    3              ; long pointers
dg_q:           .res    3
dg_kstart:      .res    2              ; a kernel's words: from kstart,
dg_kend:        .res    2              ;   to kend (0: the bank's end),
dg_kr:          .res    2              ;   what it reads,
dg_kw:          .res    2              ;   what it writes,
dg_kpat:        .res    2              ;   address in address's pattern
dg_bank:        .res    1              ; the bank a kernel runs in
dg_n:           .res    2              ; counters
dg_m:           .res    2
dg_mod:         .res    1              ; a protocol card's module
dg_blk:         .res    3              ;   its block
dg_head:        .res    2              ;   the command ring's head as written
dg_tail:        .res    2              ;   the event ring's tail as written
dg_rec:         .res    2              ;   a record's length
dg_cls:         .res    1              ;   the class it should have
dg_irqn:        .res    1              ; NB3's vectored IRQs taken
dg_s:           .res    2              ; S kept across emulation mode
dg_scr:         .res    1              ; bit 7: the screen is up
dg_crc:         .res    4              ; a CRC-32
dg_ms:          .res    4              ; the timebase: milliseconds,
dg_sub:         .res    2              ;   and the cycles into one
dg_v:           .res    4              ; dg_dec's number; scratch
dg_w:           .res    4
dg_ch:          .res    1              ; a DMA channel's register offset (DMA_Bn)
dg_xlen:        .res    2              ; a transfer's bytes
dg_name:        .res    3              ; a protocol card's name, for its lines
dg_kfn:         .res    2              ; the kernel to run (its bank 0 address)
dg_dir:         .res    1              ; bit 7: down
dg_first:       .res    1              ; the banks a memory stage covers
dg_last:        .res    1
dg_fsave:       .res    5              ; the pass's first memory failure, for the screen
        .assert spl_on < $40, lderror, "the core's direct page variables must stay below $40"

; --- the page's header, and the entry ----------------------------------------------------------------------------
        .segment "DIAG6"
dg6_head:
        .byte   "OO2DIAG6", DG_MAJOR, DG_MINOR, BIOS_MAJOR, BIOS_MINOR, 0, 0, 0, 0
        .assert * = DG_ENTRY, lderror, "page 6's entry must be at DG_ENTRY"
        jml     diag_start

; --- no RAM: macros and dg_fatal ------------------------------------------------------------------------------------

; A to COM1, no RAM: B holds it while the transmitter is waited for.
.macro NPUTC
        .local w
        xba
w:      lda     f:COM1 + UART_LSR
        and     #UART_LSR_THRE
        beq     w
        xba
        sta     f:COM1 + UART_THR
.endmacro

; The 0-ended string at `str` to COM1, no RAM: X (16 bits) its index.
.macro NPUTS str
        .local l, d
        ldx     #0
l:      lda     f:str,x
        beq     d
        NPUTC
        inx
        bra     l
d:
.endmacro

; A as two hex digits to COM1, no RAM: Y keeps A meanwhile.
.macro NHEX
        .local la, lb
        tay
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     #10
        bcc     la
        adc     #6
la:     adc     #'0'
        NPUTC
        tya
        and     #$0F
        cmp     #10
        bcc     lb
        adc     #6
lb:     adc     #'0'
        NPUTC
.endmacro

; A flag of stage 1's or 2's into S's high byte (A 16 bits meanwhile).
.macro SFLAG bits
        rep     #$20
        .a16
        tsc
        ora     #(bits) << 8
        tcs
        sep     #$20
        .a8
.endmacro

; The stage on the lights (the Console card's DISPLAY, CTRL's SHOW set in stage 0): no card, and nothing answers.
.macro NLIGHT n
        lda     #n
        sta     f:CONSOLE_DISPLAY
.endmacro

; A RAM test with no RAM: walking 1s and 0s through each byte, then March C- (00 and FF), over `size` bytes of bank 0
; from D. A 8 bits, X and Y 16. On a failure, on to `bad` with A the bits wrong and X the byte's address.
.macro NRAMTEST size, bad
        .local w1, w0, e1, e2, e3, e4, e5, e6, lf
        rep     #$20
        .a16
        tdc
        tax
        sep     #$20
        .a8
        ldy     #size
w1:     lda     #$01                   ; walking 1s, then 0s, each read back
:       sta     f:$000000,x
        cmp     f:$000000,x
        beq     * + 5
        jmp     lf
        asl     a
        bne     :-
        lda     #$FE
:       sta     f:$000000,x
        cmp     f:$000000,x
        beq     * + 5
        jmp     lf
        sec
        rol     a
        bcs     :-
        inx
        dey
        bne     w1
        rep     #$20                   ; March C-: up w0
        .a16
        tdc
        tax
        sep     #$20
        .a8
        ldy     #size
e1:     lda     #$00
        sta     f:$000000,x
        inx
        dey
        bne     e1
        rep     #$20                   ; up r0 w1
        .a16
        tdc
        tax
        sep     #$20
        .a8
        ldy     #size
e2:     lda     #$00
        cmp     f:$000000,x
        beq     * + 5
        jmp     lf
        lda     #$FF
        sta     f:$000000,x
        inx
        dey
        bne     e2
        rep     #$20                   ; up r1 w0
        .a16
        tdc
        tax
        sep     #$20
        .a8
        ldy     #size
e3:     lda     #$FF
        cmp     f:$000000,x
        beq     * + 5
        jmp     lf
        lda     #$00
        sta     f:$000000,x
        inx
        dey
        bne     e3
        rep     #$20                   ; down r0 w1
        .a16
        tdc
        clc
        adc     #size - 1
        tax
        sep     #$20
        .a8
        ldy     #size
e4:     lda     #$00
        cmp     f:$000000,x
        beq     * + 5
        jmp     lf
        lda     #$FF
        sta     f:$000000,x
        dex
        dey
        bne     e4
        rep     #$20                   ; down r1 w0
        .a16
        tdc
        clc
        adc     #size - 1
        tax
        sep     #$20
        .a8
        ldy     #size
e5:     lda     #$FF
        cmp     f:$000000,x
        beq     * + 5
        jmp     lf
        lda     #$00
        sta     f:$000000,x
        dex
        dey
        bne     e5
        rep     #$20                   ; up r0
        .a16
        tdc
        tax
        sep     #$20
        .a8
        ldy     #size
e6:     lda     #$00
        cmp     f:$000000,x
        beq     * + 5
        jmp     lf
        inx
        dey
        bne     e6
        bra     :+
lf:     eor     f:$000000,x            ; the bits wrong
        jmp     bad
:
.endmacro

; Stage 1's sum of one page through slot 0: the 32-bit sum of its little-endian words from 0 to `len`, against the
; table's entry when `check`; a wrong one noted (the first page so) in S. A 8 bits, X and Y 16 (A 16 inside).
.macro SUMPAGE n, len, check
        .local l, c, bad, ok
        lda     #n
        sta     f:NB_ROMPG0
        rep     #$20
        .a16
        lda     #0
        tay
        tax
l:      clc
        adc     f:ROM_SLOT0,x
        bcc     c
        iny
c:      inx
        inx
        cpx     #.loword(len)
        bne     l
        .if check
        cmp     f:DG_SUMS + 4 * n
        bne     bad
        tya
        cmp     f:DG_SUMS + 4 * n + 2
        beq     ok
bad:    tsc
        bit     #DF_PAGE << 8
        bne     ok                     ; a page before it was wrong already
        ora     #(n + 1) << 8
        tcs
        .endif
ok:     sep     #$20
        .a8
.endmacro

; The pages' sums: page 7's to its table ($FFC0), the BIOS's own pages checked (0-3, 6-8, and 9-10, the splash's
; sound, since BIOS 0.4); pages 4-5 (the user's IIe images) and 11 (free: the flash update writes it) read and not
; checked, since nothing but the user decides what they hold.
SUM_LEN         = $10000
SUM7_LEN        = .loword(DG_SUMS)

; --- diag_start: stages 0-2, no RAM ----------------------------------------------------------------------------------
; Entered by core.s's diag_enter (a reset's switch, the monitor's T, BIOS_DIAG): native, interrupts off, A the
; options, slot 1 page 6 and slot 2 page 7.
        .a8
        .i8
diag_start:
        sep     #$30
        and     #DG_OPTS
        rep     #$30
        .a16
        .i16
        and     #$00FF
        tcs                            ; S: the options, and (high byte) what stages 1-2 find
        sep     #$20
        .a8
        ; Stage 0: quiet. The lights on, CPU 1 stopped (the dual-816 card: BIOS_DIAG may come from a system that left
        ; it running, and the memory stages would see its writes), every DMA channel stopped and cleared, every
        ; interrupt source off.
        lda     #CONSOLE_CT_SHOW
        sta     f:CONSOLE_CTRL
        NLIGHT  0
        CPU1_STOP
        lda     #DMA_ALL
        sta     f:DMA_ABORT
        sta     f:DMA_STATUS
        lda     #0
        sta     f:DMA_IEN
        lda     #$70                   ; CONTROL: no burst limit, the master enable off
        sta     f:DMA_CONTROL
        lda     #NB_TB_MSF | NB_TB_OVR ; the timebase's flags cleared, MSIE 0
        sta     f:NB_TBCTL
        lda     #0
        sta     f:NB_MIRCTL
        sta     f:NB_ROMCTL
        sta     f:COM1 + UART_IER      ; each register card's interrupts
        sta     f:COM2 + UART_IER
        sta     f:SD_IEN
        sta     f:USB_IEN
        sta     f:CONSOLE_IEN
        lda     #$7F
        sta     f:VIA_IER
        ldx     #0                     ; each protocol card (DP_MAGIC "DP"): DP_IEN 0, then CTRL's RESET
ds_quiet: lda     f:IO_BASE + DP_MAGIC,x
        cmp     #<DP_MAGIC_V
        bne     ds_qnext
        lda     f:IO_BASE + DP_MAGIC + 1,x
        cmp     #>DP_MAGIC_V
        bne     ds_qnext
        lda     #0
        sta     f:IO_BASE + DP_IEN,x
        lda     #DP_CTRL_RESET
        sta     f:IO_BASE + DP_CTRL,x
ds_qnext: rep     #$20
        .a16
        txa
        clc
        adc     #IO_BLOCK
        tax
        sep     #$20
        .a8
        cpx     #$F000
        bne     ds_quiet
        SERSET                         ; COM1 at 19,200, the report's line

        ; Stage 1: the flash. ROMPG0 written and read back with every page's number.
        NLIGHT  1
        ldx     #31
ds_pg:    txa
        sta     f:NB_ROMPG0
        cmp     f:NB_ROMPG0
        beq     :+
        SFLAG   DF_ROMPG
:       dex
        bpl     ds_pg
        ; The slots: slot 0 on page 6 reads as slot 1 does, and on page 7 as slot 2 does (256 bytes each).
        lda     #PAGE_DIAG6
        sta     f:NB_ROMPG0
        ldx     #$FF
:       lda     f:ROM_SLOT0,x
        cmp     f:ROM_SLOT1,x
        bne     ds_slots
        dex
        bpl     :-
        lda     #PAGE_DIAG7
        sta     f:NB_ROMPG0
        ldx     #$FF
:       lda     f:ROM_SLOT0,x
        cmp     f:ROM_SLOT2,x
        bne     ds_slots
        dex
        bpl     :-
        bra     ds_sums
ds_slots: SFLAG   DF_SLOTS
ds_sums:  SUMPAGE 0, SUM_LEN, 1
        SUMPAGE 1, SUM_LEN, 1
        SUMPAGE 2, SUM_LEN, 1
        SUMPAGE 3, SUM_LEN, 1
        SUMPAGE 4, SUM_LEN, 0
        SUMPAGE 5, SUM_LEN, 0
        SUMPAGE 6, SUM_LEN, 1
        SUMPAGE 7, SUM7_LEN, 1
        SUMPAGE 8, SUM_LEN, 1
        SUMPAGE 9, SUM_LEN, 1
        SUMPAGE 10, SUM_LEN, 1
        SUMPAGE 11, SUM_LEN, 0
        lda     #PAGE_MONITOR          ; slot 0 as the BIOS leaves it
        sta     f:NB_ROMPG0

        ; Stage 2: bank 0. The shadow off (a 0 written reads back 0), then the system area, then a direct page and
        ; stack: $0000-$01FF, else the next 512 bytes that pass, up to $0FFF.
        NLIGHT  2
        lda     #0
        sta     f:NB_BOOTCTL
        lda     f:NB_BOOTCTL
        and     #NB_BOOT_SHADOW
        beq     ds_shoff
        xba                            ; read: 01, bits wrong 01, at NB_BOOTCTL
        lda     #2
        rep     #$20
        .a16
        ldy     #(NB_BOOT_SHADOW << 8) | ^NB_BOOTCTL
        ldx     #.loword(NB_BOOTCTL)
        jmp     dg_fatal
        .a8
ds_shoff: rep     #$20
        .a16
        lda     #BANK0_SYS
        tcd
        sep     #$20
        .a8
        NRAMTEST $800, ds_sysbad
        ; A direct page and stack.
        rep     #$20
        .a16
        lda     #0
        tcd
        sep     #$20
        .a8
ds_cand:  NRAMTEST $200, ds_cbad
        bra     ds_copy
ds_cbad:  xba                            ; B: the bits wrong; Y: them and bank 0, for dg_fatal if none pass
        lda     #0
        rep     #$20
        .a16
        tay
        sep     #$20
        .a8
        SFLAG   DF_CAND
        rep     #$20
        .a16
        tdc
        clc
        adc     #$200
        tcd
        cmp     #$1000
        sep     #$20
        .a8
        JNE     ds_cand
        lda     f:$000000,x            ; none passed: what the last failure read
        xba
        lda     #2
        rep     #$20
        .a16
        jmp     dg_fatal
        .a8
ds_sysbad:
        xba
        lda     #0
        rep     #$20
        .a16
        tay
        sep     #$20
        .a8
        lda     f:$000000,x
        xba
        lda     #2
        rep     #$20
        .a16
        jmp     dg_fatal
        .a8
        ; The system area: the BIOS's image (the vectors, the IRQ table, the BIOS's direct page) copied in and read
        ; back. D is the direct page found, and MVN keeps it.
ds_copy:  rep     #$30
        .a16
        ldx     #.loword(ROM_FIXED + BANK0_SYS)
        ldy     #BANK0_SYS
        lda     #$10000 - BANK0_SYS - 1
        mvn     #^ROM_FIXED, #$00
        ldx     #0
        sep     #$20
        .a8
ds_cmp:   lda     f:BANK0_SYS,x
        cmp     f:ROM_FIXED + BANK0_SYS,x
        bne     ds_cmpbad
        inx
        cpx     #$10000 - BANK0_SYS
        bne     ds_cmp
        bra     ds_nmi
ds_cmpbad:
        eor     f:ROM_FIXED + BANK0_SYS,x
        xba
        lda     #0
        rep     #$20
        .a16
        tay
        txa
        clc
        adc     #BANK0_SYS
        tax
        sep     #$20
        .a8
        lda     f:$000000,x
        xba
        lda     #2
        rep     #$20
        .a16
        jmp     dg_fatal
        .a8
        ; The NMI (the Break key, a breakpoint) into the diagnostics' own handler while they run: a JML in the system
        ; area's free bytes, and the native NMI vector at it.
ds_nmi:   lda     #$5C                   ; JML dg_nmi
        sta     f:NMI_STUB
        lda     #<dg_nmi
        sta     f:NMI_STUB + 1
        lda     #>dg_nmi
        sta     f:NMI_STUB + 2
        lda     #^dg_nmi
        sta     f:NMI_STUB + 3
        lda     #<NMI_STUB
        sta     f:$00FFEA
        lda     #>NMI_STUB
        sta     f:$00FFEB
        ; RAM: the direct page at D, the stack at its top; the options and the flags into it.
        rep     #$30
        .a16
        tsc
        tax
        tdc
        clc
        adc     #$1FF
        tcs
        txa
        sep     #$30
        .a8
        .i8
        sta     dg_opt
        xba
        sta     dg_flags
        rep     #$20
        .a16
        tdc
        sta     dg_cand
        sep     #$20
        .a8
        jmp     dg_run

; A on the lights for 0.5 s, no RAM: X (16 bits) counts the timebase's ticks.
.macro NSHOW
        sta     f:CONSOLE_DISPLAY
        lda     #NB_TB_MSF | NB_TB_OVR
        sta     f:NB_TBCTL
        ldx     #500
:       lda     f:NB_TBCTL
        bpl     :-
        lda     #NB_TB_MSF
        sta     f:NB_TBCTL
        dex
        bne     :-
.endmacro

; dg_fatal: a stage of 0-2 failed so the run can't go on, no RAM. A (16 bits): the stage, and the byte read in the
; high half; X the address's low 16 bits; Y its bank, and the bits wrong in the high half. Kept in DMA channel 7's
; registers (no channel runs), said on COM1, then the lights for ever: $80 + the stage, the address's three bytes,
; the bits wrong, 0.5 s each, round again. Only a reset leaves.
        .a16
        .i16
dg_fatal:
        rep     #$30
        sta     f:DMA_COUNT + DMA_B7   ; the stage, what was read
        txa
        sta     f:DMA_ADDR + DMA_B7    ; the address's low 16 bits
        tya
        sta     f:DMA_DEST + DMA_B7    ; its bank, the bits wrong
        sep     #$20
        .a8
        NPUTS   s_fatal1
        lda     f:DMA_COUNT + DMA_B7
        clc
        adc     #'0'
        NPUTC
        NPUTS   s_fatal2
        lda     f:DMA_DEST + DMA_B7
        NHEX
        lda     f:DMA_ADDR + DMA_B7 + 1
        NHEX
        lda     f:DMA_ADDR + DMA_B7
        NHEX
        NPUTS   s_fatal3
        lda     f:DMA_COUNT + DMA_B7 + 1
        NHEX
        NPUTS   s_fatal4
        lda     f:DMA_COUNT + DMA_B7 + 1
        eor     f:DMA_DEST + DMA_B7 + 1
        NHEX
        NPUTS   s_fatal5
        lda     f:DMA_DEST + DMA_B7 + 1
        NHEX
        NPUTS   s_fatal6
ds_blink: lda     f:DMA_COUNT + DMA_B7
        ora     #$80
        NSHOW
        lda     f:DMA_DEST + DMA_B7
        NSHOW
        lda     f:DMA_ADDR + DMA_B7 + 1
        NSHOW
        lda     f:DMA_ADDR + DMA_B7
        NSHOW
        lda     f:DMA_DEST + DMA_B7 + 1
        NSHOW
        jmp     ds_blink
s_fatal1:   .byte   $0D, $0A, "DIAGNOSTICS: STAGE ", 0
s_fatal2:   .byte   " FAILED, THE CORE CAN'T GO ON: $", 0
s_fatal3:   .byte   ": READ ", 0
s_fatal4:   .byte   ", WROTE ", 0
s_fatal5:   .byte   ", BITS ", 0
s_fatal6:   .byte   $0D, $0A, "LIGHTS: 80 + THE STAGE, THE ADDRESS, THE BITS. A RESET LEAVES.", $0D, $0A, 0

; --- the run, with RAM ----------------------------------------------------------------------------------------------
; A, X and Y 8 bits from here unless a routine says otherwise; D the diagnostics' direct page; every call a JSL.
        .a8
        .i8
dg_run: lda     #1
        sta     dg_pass
        stz     dg_pass + 1
        stz     dg_scr
        stz     dg_out
        ldx     #15
:       stz     dg_res,x
        dex
        bpl     :-
        jsr     cards                  ; who answers, each ID read twice
        jsr     header
        jsl     stage1                 ; stages 1 and 2's lines, from what they found
        jsl     stage2
dg_run_stage3:                         ; each pass from here
        lda     #$FF
        sta     dg_memok
        stz     dg_parts
        jsl     stage3
        jsl     stage4
        jsl     stage5
        jsl     stage6
        lda     dg_memok               ; the addressing wrong: the RAM the cards' stages use can't be trusted
        bne     :+
        jsr     skip_rest
        bra     @sum
:       jsl     dg_stage7
        jsl     dg_stage8
        jsl     dg_stage9
        jsl     dg_stage10
        jsl     dg_stage11
        jsl     dg_stage12
        jsl     dg_stage13
        jsl     dg_stage14
@sum:   jsr     summary                ; stage 15: on to the next pass, or the end
        rep     #$20
        .a16
        inc     dg_pass
        sep     #$20
        .a8
        stz     dg_nfail
        stz     dg_fstage
        stz     dg_fset
        jsr     header
        bra     dg_run_stage3

; skip_rest: stages 7-14 each SKIP, when stage 3 or 4 found the addressing wrong. Their buffers and DMA's RAM could
; alias the direct page, the stack or the system area, so nothing past the memory stages runs.
skip_rest:
        lda     #7
@st:    pha
        jsl     dg_stage_begin
        TEST    "THE STAGE"
        jsl     dg_skip_t
        DPUTS   "      NOT RUN: STAGE 3 OR 4 FOUND THE ADDRESSING WRONG"
        jsl     dg_crlf
        jsl     dg_stage_end
        pla
        inc     a
        cmp     #15
        bne     @st
        rts

; The NMI while the run goes on (the Break key, a breakpoint): the machine put back and the BIOS afresh.
dg_nmi: sei
        clc
        xce
        AXY8
        lda     #'!'
        jsr     com1
        jmp     dg_finish

; cards: dg_cards, bit n for each module whose ID byte reads the same twice (dg_probe).
cards:  stz     dg_cards
        stz     dg_cards + 1
        ldx     #14
@mod:   txa
        jsl     dg_probe
        rep     #$20
        .a16
        rol     dg_cards               ; the carry: answered
        sep     #$20
        .a8
        dex
        bpl     @mod
        rts

; dg_probe: module A's ID byte read twice, by a long load and by an absolute one with the data bank at $F8, so a
; floating bus (the last byte fetched, different for each) doesn't pass for a card. Carry set and A the ID if they
; agree and aren't $FF (an empty slot's pull-ups). X and Y kept.
dg_probe:
        phx
        phb
        asl     a
        asl     a
        asl     a
        asl     a
        xba
        lda     #<IO_ID
        rep     #$10
        .i16
        tax                            ; X: the module's block, plus the ID's offset
        lda     f:IO_BASE,x
        sta     dg_t
        lda     #^IO_BASE
        pha
        plb
        lda     a:$0000,x
        plb
        sep     #$10
        .i8
        cmp     dg_t
        bne     @no
        cmp     #$FF
        beq     @no
        plx
        sec
        rtl
@no:    plx
        clc
        rtl

; --- the output ------------------------------------------------------------------------------------------------------
; dg_putc: A to the report: COM1 (but in DO_SCREEN), and the screen once it is up (DO_BOTH, DO_SCREEN). The screen's
; rows are placed by dg_at, so control characters go to COM1 only. dg_col counts the line's columns. A, X, Y kept.
dg_putc:
        pha
        bit     dg_out
        bvs     @scr
        jsr     com1
        bit     dg_out
        bpl     @col
@scr:   bit     dg_scr
        bpl     @col
        lda     1,s
        cmp     #' '
        bcc     @col
        jsl     scr_out
@col:   lda     1,s
        cmp     #$0D
        bne     :+
        stz     dg_col
        bra     @done
:       cmp     #' '
        bcc     @done
        inc     dg_col
@done:  pla
        rtl

; A to COM1 at once (its transmitter waited for). A kept.
com1:   pha
:       lda     f:COM1 + UART_LSR
        and     #UART_LSR_THRE
        beq     :-
        pla
        sta     f:COM1 + UART_THR
        rts

; dg_puts: the 0-ended string at [ptr]. A, X, Y kept.
dg_puts:
        pha
        phy
        ldy     #0
@next:  lda     [ptr],y
        beq     @done
        jsl     dg_putc
        iny
        bne     @next
@done:  ply
        pla
        rtl

dg_hex: pha
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jsr     @digit
        lda     1,s
        jsr     @digit
        pla
        rtl
@digit: and     #$0F
        cmp     #10
        bcc     :+
        adc     #6
:       adc     #'0'
        jsl     dg_putc
        rts

; dg_hex16: dg_t's two bytes, high first. dg_hex24: dg_faddr's three.
dg_hex16:
        lda     dg_t + 1
        jsl     dg_hex
        lda     dg_t
        jml     dg_hex
dg_hex24:
        lda     dg_faddr + 2
        jsl     dg_hex
        lda     dg_faddr + 1
        jsl     dg_hex
        lda     dg_faddr
        jml     dg_hex

dg_crlf:
        pha
        lda     #$0D
        jsl     dg_putc
        lda     #$0A
        jsl     dg_putc
        pla
        rtl

dg_space:
        pha
        lda     #' '
        jsl     dg_putc
        pla
        rtl

; dg_dec: dg_v (32 bits) in decimal, no leading zeros. dg_v is used up.
dg_dec: phx
        phy
        stz     dg_n                   ; bit 7: a digit has been printed
        ldx     #0
@pow:   ldy     #0                     ; the digit: how many times the power goes
@sub:   rep     #$20
        .a16
        lda     dg_v
        sec
        sbc     f:pow10,x
        sta     dg_w
        lda     dg_v + 2
        sbc     f:pow10 + 2,x
        bcc     @less
        sta     dg_v + 2
        lda     dg_w
        sta     dg_v
        sep     #$20
        .a8
        iny
        bra     @sub
@less:  sep     #$20
        .a8
        tya
        bne     @digit
        bit     dg_n
        bmi     @digit
        cpx     #4 * 9
        bne     @skip                  ; a leading zero, but never the last digit
@digit: ora     #'0'
        jsl     dg_putc
        lda     #$80
        sta     dg_n
@skip:  inx
        inx
        inx
        inx
        cpx     #4 * 10
        bne     @pow
        ply
        plx
        rtl
pow10:  .dword  1000000000, 100000000, 10000000, 1000000, 100000, 10000, 1000, 100, 10, 1

; --- the report's lines ----------------------------------------------------------------------------------------------
; dg_test: a test's line on COM1: its name (the string at [ptr]), indented; dg_pass_t and the rest end it.
dg_test:
        lda     #DO_COM
        sta     dg_out
        lda     #$0D                   ; the column from 0
        jsl     dg_putc
        lda     #' '
        jsl     dg_putc
        jsl     dg_putc
        jsl     dg_putc
        jsl     dg_putc
        jsl     dg_puts
        rtl

; The dots to column 58, then the word at [ptr], then the line's end.
dots_word:
        lda     #' '
        jsl     dg_putc
@dot:   lda     dg_col
        cmp     #57
        bcs     @word
        lda     #'.'
        jsl     dg_putc
        bra     @dot
@word:  lda     #' '
        jsl     dg_putc
        jsl     dg_puts
        jsl     dg_crlf
        rts

dg_pass_t:
        inc     dg_spass
        SETP    ptr, w_pass
        jsr     dots_word
        rtl
dg_fail_t:
        inc     dg_sfail
        SETP    ptr, w_fail
        jsr     dots_word
        rtl
dg_skip_t:
        inc     dg_sskip
        SETP    ptr, w_skip
        jsr     dots_word
        rtl
dg_info_t:
        SETP    ptr, w_info
        jsr     dots_word
        rtl
dg_warn_t:
        SETP    ptr, w_warn
        jsr     dots_word
        rtl
w_pass:     .byte   "PASS", 0
w_fail:     .byte   "FAIL", 0
w_skip:     .byte   "SKIP", 0
w_info:     .byte   "INFO", 0
w_warn:     .byte   "WARN", 0

; dg_detail: a line under a test, the string at [ptr], indented further. COM1.
dg_detail:
        lda     #DO_COM
        sta     dg_out
        DPUTS   "      "
        jsl     dg_puts
        jsl     dg_crlf
        rtl

; dg_memfail: a memory failure's line under its test: "$bbhhll: READ rr, WROTE ww, BIT n" (or BITS xx), from
; dg_faddr, dg_fread and dg_fwrote; the first of the pass is kept for the screen's failure line.
dg_memfail:
        lda     #DO_COM
        sta     dg_out
        bit     dg_fset
        bmi     :+
        lda     #$80
        sta     dg_fset
        lda     dg_stage
        sta     dg_fstage
        ldx     #4                     ; kept for the screen's failure line
@keep:  lda     dg_faddr,x
        sta     dg_fsave,x
        dex
        bpl     @keep
:       jsr     memline
        jsl     dg_crlf
        rtl
memline:
        DPUTS   "      $"
        jsl     dg_hex24
        DPUTS   ": READ "
        lda     dg_fread
        jsl     dg_hex
        DPUTS   ", WROTE "
        lda     dg_fwrote
        jsl     dg_hex
        lda     dg_fread
        eor     dg_fwrote
        sta     dg_t
        ldx     #0                     ; one bit wrong: its number; more: the mask
        ldy     #8
:       lsr     a
        bcc     @z
        inx
@z:     dey
        bne     :-
        cpx     #1
        beq     @one
        DPUTS   ", BITS "
        lda     dg_t
        jsl     dg_hex
        rts
@one:   DPUTS   ", BIT "
        ldx     #0
        lda     dg_t
:       lsr     a
        bcs     :+
        inx
        bra     :-
:       txa
        ora     #'0'
        jsl     dg_putc
        rts

; dg_stage_begin: stage A starts: the lights, the counts.
dg_stage_begin:
        sta     dg_stage
        stz     dg_sfail
        stz     dg_sskip
        stz     dg_spass
        jsl     dg_lights
        rtl

; dg_lights: A on the Console card's lights (DISPLAY, CTRL's SHOW), if it answered.
dg_lights:
        pha
        lda     dg_cards + 1
        and     #$40                   ; module E
        beq     :+
        lda     #CONSOLE_CT_SHOW
        sta     f:CONSOLE_CTRL
        lda     1,s
        sta     f:CONSOLE_DISPLAY
:       pla
        rtl

; dg_stage_end: the stage's result (FAIL if a test failed; SKIP if none passed and one skipped; else PASS), kept and
; shown on its line, on COM1 and on the screen's row for it.
dg_stage_end:
        lda     #DR_FAIL
        ldx     dg_sfail
        bne     @set
        lda     #DR_PASS
        ldx     dg_spass
        bne     @set
        ldx     dg_sskip
        beq     @set
        lda     #DR_SKIP
@set:   ldx     dg_stage
        sta     dg_res,x
        cmp     #DR_FAIL
        bne     :+
        inc     dg_nfail
:       lda     #DO_BOTH
        sta     dg_out
        lda     dg_stage
        jsr     stage_line
        lda     #DO_COM
        sta     dg_out
        rtl

; stage_line: stage A's line, " n  NAME ....... RESULT", in dg_out's mode, at its row on the screen.
stage_line:
        pha
        clc
        adc     #1
        jsr     at_row
        lda     #$0D
        jsl     dg_putc
        lda     1,s
        cmp     #10
        bcs     :+
        lda     #' '
        jsl     dg_putc
        lda     1,s
        ora     #'0'
        jsl     dg_putc
        bra     @name
:       lda     #'1'
        jsl     dg_putc
        lda     1,s
        sec
        sbc     #10
        ora     #'0'
        jsl     dg_putc
@name:  lda     #' '
        jsl     dg_putc
        jsl     dg_putc
        lda     1,s
        asl     a
        tax
        lda     f:names,x
        sta     ptr
        lda     f:names + 1,x
        sta     ptr + 1
        lda     #^names
        sta     ptr + 2
        jsl     dg_puts
        lda     1,s
        cmp     #6
        bne     :+
        lda     dg_opt                 ; the march: quick or full
        and     #DG_FULL
        beq     @q
        DPUTS   "15 MB, 4 BACKGROUNDS"
        bra     @res
@q:     DPUTS   "2 MB, BACKGROUND 00"
        bra     @res
:       cmp     #7
        bne     @res
        lda     dg_hz                  ; the clock, once NB7 has measured it
        ora     dg_hz + 1
        ora     dg_hz + 2
        beq     @res
        DPUTS   "; CLOCK "
        ldx     #3
:       lda     dg_hz,x
        sta     dg_v,x
        dex
        bpl     :-
        jsl     dg_dec
        DPUTS   " HZ"
@res:   pla
        tax
        lda     dg_res,x
        asl     a
        tax
        lda     f:results,x
        sta     ptr
        lda     f:results + 1,x
        sta     ptr + 1
        lda     #^results
        sta     ptr + 2
        jsr     dots_word
        rts

; at_row: the screen's cursor at row A, column 0 (nothing if the screen isn't up). A kept.
at_row: bit     dg_scr
        bpl     :+
        sta     scr_row
        stz     scr_col
:       rts

names:      .word   .loword(n0), .loword(n1), .loword(n2), .loword(n3), .loword(n4), .loword(n5), .loword(n6)
            .word   .loword(n7), .loword(n8), .loword(n9), .loword(n10), .loword(n11), .loword(n12)
            .word   .loword(n13), .loword(n14), .loword(n15)
n0:         .byte   "QUIET", 0
n1:         .byte   "FLASH PAGES 0-11", 0
n2:         .byte   "BANK 0, THE SHADOW OFF", 0
n3:         .byte   "CPU W65C816S; BANK LATCH; DATA LINES, 8 PARTS", 0
n4:         .byte   "ADDRESS LINES A0-A23; THE PARTS ANSWERING", 0
n5:         .byte   "ADDRESS IN ADDRESS, 15 MB", 0
n6:         .byte   "MARCH, ", 0
n7:         .byte   "NORTH BRIDGE $D5, $D6, $D7", 0
n8:         .byte   "DMA $84, $85, 8 CHANNELS, TOP 1 MB", 0
n9:         .byte   "VIDEO $93", 0
n10:        .byte   "SOUND $A3", 0
n11:        .byte   "OO-AP $51", 0
n12:        .byte   "SD $72 (READ ONLY), DISK II $C1", 0
n13:        .byte   "USB $B2, SERIAL $61, PANEL $E2", 0
n14:        .byte   "INTERACTIVE: SWITCH 16 OR T A", 0
n15:        .byte   "SUMMARY", 0
results:    .word   .loword(r_none), .loword(w_pass), .loword(w_fail), .loword(w_skip)
r_none:     .byte   "----", 0

; header: the report's first line, on COM1 and on the screen's row 0.
header: lda     #DO_BOTH
        sta     dg_out
        lda     #0
        jsr     at_row
        jsr     header_text
        lda     #DO_COM
        sta     dg_out
        rts
header_text:
        jsl     dg_crlf
        DPUTS   "OO-2 ROM DIAGNOSTICS "
        lda     #DG_MAJOR
        ora     #'0'
        jsl     dg_putc
        lda     #'.'
        jsl     dg_putc
        lda     #DG_MINOR
        ora     #'0'
        jsl     dg_putc
        DPUTS   "    "
        DPUTS   BIOS_TITLE
        DPUTS   "    PASS "
        lda     dg_pass
        sta     dg_v
        lda     dg_pass + 1
        sta     dg_v + 1
        stz     dg_v + 2
        stz     dg_v + 3
        jsl     dg_dec
        lda     dg_opt
        and     #DG_FULL
        beq     :+
        DPUTS   "    FULL"
        bra     :++
:       DPUTS   "    QUICK"
:       lda     dg_opt
        and     #DG_LOOP
        beq     :+
        DPUTS   ", LOOP"
:       lda     dg_opt
        and     #DG_ASK
        beq     :+
        DPUTS   ", ASK"
:       jsl     dg_crlf
        rts

; dg_screen_redraw: the whole form on the screen (it has just come up): the header, each stage's line as it stands,
; the first failure's line. The screen only: COM1 has had them.
dg_screen_redraw:
        lda     #DO_SCREEN
        sta     dg_out
        jsl     scr_clear
        lda     #0
        jsr     at_row
        jsr     header_text
        ldx     #1
@st:    lda     dg_res,x
        beq     @next
        phx
        txa
        jsr     stage_line
        plx
@next:  inx
        cpx     #15
        bne     @st
        jsr     fail_row
        lda     #DO_COM
        sta     dg_out
        rtl

; fail_row: the pass's first memory failure on the screen's row 17, if there is one (the screen only).
fail_row:
        bit     dg_fset
        bpl     @none
        lda     dg_out
        pha
        lda     #DO_SCREEN
        sta     dg_out
        lda     #17
        jsr     at_row
        ldx     #4
:       lda     dg_faddr,x             ; the first failure's, swapped in for the line and back
        pha
        lda     dg_fsave,x
        sta     dg_faddr,x
        pla
        sta     dg_fsave,x
        dex
        bpl     :-
        jsr     memline
        ldx     #4
:       lda     dg_faddr,x
        pha
        lda     dg_fsave,x
        sta     dg_faddr,x
        pla
        sta     dg_fsave,x
        dex
        bpl     :-
        pla
        sta     dg_out
@none:  rts

; --- keys and time ---------------------------------------------------------------------------------------------------
; dg_key: a key, if there is one: carry set and A. COM1's receiver; the USB keyboard (its strobe); the panel's CONT
; (as RETURN) and EXAM (as Esc).
dg_key: lda     f:COM1 + UART_LSR
        and     #UART_LSR_DR
        beq     @usb
        lda     f:COM1 + UART_RBR
        sec
        rtl
@usb:   lda     dg_cards + 1
        and     #$08                   ; module B
        beq     @panel
        lda     f:USB_KEY
        bpl     @panel
        sta     f:USB_KEYCLR
        and     #$7F
        sec
        rtl
@panel: lda     dg_cards + 1
        and     #$40                   ; module E
        beq     @none
        lda     f:CONSOLE_KEYS
        bit     #$08
        beq     :+
        lda     #$0D                   ; CONT
        sec
        rtl
:       bit     #$02
        beq     @none
        lda     #$1B                   ; EXAM
        sec
        rtl
@none:  clc
        rtl

; dg_ms_now: the timebase now: dg_ms (MS0-MS3) and dg_sub (TBSUB), one moment's (MS0 latches the rest).
dg_ms_now:
        lda     f:NB_MS0
        sta     dg_ms
        lda     f:NB_MS1
        sta     dg_ms + 1
        lda     f:NB_MS2
        sta     dg_ms + 2
        lda     f:NB_MS3
        sta     dg_ms + 3
        lda     f:NB_TBSUBL
        sta     dg_sub
        lda     f:NB_TBSUBH
        sta     dg_sub + 1
        rtl

; dg_wait_ms: wait dg_n milliseconds (16 bits) by the timebase. dg_m used.
dg_wait_ms:
        lda     f:NB_MS0
        sta     dg_m
        lda     f:NB_MS1
        sta     dg_m + 1
@wait:  lda     f:NB_MS0
        sta     dg_t
        lda     f:NB_MS1
        sta     dg_t + 1
        rep     #$20
        .a16
        lda     dg_t
        sec
        sbc     dg_m
        cmp     dg_n
        sep     #$20
        .a8
        bcc     @wait
        rtl

; dg_pads: nothing; the name kept for page 7's interactive pads test (its own code). RTL.
dg_pads:
        rtl

; --- stages 1 and 2: their lines, from what they found with no RAM --------------------------------------------------
stage1: lda     #1
        jsl     dg_stage_begin
        TEST    "ROMPG0 WRITTEN AND READ BACK, PAGES 0-31"
        lda     dg_flags
        and     #DF_ROMPG
        beq     @pg
        jsl     dg_fail_t
        ldx     #0                     ; again, for the first page that doesn't read back
:       txa
        sta     f:NB_ROMPG0
        lda     f:NB_ROMPG0
        sta     dg_fread
        cpx     dg_fread
        bne     :+
        inx
        cpx     #32
        bne     :-
:       stx     dg_fwrote
        DPUTS   "      ROMPG0: WROTE "
        lda     dg_fwrote
        jsl     dg_hex
        DPUTS   ", READ "
        lda     dg_fread
        jsl     dg_hex
        jsl     dg_crlf
        lda     #PAGE_MONITOR
        sta     f:NB_ROMPG0
        bra     @slots
@pg:    jsl     dg_pass_t
@slots: TEST    "SLOTS 1 AND 2 SHOW PAGES 6 AND 7"
        lda     dg_flags
        and     #DF_SLOTS
        beq     :+
        jsl     dg_fail_t
        bra     @sums
:       jsl     dg_pass_t
@sums:  TEST    "SUMS: PAGES 0-3 (THE BIOS), 6-7 (THESE), 8-10 (THE SPLASH, ITS SOUND)"
        lda     dg_flags
        and     #DF_PAGE
        beq     :+
        jsl     dg_fail_t
        DPUTS   "      PAGE "
        lda     dg_flags
        and     #DF_PAGE
        dec     a
        sta     dg_v
        stz     dg_v + 1
        stz     dg_v + 2
        stz     dg_v + 3
        jsl     dg_dec
        DPUTS   ": ITS SUM ISN'T THE BUILD'S"
        jsl     dg_crlf
        bra     @user
:       jsl     dg_pass_t
@user:  TEST    "PAGES 4-5 AND 11 READ, NOT SUMMED (THE USER'S)"
        jsl     dg_info_t
        jml     dg_stage_end

stage2: lda     #2
        jsl     dg_stage_begin
        TEST    "BOOTCTL'S SHADOW WRITTEN 0, READ 0"
        jsl     dg_pass_t              ; (else the run had stopped)
        TEST    "THE SYSTEM AREA, $00F800-$00FFFF"
        jsl     dg_pass_t
        TEST    "A DIRECT PAGE AND STACK AT $00"
        lda     dg_cand + 1
        jsl     dg_hex
        lda     dg_cand
        jsl     dg_hex
        lda     dg_flags
        and     #DF_CAND
        bne     :+
        jsl     dg_pass_t
        bra     @vec
:       jsl     dg_fail_t              ; $0000-$01FF failed: walked again for the cell, now there is RAM
        stz     dg_faddr
        stz     dg_faddr + 1
        stz     dg_faddr + 2
@walk:  lda     #$01
@bit:   sta     [dg_faddr]
        sta     dg_fwrote
        lda     [dg_faddr]
        sta     dg_fread
        cmp     dg_fwrote
        bne     @bad
        asl     a
        bne     @bit
        inc     dg_faddr
        bne     @walk
        inc     dg_faddr + 1
        lda     dg_faddr + 1
        cmp     #$02
        bne     @walk
        bra     @vec                   ; (not found by walking 1s: the march's)
@bad:   jsl     dg_memfail
@vec:   TEST    "THE VECTORS AND THE IRQ TABLE COPIED, READ BACK"
        jsl     dg_pass_t
        jml     dg_stage_end

; --- stage 3: the CPU, the data lines, the bank-byte latch -------------------------------------------------------
stage3: lda     #3
        jsl     dg_stage_begin
        TEST    "CPU: XBA, 16-BIT REGISTERS, EMULATION MODE AND BACK"
        rep     #$20
        .a16
        lda     #$1234
        xba
        cmp     #$3412
        bne     @cpu
        lda     #$FFFF
        clc
        adc     #1                     ; 0 and a carry: 16 bits
        bne     @cpu
        bcc     @cpu
        tsc
        sta     dg_s                   ; emulation mode puts S in page 1: kept
        sep     #$20
        .a8
        sec
        xce                            ; emulation: the carry, native's E, 0
        bcs     @back
        clc
        xce                            ; native: the carry, emulation's E, 1
        rep     #$20
        .a16
        lda     dg_s
        tcs
        sep     #$30
        .a8
        .i8
        bcc     @cpu8
        jsl     dg_pass_t
        bra     @data
@back:  clc
        xce
        rep     #$20
        .a16
        lda     dg_s
        tcs
@cpu:   sep     #$30
        .a8
        .i8
@cpu8:  jsl     dg_fail_t
        DPUTS   "      NOT A W65C816S"
        jsl     dg_crlf
        stz     dg_memok
@data:  ; D0-D7 by walking bits at each part's first word (part 0's at $004000: its first is the direct page's);
        ; a part that gives back the same byte whatever is written doesn't answer: stage 4 names it.
        TEST    "D0-D7 AT EACH PART'S FIRST WORD: WALKING BITS"
        stz     dg_n
        ldx     #0
@part:  jsr     part_ptr
        lda     #$40
        cpx     #0
        bne     :+
        sta     dg_p + 1
:       lda     #$55
        sta     [dg_p]
        lda     [dg_p]
        sta     dg_t
        lda     #$AA
        sta     [dg_p]
        lda     [dg_p]
        cmp     dg_t
        bne     @walk
        lda     f:bits,x               ; not answering
        ora     dg_parts
        sta     dg_parts
        bra     @next
@walk:  lda     #$01
:       sta     [dg_p]
        sta     dg_fwrote
        lda     [dg_p]
        cmp     dg_fwrote
        bne     @dbad
        asl     a
        bne     :-
        lda     #$FE
:       sta     [dg_p]
        sta     dg_fwrote
        lda     [dg_p]
        cmp     dg_fwrote
        bne     @dbad
        sec
        rol     a
        bcs     :-
        bra     @next
@dbad:  sta     dg_fread
        jsr     faddr_p
        lda     dg_n
        bne     :+
        inc     dg_n
        jsl     dg_fail_t
:       jsl     dg_memfail
@next:  inx
        cpx     #8
        bne     @part
        lda     dg_n
        bne     @latch
        jsl     dg_pass_t
@latch: ; The bank-byte latch: a long write in each of the banks below, then each read back, each its own byte.
        TEST    "THE BANK LATCH: BANKS 00, 01-80 BY POWERS OF 2, 7F, EF"
        ldx     #0
@lw:    jsr     latch_ptr
        bcs     :+
        txa
        eor     #$A5
        sta     [dg_p]
:       inx
        cpx     #LATCH_BANKS
        bne     @lw
        ldx     #0
@lr:    jsr     latch_ptr
        bcs     :+
        lda     [dg_p]
        sta     dg_fread
        txa
        eor     #$A5
        sta     dg_fwrote
        cmp     dg_fread
        bne     @lbad
:       inx
        cpx     #LATCH_BANKS
        bne     @lr
        jsl     dg_pass_t
        jml     dg_stage_end
@lbad:  jsr     faddr_p
        jsl     dg_fail_t
        jsl     dg_memfail
        stz     dg_memok               ; the CPU's banks aren't its own: stages 4-6 would write over this run's RAM
        jml     dg_stage_end

; part_ptr: dg_p at part X's first byte (X kept). latch_ptr: dg_p at $4000 in the latch test's bank X, carry set if
; the bank's part doesn't answer. faddr_p: dg_faddr from dg_p.
part_ptr:
        stz     dg_p
        stz     dg_p + 1
        txa
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        sta     dg_p + 2
        rts
latch_ptr:
        stz     dg_p
        lda     #$40
        sta     dg_p + 1
        lda     f:latch_banks,x
        sta     dg_p + 2
        phx
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     f:bits,x
        plx
        and     dg_parts
        cmp     #1                     ; carry set: not answering
        rts
faddr_p:
        lda     dg_p
        sta     dg_faddr
        lda     dg_p + 1
        sta     dg_faddr + 1
        lda     dg_p + 2
        sta     dg_faddr + 2
        rts
latch_banks: .byte  $00, $01, $02, $04, $08, $10, $20, $40, $80, $7F, $EF
LATCH_BANKS = * - latch_banks
bits:       .byte   $01, $02, $04, $08, $10, $20, $40, $80

; --- stage 4: the parts answering, the address lines --------------------------------------------------------------
stage4: lda     #4
        jsl     dg_stage_begin
        TEST    "THE RAM CARD'S EIGHT PARTS ANSWERING"
        ldx     #0
@pa:    jsr     part_ptr
        lda     #$30                   ; at +$3000: part 0's is the tags' base, written over below anyway
        sta     dg_p + 1
        lda     #$55
        sta     [dg_p]
        lda     [dg_p]
        sta     dg_t
        lda     #$AA
        sta     [dg_p]
        lda     [dg_p]
        cmp     dg_t
        bne     :+
        lda     f:bits,x
        ora     dg_parts
        sta     dg_parts
:       inx
        cpx     #8
        bne     @pa
        lda     dg_parts
        bne     :+
        jsl     dg_pass_t
        jmp     @lines
:       jsl     dg_fail_t
        ldx     #0
@say:   lda     f:bits,x
        and     dg_parts
        JEQ     @sn
        DPUTS   "      RAM PART "
        txa
        ora     #'0'
        jsl     dg_putc
        DPUTS   ", $"
        txa
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        jsl     dg_hex
        DPUTS   "0000-$"
        txa
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        ora     #$1F
        jsl     dg_hex
        DPUTS   "FFFF: NOT ANSWERING"
        jsl     dg_crlf
@sn:    inx
        cpx     #8
        JNE     @say
@lines: TEST    "ADDRESS LINES A0-A23: A TAG AT EACH, READ BACK"
        lda     dg_memok
        bne     :+
        jsl     dg_skip_t
        DPUTS   "      STAGE 3 FAILED"
        jsl     dg_crlf
        jml     dg_stage_end
:       SETP    dg_p, DG_TAGBASE
        lda     #$FF
        sta     [dg_p]
        ldx     #0
@tw:    jsr     tag_ptr
        bcs     :+
        txa
        sta     [dg_q]
:       inx
        cpx     #24
        bne     @tw
        lda     [dg_p]                 ; the base, then each tag
        cmp     #$FF
        beq     @tr0
        sta     dg_fread
        sta     dg_m                   ; the line: the tag that landed on the base
        lda     #$FF
        sta     dg_fwrote
        jsr     faddr_p
        bra     @tbad
@tr0:   ldx     #0
@tr:    jsr     tag_ptr
        bcs     :+
        lda     [dg_q]
        sta     dg_fread
        stx     dg_fwrote
        cpx     dg_fread
        bne     @tagbad
:       inx
        cpx     #24
        bne     @tr
        jsl     dg_pass_t
        jml     dg_stage_end
@tagbad:
        stx     dg_m
        lda     dg_q
        sta     dg_faddr
        lda     dg_q + 1
        sta     dg_faddr + 1
        lda     dg_q + 2
        sta     dg_faddr + 2
@tbad:  jsl     dg_fail_t
        jsl     dg_memfail
        DPUTS   "      ADDRESS LINE A"
        lda     dg_m
        sta     dg_v
        stz     dg_v + 1
        stz     dg_v + 2
        stz     dg_v + 3
        jsl     dg_dec
        jsl     dg_crlf
        stz     dg_memok
        jml     dg_stage_end

; tag_ptr: dg_q at line X's tag (DG_TAGBASE with A<X> flipped); carry set if its part doesn't answer. X kept.
tag_ptr:
        stx     dg_t
        txa
        asl     a
        clc
        adc     dg_t
        tax                            ; 3 x
        lda     f:tags,x
        sta     dg_q
        lda     f:tags + 1,x
        sta     dg_q + 1
        lda     f:tags + 2,x
        sta     dg_q + 2
        ldx     dg_t
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        phx
        tax
        lda     f:bits,x
        plx
        and     dg_parts
        cmp     #1
        rts
tags:
        .repeat 24, n
        .faraddr DG_TAGBASE ^ (1 << n)
        .endrepeat

; --- stages 5 and 6: address in address, the march, by the kernels at $FB00 ----------------------------------------------
stage5: lda     #5
        jsl     dg_stage_begin
        TEST    "ADDRESS IN ADDRESS, 16-BIT, $000000-$EFFFFF"
        jsr     mem_ok
        bcc     :+
        jml     dg_stage_end
:       jsr     kernels
        stz     dg_first
        lda     #$EF
        sta     dg_last
        stz     dg_dir
        lda     #<k_aiaw
        sta     dg_kfn
        lda     #>k_aiaw
        sta     dg_kfn + 1
        jsr     mem_pass
        lda     #<k_aiar
        sta     dg_kfn
        lda     #>k_aiar
        sta     dg_kfn + 1
        jsr     mem_pass
        bcs     :+
        jsl     dg_pass_t
        jml     dg_stage_end
:       jsr     kfail
        jml     dg_stage_end

stage6: lda     #6
        jsl     dg_stage_begin
        TEST    "MARCH C-"
        jsr     mem_ok
        bcc     :+
        jml     dg_stage_end
:       jsl     dg_info_t
        jsr     kernels
        stz     dg_first
        lda     #$1F                   ; quick: the first part, background 0
        ldy     #1
        bit     dg_opt
        .assert DG_FULL = $04, error, "stage 6 tests DG_FULL as bit 2"
        lda     dg_opt
        and     #DG_FULL
        beq     :+
        lda     #$EF                   ; full: all 15 MB, four backgrounds
        ldy     #4
        bra     :++
:       lda     #$1F
:       sta     dg_last
        sty     dg_m                   ; the backgrounds to go
        stz     dg_m + 1               ; this one's index
@bg:    TEST    "BACKGROUND $"
        lda     dg_m + 1
        asl     a
        tax
        lda     f:backgrounds + 1,x
        jsl     dg_hex
        lda     f:backgrounds,x
        jsl     dg_hex
        ldy     #0                     ; the elements
@el:    phy
        tyx
        lda     f:elements,x           ; the kernel, its direction, what it reads (0 bg, 1 not), what it writes
        sta     dg_kfn
        tyx
        lda     f:elements + 1,x
        sta     dg_kfn + 1
        tyx
        lda     f:elements + 2,x
        sta     dg_dir
        tyx
        lda     f:elements + 3,x
        jsr     bg_word
        sta     dg_kr
        xba
        sta     dg_kr + 1
        tyx
        lda     f:elements + 4,x
        jsr     bg_word
        sta     dg_kw
        xba
        sta     dg_kw + 1
        jsr     mem_pass
        ply
        bcs     @bad
        tya
        clc
        adc     #5
        tay
        cpy     #ELEMENTS
        bne     @el
        jsl     dg_pass_t
        inc     dg_m + 1
        dec     dg_m
        bne     @bg
        jml     dg_stage_end
@bad:   jsr     kfail
        jml     dg_stage_end

; bg_word: A (0 or 1) to the background's word (A low, B high) or its complement. Y kept.
bg_word:
        pha
        lda     dg_m + 1
        asl     a
        tax
        lda     f:backgrounds + 1,x
        xba
        lda     f:backgrounds,x
        rep     #$20
        .a16
        plx                            ; (the 0 or 1, pushed 8 bits: pulled 8)
        .i8
        cpx     #0
        beq     :+
        eor     #$FFFF
:       sep     #$20
        .a8
        rts

backgrounds: .word  $0000, $5555, $3333, $0F0F
; March C-: up w0; up r0 w1; up r1 w0; down r0 w1; down r1 w0; up r0. The kernel, the direction, what it reads, writes.
elements:   .word   .loword(k_fill)
            .byte   0, 0, 0
            .word   .loword(k_rwup)
            .byte   0, 0, 1
            .word   .loword(k_rwup)
            .byte   0, 1, 0
            .word   .loword(k_rwdn)
            .byte   $80, 0, 1
            .word   .loword(k_rwdn)
            .byte   $80, 1, 0
            .word   .loword(k_rup)
            .byte   0, 0, 0
ELEMENTS = * - elements

; mem_ok: stages 5 and 6 run only if 3 and 4 found the addressing right; else their line says SKIP (carry set).
mem_ok: lda     dg_memok
        beq     :+
        clc
        rts
:       jsl     dg_skip_t
        DPUTS   "      STAGE 3 OR 4 FOUND THE ADDRESSING WRONG"
        jsl     dg_crlf
        sec
        rts

; kernels: the kernels into bank 0's $FB00-$FF7F (DG_KERN).
kernels:
        rep     #$30
        .a16
        .i16
        ldx     #.loword(__DGKERN_LOAD__)
        ldy     #.loword(__DGKERN_RUN__)
        lda     #__DGKERN_SIZE__ - 1
        mvn     #^__DGKERN_LOAD__, #^__DGKERN_RUN__
        sep     #$30
        .a8
        .i8
        rts
        .import __DGKERN_LOAD__, __DGKERN_RUN__, __DGKERN_SIZE__
        .assert __DGKERN_SIZE__ <= DG_KERN_SIZE, lderror, "the kernels must fit in $FB00-$FF7F"

; mem_pass: the kernel dg_kfn over each bank from dg_first to dg_last (up, or down with dg_dir's bit 7), but those of
; a part that doesn't answer; in bank 0, $0000-$F7FF but the direct page and stack. Carry set at a failure: dg_bank,
; dg_u the offset, dg_t the word read, dg_kr the word that should have been.
mem_pass:
        bit     dg_dir
        bmi     @down
        lda     dg_first
        sta     dg_bank
@up:    jsr     bank_run
        bcs     @bad
        lda     dg_bank
        cmp     dg_last
        beq     @done
        inc     dg_bank
        bra     @up
@down:  lda     dg_last
        sta     dg_bank
@dn:    jsr     bank_run
        bcs     @bad
        lda     dg_bank
        cmp     dg_first
        beq     @done
        dec     dg_bank
        bra     @dn
@done:  clc
@bad:   rts

bank_run:
        lda     dg_bank
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     f:bits,x
        and     dg_parts
        beq     :+
        clc                            ; a part not answering: stage 4 named it
        rts
:       lda     dg_bank
        bne     @whole
        bit     dg_dir
        bmi     @b0dn
        jsr     @lo
        bcs     @r
        jmp     @hi
@b0dn:  jsr     @hi
        bcs     @r
        jmp     @lo
@whole: stz     dg_kstart
        stz     dg_kstart + 1
        stz     dg_kend
        stz     dg_kend + 1
        jmp     run_k
@lo:    lda     dg_cand                ; $0000 to the direct page, if it isn't at 0
        ora     dg_cand + 1
        clc
        beq     @r
        stz     dg_kstart
        stz     dg_kstart + 1
        lda     dg_cand
        sta     dg_kend
        lda     dg_cand + 1
        sta     dg_kend + 1
        jmp     run_k
@hi:    rep     #$20                   ; past the direct page and stack to the system area
        .a16
        lda     dg_cand
        clc
        adc     #$200
        sta     dg_kstart
        lda     #BANK0_SYS
        sta     dg_kend
        sep     #$20
        .a8
        jmp     run_k
@r:     rts

; run_k: the kernel dg_kfn (in bank 0) on dg_kstart-dg_kend, the data bank dg_bank, the pattern dg_bank twice; A, X
; and Y 16 bits for it. Carry as it says: set, dg_t the word read and dg_u where.
run_k:  lda     dg_bank
        sta     dg_kpat
        sta     dg_kpat + 1
        pha
        plb
        rep     #$30
        .a16
        .i16
        phk
        per     @ret - 1
        sep     #$20
        .a8
        lda     #0                     ; the kernel's bank, then its address less 1: RTL "returns" into it
        pha
        rep     #$20
        .a16
        lda     dg_kfn
        dec     a
        pha
        rtl
@ret:   bcc     :+
        sta     dg_t
        stx     dg_u
:       sep     #$30
        .a8
        .i8
        rts

; kfail: a kernel's failure as a test's: the byte that differs, its address, what it read and should have.
kfail:  lda     dg_t
        cmp     dg_kr
        bne     @lo
        lda     dg_t + 1
        sta     dg_fread
        lda     dg_kr + 1
        sta     dg_fwrote
        rep     #$20
        .a16
        lda     dg_u
        inc     a
        sta     dg_faddr
        sep     #$20
        .a8
        bra     @b
@lo:    sta     dg_fread
        lda     dg_kr
        sta     dg_fwrote
        lda     dg_u
        sta     dg_faddr
        lda     dg_u + 1
        sta     dg_faddr + 1
@b:     lda     dg_bank
        sta     dg_faddr + 2
        jsl     dg_fail_t
        jsl     dg_memfail
        rts

; --- stage 15: the summary, then the loop or the end ------------------------------------------------------------------
summary:
        lda     #15
        sta     dg_stage
        ldx     #1
        stz     dg_nfail
:       lda     dg_res,x
        cmp     #DR_FAIL
        bne     :+
        inc     dg_nfail
:       inx
        cpx     #15
        bne     :--
        lda     #DO_BOTH
        sta     dg_out
        jsr     fail_row
        lda     #18
        jsr     at_row
        lda     #$0D
        jsl     dg_putc
        lda     dg_nfail
        bne     :+
        DPUTS   "RESULT: ALL PASSED"
        lda     #$FF
        bra     @lights
:       DPUTS   "RESULT: "
        lda     dg_nfail
        sta     dg_v
        stz     dg_v + 1
        stz     dg_v + 2
        stz     dg_v + 3
        jsl     dg_dec
        DPUTS   " FAILED"
        lda     dg_nfail
        ora     #$C0
@lights:
        pha
        jsl     dg_lights
        DPUTS   "    LIGHTS "
        pla
        jsl     dg_hex
        jsl     dg_crlf
        lda     dg_opt
        and     #DG_LOOP
        beq     @end
        jsl     dg_key                 ; the loop: on, unless a key came
        bcs     @end
        lda     #DO_COM
        sta     dg_out
        rts
@end:   lda     #19
        jsr     at_row
        lda     #$0D
        jsl     dg_putc
        DPUTS   "ANY KEY: THE BIOS AFRESH"
        jsl     dg_crlf
        lda     #DO_COM
        sta     dg_out
:       jsl     dg_key                 ; what came before the question, gone
        bcs     :-
:       jsl     dg_key
        bcc     :-
        ; fall into dg_finish: both start the BIOS afresh, whose boot ends in its monitor (BIOS 0.3 has no OS boot)

; dg_finish: what the run changed put back as /RESET leaves it (page 7's dg_restore7), then BIOS_COLD.
dg_finish:
        AXY8
        jsl     dg_restore7
        jml     BIOS_COLD

; --- the kernels, run from bank 0's $FB00-$FF7F (the BIOS's line, key ring, sector buffer and stack, all idle while
; the diagnostics run, and proved by stage 2): A, X and Y 16 bits, the data bank the bank under test, the words from
; dg_kstart to dg_kend (0: the bank's end). Unrolled, 16 words a turn for the writes and 8 for the reads (a
; branch's reach), as each range is a multiple of 512 bytes. A failure: carry set, A the word read, X its offset, and
; dg_kr the word that should have been.
        .segment "DGKERN"
        .a16
        .i16
K_W             = 16                   ; words a turn: the writes,
K_R             = 8                    ;   the reads

k_aiaw: ldx     dg_kstart              ; address in address: each word its offset plus the bank twice
@turn:  txa
        clc
        adc     dg_kpat
        .repeat K_W, i
        sta     a:2 * i,x
        .if i < K_W - 1
        inc     a
        inc     a
        .endif
        .endrepeat
        txa
        clc
        adc     #2 * K_W
        tax
        cpx     dg_kend
        bne     @turn
        clc
        rtl

k_aiar: ldx     dg_kstart              ; and read back
        bra     @turn
@bad:   txa                            ; a word of the turn differs: which
        clc
        adc     dg_kpat
:       cmp     a:$0000,x
        bne     :+
        inc     a
        inc     a
        inx
        inx
        bra     :-
:       sta     dg_kr
        lda     a:$0000,x
        sec
        rtl
@turn:  txa
        clc
        adc     dg_kpat
        .repeat K_R, i
        cmp     a:2 * i,x
        bne     @bad
        .if i < K_R - 1
        inc     a
        inc     a
        .endif
        .endrepeat
        txa
        clc
        adc     #2 * K_R
        tax
        cpx     dg_kend
        bne     @turn
        clc
        rtl

k_fill: ldx     dg_kstart              ; up: write kw
@turn:  lda     dg_kw
        .repeat K_W, i
        sta     a:2 * i,x
        .endrepeat
        txa
        clc
        adc     #2 * K_W
        tax
        cpx     dg_kend
        bne     @turn
        clc
        rtl

k_rwup: ldx     dg_kstart              ; up: read kr, write kw
        bra     @turn
@bad:   lda     a:$0000,x              ; the turn's words before it hold kw now: the first that doesn't
        cmp     dg_kw
        bne     :+
        inx
        inx
        bra     @bad
:       sec
        rtl
@turn:  .repeat K_R, i
        lda     a:2 * i,x
        cmp     dg_kr
        bne     @bad
        lda     dg_kw
        sta     a:2 * i,x
        .endrepeat
        txa
        clc
        adc     #2 * K_R
        tax
        cpx     dg_kend
        bne     @turn
        clc
        rtl

k_rwdn: ldx     dg_kend                ; down: read kr, write kw
        bra     @turn
@bad:   txa                            ; the turn's words above it hold kw now: the first from the top that doesn't
        clc
        adc     #2 * (K_R - 1)
        tax
:       lda     a:$0000,x
        cmp     dg_kw
        bne     :+
        dex
        dex
        bra     :-
:       sec
        rtl
@turn:  txa
        sec
        sbc     #2 * K_R
        tax
        .repeat K_R, i
        lda     a:2 * (K_R - 1 - i),x
        cmp     dg_kr
        bne     @bad
        lda     dg_kw
        sta     a:2 * (K_R - 1 - i),x
        .endrepeat
        cpx     dg_kstart
        bne     @turn
        clc
        rtl

k_rup:  ldx     dg_kstart              ; up: read kr
        bra     @turn
@bad:   lda     a:$0000,x              ; which
        cmp     dg_kr
        bne     :+
        inx
        inx
        bra     @bad
:       sec
        rtl
@turn:  .repeat K_R, i
        lda     a:2 * i,x
        cmp     dg_kr
        bne     @bad
        .endrepeat
        txa
        clc
        adc     #2 * K_R
        tax
        cpx     dg_kend
        bne     @turn
        clc
        rtl
