; diag.inc: what the ROM's diagnostics share, flash pages 6 and 7 (hw/diag.md; hw/bios.md, "The diagnostics").
;
; Page 6 is in slot 1 ($FD0000) and page 7 in slot 2 ($FE0000) for the whole run: core.s's diag_enter puts them there
; and jumps to page 6's diag_start, and nothing in the run switches either slot (slot 0 is the stages' own, for
; reading the flash page by page). A call from one page to the other is a plain JSL.
;
; Stages 0-2 (page 6) run with no RAM: no stack, no direct page, every access long, the options and stage 1's
; findings kept in the stack pointer S (never pushed to) and the RAM tests' base in D. Their failures that stop the
; run go to dg_fatal, which needs no RAM either. From stage 3 on the run has the RAM stage 2 proved: its direct page
; and stack in the 512 bytes stage 2 chose in bank 0 (dg_cand), bank 0's system area as the BIOS's image, and the
; rest of the CPU's RAM as the memory stages left it. The core's console routines (core.s's putc, puts, puthex) are
; called with D = the diagnostics' direct page, where they keep their own variables at their offsets ($00-$3F); the
; diagnostics' own are at $40 up (the DGZP segment, bios.cfg).

        .include "bios.inc"

; The diagnostics' version, the report's header line.
DG_MAJOR        = 0
DG_MINOR        = 1

; The header at the start of each page: "OO2DIAG" and the page's digit, then the version. core.s checks page 6's
; before it hands over, so an erased or foreign page 6 is never entered.
DG_SIG_LEN      = 8

; The options are bios.inc's DG_ASK, DG_LOOP and DG_FULL.

; What stages 1-2 found, kept in S's high byte until there is RAM (then in dg_flags).
DF_PAGE         = $0F                  ; the first flash page whose sum was wrong, plus 1 (0: none)
DF_ROMPG        = $10                  ; ROMPG0 didn't read back what was written
DF_SLOTS        = $20                  ; a slot didn't show the page named
DF_CAND         = $40                  ; $0000-$01FF failed, so the direct page and stack moved up

NMI_STUB        = $00FFC0              ; the system area's free bytes: a JML to the diagnostics' NMI handler

; A stage's result (dg_res).
DR_NONE         = 0
DR_PASS         = 1
DR_FAIL         = 2
DR_SKIP         = 3

; The breakpoint test's address, DG_BP_ADDR, is bios.inc's: core.s's reset needs it too.

; RAM the run uses once the memory stages have passed (bank 0, below the system area; the memory stages test it
; again on the loop's next pass, which is why nothing here outlives a stage).
DG_BUF          = $00C000              ; 4 KB: a pattern (P4, D3)
DG_BUF2         = $00D000              ; 4 KB: what came back
DG_EV           = $00E000              ; 256 bytes: the last event, whole
DG_CMD          = $00E100              ; 256 bytes: a command record being built
DG_SEC          = $00E200              ; three sectors: SD3's three ways ($E200, $E400, $E600)
DG_SMALL        = $00E800              ; small things: a fill's source byte, the mirror's four bytes
DG_CPU1         = $00EA00              ; 512 bytes: NB9's program for CPU 1 (bank 0, START1's), then its counts
DG_KERN         = $00FB00              ; the memory stages' kernels, copied here to run without the ROM's waits: the
DG_KERN_SIZE    = $0480                ;   BIOS's line, key ring, sector buffer and stack, idle while the run goes on
DG_TAGBASE      = $003000              ; stage 4's tags: this address and it with each address line flipped
DG_DMA_A        = $100000              ; stage 8's RAM: part 0, past bank 0
DG_DMA_B        = $110000
DG_DMA_C        = $120000

; The figures, from HZ (backplane.inc): a millisecond's native cycles and the clock's 0.1%.
DG_CYC_MS       = (HZ + 500) / 1000                ; 10,227
DG_HZ_TOL       = HZ / 1000                        ; NB7: within 0.1%
DG_MS_SEC_TOL   = 3                                ; NB6: a DS3231 second, 1,000 ms of the timebase, give or take 3

; --- the diagnostics' direct page variables, from $40 (the core's are below) ------------------------------------------
.globalzp dg_opt, dg_flags, dg_cand, dg_pass, dg_stage, dg_res, dg_nfail, dg_sfail, dg_sskip, dg_spass
.globalzp dg_fstage, dg_faddr, dg_fread, dg_fwrote, dg_fset, dg_col, dg_out, dg_cards, dg_parts, dg_memok
.globalzp dg_hz, dg_t, dg_u, dg_p, dg_q, dg_kstart, dg_kend, dg_kr, dg_kw, dg_kpat, dg_bank, dg_n, dg_m
.globalzp dg_mod, dg_blk, dg_head, dg_tail, dg_rec, dg_cls, dg_irqn, dg_s, dg_scr, dg_crc, dg_ms
.globalzp dg_sub, dg_v, dg_w, dg_ch, dg_xlen, dg_name

; Output modes (dg_out).
DO_COM          = 0                    ; COM1 only: a test's line, a detail
DO_BOTH         = $80                  ; COM1 and the screen, once it is up: a stage's line
DO_SCREEN       = $40                  ; the screen only: the form redrawn

; Page 6's library, called by JSL from page 7 (diag6.s).
.global dg_putc, dg_puts, dg_hex, dg_crlf, dg_space, dg_dec, dg_test, dg_pass_t, dg_fail_t, dg_skip_t, dg_info_t
.global dg_warn_t, dg_detail, dg_memfail, dg_stage_begin, dg_stage_end, dg_probe, dg_key, dg_wait_ms, dg_ms_now
.global dg_lights, dg_pads, dg_hex16, dg_hex24
; Page 7's stages and helpers, called by JSL from page 6 (diag7.s).
.global dg_stage7, dg_stage8, dg_stage9, dg_stage10, dg_stage11, dg_stage12, dg_stage13, dg_stage14, dg_restore7
.global dg_screen_redraw
; The core's (core.s), for the screen and the console.
.global scr_out, diag_enter, BIOS_COLD

; A test's line: its name, then dg_pass_t, dg_fail_t, dg_skip_t, dg_info_t or dg_warn_t end it.
.macro TEST name
        ; No label of its own (a macro's .local would end the caller's @ labels' scope): the string's address is
        ; counted back from each LDA's, the string ending where the first begins and each LDA/STA pair 4 bytes.
        bra     * + 2 + .strlen(name) + 1
        .byte   name, 0
        lda     #<(* - .strlen(name) - 1)
        sta     ptr
        lda     #>(* - 4 - .strlen(name) - 1)
        sta     ptr + 1
        lda     #^(* - 8 - .strlen(name) - 1)
        sta     ptr + 2
        jsl     dg_test
.endmacro

; A string to the output, by the core's ptr.
.macro DPUTS str
        ; No label of its own (a macro's .local would end the caller's @ labels' scope): the string's address is
        ; counted back from each LDA's, the string ending where the first begins and each LDA/STA pair 4 bytes.
        bra     * + 2 + .strlen(str) + 1
        .byte   str, 0
        lda     #<(* - .strlen(str) - 1)
        sta     ptr
        lda     #>(* - 4 - .strlen(str) - 1)
        sta     ptr + 1
        lda     #^(* - 8 - .strlen(str) - 1)
        sta     ptr + 2
        jsl     dg_puts
.endmacro

; The same at a label.
.macro DPUTL addr
        lda     #<(addr)
        sta     ptr
        lda     #>(addr)
        sta     ptr + 1
        lda     #^(addr)
        sta     ptr + 2
        jsl     dg_puts
.endmacro

; A long pointer in the direct page set to a constant.
.macro SETP p, addr
        lda     #<(addr)
        sta     p
        lda     #>(addr)
        sta     p + 1
        lda     #^(addr)
        sta     p + 2
.endmacro
