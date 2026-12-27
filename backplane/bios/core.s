; core.s: the OO-2 BIOS's core, flash page 0, always at ROM_FIXED ($FF0000) (bios.inc; hw/bios.md).
;
; What is here: the jump table (PROVISIONAL), the reset and the boot's first steps (hw/design.md, "Boot"), the far
; call through which one page calls another, the console (COM1 and the video card's text layer), the keys (COM1 and
; the USB keyboard, both by interrupt into one ring), the millisecond timer, and the system area's image: the 2 KB
; that the boot copies into bank 0 at $00F800 (the direct page, the interrupts' entry code and handlers, the IRQ
; vector table at IVBASE, and the vectors).
;
; The boot (hw/design.md, "Boot", steps 1-5):
;   1. reset: the CPU starts in emulation mode, reading its reset vector at $00FFFC through the boot shadow, which
;      answers bank 0's reads from this page. The first instructions go native and jump long to `cold`, in ROM_FIXED;
;   2. the copy: the system area's image, $FFF800-$FFFFFF, into bank 0's RAM at $00F800 by one MVN (read by the ROM's
;      addresses, written by bank 0's, the shadow still on);
;   3. the shadow off (BOOTCTL 0): bank 0 is RAM, the vectors and the IRQ table with it; the stack and the direct page
;      are set in the system area;
;   4. the bridge (IVBASE, the ROM's pages, the flash's write enable off), DMA (every channel stopped, the master
;      enable on), COM1 (19,200 8-N-1, its receive interrupt), the USB keyboard's interrupt and Pause/Break; then
;      interrupts on;
;   5. the rest, in the drivers' pages by far calls: Apple IIe mode at once if the Console card's switch 20 is up
;      (page 2's launcher, BIOS 0.5, proposed); else the sound card (page 2), the video card's console and the boot
;      splash with its sound (page 2), the banner, the card table (page 2), the OS boot (page 1's os_boot: BOOT.BIN
;      from the SD card, BIOS 0.7), then, if nothing was booted, the monitor (page 1).
;
; The sound card's commands are here too, in the fixed page, as the console's bell (BEL), the jump table's BEEP and
; STOP, Break and the drivers' pages all reach them: snd_call sends a record into its command ring and waits for the
; REPLY (hw/bios.md, "The sound card").

        .include "bios.inc"

        .export BIOS_COLD, BIOS_MONITOR, BIOS_PUTC, BIOS_GETC, BIOS_KEYHIT, BIOS_PUTHEX, BIOS_FARCALL, BIOS_VERSION
        .export BIOS_DIAG, BIOS_BEEP, BIOS_STOP, BIOS_APPLE, scr_out, diag_enter
        .import video_init, card_table, monitor, sound_init

SER_MODULE      = (SER - IO_BASE) / IO_BLOCK     ; 6: the serial card's IRQ entry
USB_MODULE      = (USB - IO_BASE) / IO_BLOCK     ; $B: the USB card's
ATTR            = $07                  ; the console's colours: light grey (7) on black (0)
SCR_ROWS        = 30                   ; the text layer: 80 x 30 cells of a character and its attribute
SCR_COLS        = 80
SCR_PITCH       = SCR_COLS * 2
TIMEOUT_MS      = 1000                 ; how long any wait waits (the device protocol's READY: 1 s)
BEEP_HZ         = 800                  ; BIOS_BEEP's pitch, the OO-1's ($C818's X = $A2)
SND_TAG         = $5A                  ; the tag of the core's sound commands
VSCROLL_AT      = VIDEO_L0_VSCROLL - VIDEO  ; layer 0's VSCROLL, an offset into the video card's block

; --- the direct page ----------------------------------------------------------------------------------------------
; Zero at the boot: the copy brings the image's zeros. Each file's own variables are in its own .zeropage; these
; are the ones several files use (bios.inc).
        .zeropage
ptr:            .res    3              ; puts's string
tmp:            .res    4              ; the core's scratch: putc (the screen's scr_at) changes it
t0:             .res    2              ; ms_start's count
fc_ptr:         .res    3              ; the far call's inline bytes
fc_target:      .res    3              ;   its target, jumped to through bank 0 (BIOS_DP + fc_target)
fc_page:        .res    1
fc_a:           .res    1              ;   the target's A and X, kept while the slot is put back
fc_x:           .res    1
fc_c:           .res    1
kb_head:        .res    1              ; the key ring: the interrupts put at the head,
kb_tail:        .res    1              ;   getc takes from the tail
scr_on:         .res    1              ; bit 7: the screen is up (cards.s's video_init)
scr_cells:      .res    3              ; the text layer's cells, at their aperture address
scr_row:        .res    1              ; the cursor: the screen's row, 0-29,
scr_col:        .res    1              ;   and column, 0-79
scr_top:        .res    1              ; the cells' row at the screen's top: VSCROLL / 16
scr_cur:        .res    3              ; a cell's aperture address (scr_at)
scr_curch:      .res    1              ; what `cursor` puts in the cursor's cell
vblk:           .res    3              ; the video card's block, for VSCROLL and SPLASH
spl_on:         .res    1              ; bit 7: the splash is playing, its handle to free once SPLASH reads 0
; The sound card's, used with D = BIOS_DP alone (the bell switches to it, so the diagnostics' direct page is never
; touched): past the core's console variables, which the diagnostics keep below $40 in theirs.
snd_on:         .res    1              ; bit 7: the card is up (cards.s's sound_init); bit 6: the boot sound loaded
snd_head:       .res    2              ; DP_CMDHEAD as the BIOS last wrote it
snd_tail:       .res    2              ; DP_EVTTAIL as the BIOS last wrote it
snd_cmd:        .res    3              ; the record snd_call sends
snd_rec:        .res    2              ; a record's length, 4-byte aligned
snd_ptr:        .res    3              ; into the card's rings
snd_want:       .res    1              ; the event kind snd_wait waits for
snd_buf:        .res    12             ; a record built at run time: BEEP's
        .assert * <= $40, error, "the core's direct page variables must stay below $40 (the diagnostics' start there)"

; --- the jump table, at $FF0000 -----------------------------------------------------------------------------------
; Four bytes each (a JML). Five are FROZEN AT OODOS 2.0, the ones OODOS 2.x uses (its decision D7, the owner,
; 2026-12-04): BIOS_COLD, BIOS_MONITOR, BIOS_VERSION, BIOS_DIAG and BIOS_APPLE keep their addresses, registers and
; meaning, and only grow. The rest are PROVISIONAL (the owner, 2026-12-03: the plan's decision 3), the ROM's own, for
; programs the monitor runs (hw/bios.md, "The jump table").
;
; Call with JSL in native mode, A, X and Y 8 bits; any direct page and data bank, which are kept. Each returns with
; A, X and Y 8 bits; the carry where it says; the other flags undefined.
        .segment "JUMPS"
BIOS_COLD:      jml     cold           ; $FF0000: start again as at reset, the boot shadow aside (FROZEN at 2.0)
BIOS_MONITOR:   jml     j_monitor      ; $FF0004: the monitor, afresh: the system area too (FROZEN at 2.0)
BIOS_PUTC:      jml     j_putc         ; $FF0008: A to the console (COM1 and the screen)
BIOS_GETC:      jml     j_getc         ; $FF000C: wait for a key: A
BIOS_KEYHIT:    jml     j_keyhit       ; $FF0010: a key? carry set and A, or carry clear
BIOS_PUTHEX:    jml     j_puthex       ; $FF0014: A as two hex digits
BIOS_FARCALL:   jml     far_call       ; $FF0018: the far call: JSL, then the target's address and its page
BIOS_VERSION:   jml     j_version      ; $FF001C: A the BIOS's major version, X its minor (FROZEN at 2.0)
BIOS_DIAG:      jml     diag_enter     ; $FF0020: the diagnostics, A the options (DG_ASK, DG_LOOP, DG_FULL); they never
                                       ;   come back, but with carry set if pages 6-7 hold none (FROZEN at 2.0)
BIOS_BEEP:      jml     j_beep         ; $FF0024: the sound card's BEEP, 800 Hz for A x 10 ms (A = 0: 250 ms); carry
                                       ;   set if there is no sound card, or it refused or didn't answer
BIOS_STOP:      jml     j_stop         ; $FF0028: the sound card's STOP: every sound stopped; carry set as BEEP's
BIOS_APPLE:     jml     j_apple        ; $FF002C: Apple IIe mode, A the image (0-3, or $FF the first there is); never
                                       ;   back, but with carry set if there is no such image (BIOS 0.5) (FROZEN at 2.0)

; SYS_COPY: the system area's image into bank 0 by one MVN, read by its ROM addresses (which the boot shadow doesn't
; touch) and written to bank 0's RAM whether the shadow is on or not; then the shadow off (bank 0 is RAM from the next
; cycle), S at STACK_TOP and D at BIOS_DP. Native mode, interrupts off. Nothing in RAM survives the copy, so D carries
; a word through it, which comes back in A. Ends with A, X and Y 16 bits and the data bank 0.
.macro SYS_COPY
        AXY16
        ldx     #.loword(ROM_FIXED + BANK0_SYS)
        ldy     #BANK0_SYS
        lda     #$10000 - BANK0_SYS - 1
        mvn     #^ROM_FIXED, #$00
        AXY8
        lda     #0
        sta     f:NB_BOOTCTL
        AXY16
        lda     #STACK_TOP
        tcs
        tdc
        tax                            ; the word carried
        lda     #BIOS_DP
        tcd
        txa
.endmacro

; A jump table entry's gate: the BIOS's direct page for the call, the caller's back after.
.macro GATE routine
        phd
        pea     BIOS_DP
        pld
        jsl     routine
        pld
        rtl
.endmacro

        .code
        .a8
        .i8
j_putc:         GATE    putc
j_getc:         GATE    getc
j_keyhit:       GATE    keyhit
j_puthex:       GATE    puthex
j_beep:         GATE    snd_beep
j_stop:         GATE    snd_stop
; BIOS_APPLE's (BIOS 0.8): the image looked for first with no RAM of the BIOS's (iie_seek, the caller's stack
; alone), so a refusal changes nothing a booted system owns: said on COM1 alone, as the system left the line, and back
; with carry set. With an image there, the system area and the interrupts afresh (SYS_COPY, sys_init), whatever the
; caller did with bank 0, and the launcher, which never comes back but if the image's DMA copy fails: then the monitor.
j_apple:        jsl     iie_seek
                bcc     @there
                rep     #$10
                .i16
                cmp     #IIE_ANY
                bne     @one
                ldx     #.loword(s_anone)
                jsr     com1_puts
                bra     @no
@one:           pha
                ldx     #.loword(s_anoimage)
                jsr     com1_puts
                pla
                jsr     com1_hex
                lda     #$0D
                jsr     com1_putc
                lda     #$0A
                jsr     com1_putc
@no:            AXY8
                sec
                rtl
@there:         sei
                cld
                clc
                xce
                AXY16
                and     #$00FF
                tcd                    ; the image, carried through the copy
                sep     #$20
                .a8
                CPU1_STOP              ; (BIOS 0.16: before bank 0 and the IIe's RAM are written again; A is free)
                SYS_COPY
                AXY8
                pha
                jsr     sys_init
                pla
                FAR     apple_launch, PAGE_CARDS
                jmp     mon_cards      ; (the copy didn't end: said; the monitor)
j_version:      lda     #BIOS_MINOR
                tax
                lda     #BIOS_MAJOR
                rtl

; --- 1-5. The boot -----------------------------------------------------------------------------------------------
; The reset vector ($00FFFC, through the shadow) brings the CPU here at this code's bank 0 offset, in emulation mode.
reset:  sei
        clc
        xce                            ; native, A and X still 8 bits
        jml     reset_check            ; into ROM_FIXED: the ROM runs from its own addresses from here

; DIAG_CHECK: slot 1 shows page 6 and slot 2 page 7; on to `none` unless each starts with its signature ("OO2DIAG6",
; "OO2DIAG7"). No RAM: A and the flags only (X and Y kept: the comparison is by an unrolled run of long loads).
.macro DIAG_CHECK none
        lda     #PAGE_DIAG6
        sta     f:NB_ROMPG1
        lda     #PAGE_DIAG7
        sta     f:NB_ROMPG2
        .repeat 7, i
        lda     f:ROM_SLOT1 + i
        cmp     f:dg_sig + i
        JNE     none
        lda     f:ROM_SLOT2 + i
        cmp     f:dg_sig + i
        JNE     none
        .endrepeat
        lda     f:ROM_SLOT1 + 7
        cmp     #'6'
        JNE     none
        lda     f:ROM_SLOT2 + 7
        cmp     #'7'
        JNE     none
.endmacro

; A hard reset's own first steps, before the boot, with no RAM (the shadow still on, so nothing is read from bank 0's
; RAM and nothing is pushed): the breakpoint's rule, then the diagnostics' switch (hw/diag.md, "What carries").
;
; The breakpoint: /RESET leaves the Console card's BPADDR and BPCTRL as they were, so a breakpoint set before START
; catches an address in the boot. The one the diagnostics' stage 14 arms, at DG_BP_ADDR, is turned off here, and only
; that one: a reset in the middle of that test leaves nothing armed that a later run's memory stages would halt on.
;
; The switch: switch 19 up asks for the diagnostics. The lights show $A5 and COM1 asks; CONT on the panel or Y (on
; COM1 or the USB keyboard) within 5 s goes into them, with switches 16-18 as the options; any other key, or nothing,
; boots. A key pressed before the reset doesn't count: KEYS is read once first, which clears it.
reset_check:
        AXY8
        lda     f:CONSOLE_ID
        cmp     #CONSOLE_ID_V2
        JNE     cold                   ; no Console card: no breakpoint, no switches
        lda     f:CONSOLE_ID           ; read twice, agreeing (a floating bus doesn't)
        cmp     #CONSOLE_ID_V2
        JNE     cold
        lda     f:CONSOLE_BPADDR
        cmp     #<DG_BP_ADDR
        bne     @switch
        lda     f:CONSOLE_BPADDR + 1
        cmp     #>DG_BP_ADDR
        bne     @switch
        lda     f:CONSOLE_BPADDR + 2
        cmp     #^DG_BP_ADDR
        bne     @switch
        lda     #0
        sta     f:CONSOLE_BPCTRL       ; the diagnostics' breakpoint off; its HIT cleared
        lda     #$02
        sta     f:CONSOLE_STATUS
@switch:
        lda     f:CONSOLE_SWR + 2
        and     #DG_SWITCH19
        JEQ     cold
        SERSET
        lda     #CONSOLE_CT_SHOW
        sta     f:CONSOLE_CTRL
        lda     #$A5                   ; the prompt waiting
        sta     f:CONSOLE_DISPLAY
        ldx     #0
@ask:   lda     f:s_ask,x              ; the question on COM1, no stack: the string by X
        beq     @asked
        xba
:       lda     f:COM1 + UART_LSR
        and     #UART_LSR_THRE
        beq     :-
        xba
        sta     f:COM1 + UART_THR
        inx
        bra     @ask
@asked: lda     f:CONSOLE_KEYS         ; what was pressed before now, cleared
        lda     f:USB_KEYCLR           ;   and the USB card's strobe
        lda     #NB_TB_MSF | NB_TB_OVR
        sta     f:NB_TBCTL             ; the tick's flag cleared: each new one is a millisecond
        rep     #$10
        .i16
        ldx     #5000                  ; 5 s of ticks
@wait:  lda     f:CONSOLE_KEYS
        and     #$08                   ; CONT
        bne     @go
        lda     f:COM1 + UART_LSR
        and     #UART_LSR_DR
        beq     @usb
        lda     f:COM1 + UART_RBR
        bra     @key
@usb:   lda     f:USB_ID
        CARD_AT_LEAST USB_ID_V2        ; (BIOS 0.11: $B2 or a later revision)
        bcs     @tick
        lda     f:USB_KEY
        bpl     @tick
        sta     f:USB_KEYCLR
@key:   and     #$5F                   ; a capital (and the strobe gone)
        cmp     #'Y'
        beq     @go
        bra     @boot                  ; any other key boots
@tick:  lda     f:NB_TBCTL
        bpl     @wait
        lda     #NB_TB_MSF
        sta     f:NB_TBCTL
        dex
        bne     @wait
@boot:  AXY8
        lda     #0
        sta     f:CONSOLE_CTRL         ; the lights show the bus again
        jml     cold
@go:    AXY8
        lda     f:CONSOLE_SWR + 2
        and     #DG_OPTS
        tay
        DIAG_CHECK @none
        tya
        jml     DG_ENTRY               ; never comes back
@none:  ldx     #0
@say:   lda     f:s_nodiag,x
        JEQ     @boot
        xba
:       lda     f:COM1 + UART_LSR
        and     #UART_LSR_THRE
        beq     :-
        xba
        sta     f:COM1 + UART_THR
        inx
        bra     @say

; BIOS_DIAG's: the diagnostics, A the options, from either mode, never back (but carry set and the slots as they
; were if pages 6-7 hold no diagnostics). Interrupts off; slot 1 shows page 6 and slot 2 page 7, and page 6's entry
; takes over with no RAM assumed (diag6.s's diag_start).
diag_enter:
        sei
        clc
        xce
        AXY8
        and     #DG_OPTS
        tay
        lda     f:NB_ROMPG1            ; kept in X's high half and B while the pages are checked
        xba
        lda     f:NB_ROMPG2
        rep     #$10
        .i16
        tax
        DIAG_CHECK @none
        tya
        jml     DG_ENTRY
@none:  txa                            ; (X: ROMPG2 low, ROMPG1 high)
        sta     f:NB_ROMPG2
        xba
        sta     f:NB_ROMPG1
        AXY8
        sec
        rtl


; BIOS_COLD's too: a program's way back to a fresh start, from either mode. On the dual-816 card CPU 1 is stopped
; first (BIOS 0.16), before the system area is written again under it: a /RESET has already held it, but BIOS_COLD
; may come from a system that left it running.
cold:   sei
        cld
        clc
        xce
        sep     #$20
        .a8
        CPU1_STOP
        ; 2-3. The system area afresh, the shadow off, the stack and the direct page (SYS_COPY); 4. the bridge, DMA,
        ;    every interrupt source but the BIOS's off, COM1 and the USB keyboard, interrupts on (sys_init).
        SYS_COPY
        AXY8
        jsr     sys_init
        ; 5. The rest. COM1 starts on a fresh line before the screen is up. The sound card first: the splash, at the
        ;    end of video_init, loads its sound into it.
        jsl     crlf
        ;    Switch 20 up: Apple IIe mode, the first image there is, before anything else starts (hw/bios.md, "Apple
        ;    IIe mode"). With none, the launcher says so and the boot goes on.
        lda     f:CONSOLE_ID
        cmp     #CONSOLE_ID_V2
        bne     @native
        lda     f:CONSOLE_ID           ; read twice, agreeing
        cmp     #CONSOLE_ID_V2
        bne     @native
        lda     f:CONSOLE_SWR + 2
        and     #APPLE_SWITCH20
        beq     @native
        PUTS    s_switch20
        lda     #IIE_ANY
        FAR     apple_launch, PAGE_CARDS ; back only when there is no image
@native:
        FAR     sound_init, PAGE_CARDS
        lda     #$80                   ; the screen, and the splash
        FAR     video_init, PAGE_CARDS
        PUTS    banner
        FAR     card_table, PAGE_CARDS
        lda     #$80                   ; the OS boot, the reset's: back only when nothing was booted
        FAR     os_boot, PAGE_MONITOR
        jmp     monitor_entry          ; the monitor, the boot's console as it is (not j_monitor's afresh)

; BIOS_MONITOR's (BIOS 0.8), from either mode, whatever a booted system did with bank 0 and the cards: the system
; area and the interrupts afresh as the cold boot sets them (SYS_COPY, sys_init), then the console's cards (mon_cards):
; the sound card reset (its sounds stopped, the bell back) and the screen made again, with no splash; then the monitor.
j_monitor:
        sei
        cld
        clc
        xce
        sep     #$20
        .a8
        CPU1_STOP                      ; (BIOS 0.16: before the system area is written again)
        SYS_COPY
        AXY8
        jsr     sys_init
mon_cards:
        FAR     sound_init, PAGE_CARDS
        lda     #0                     ; the screen, no splash
        FAR     video_init, PAGE_CARDS
        ; on into the monitor

; BRK's and NMI's, and the BIOS's own ways back: the monitor afresh, from either mode, its stack and direct page
; reset. The system area is the BIOS's already: these come only from the BIOS's own vectors and code. On the dual-816
; card CPU 1 is stopped (BIOS 0.16): nothing runs on under the monitor.
monitor_entry:
        clc
        xce
        AXY16
        lda     #STACK_TOP
        tcs
        lda     #BIOS_DP
        tcd
        AXY8
        CPU1_STOP
        cli
        FAR     monitor, PAGE_MONITOR  ; it never returns
        bra     monitor_entry

; sys_init: the rest of the machine as the BIOS runs it, after SYS_COPY (the cold boot's step 4, and BIOS_MONITOR's
; and BIOS_APPLE's since BIOS 0.8, which find it as a booted system left it). Then interrupts on. A, X and Y
; changed. RTS.
;   - The bridge: IVBASE at the table just copied, the slots as at reset, the flash read-only; the timebase's tick
;     interrupt (TBCTL's MSIE) and the millisecond mirror (MIRCTL's MIRE) off, their flags cleared.
;   - DMA: every channel stopped and its terminal count cleared, its interrupts off, the master enable on.
;   - Every interrupt source the BIOS doesn't serve, off: COM2's IER, the VIA's IER, the SD card's and the Console
;     card's IEN, and each protocol card's DP_IEN (any module whose DP_MAGIC reads "DP"). Their IRQ table entries
;     only return, so a source left on would interrupt for ever. A card not fitted drops the write.
;   - COM1 (SERSET), and its receive interrupt; the USB keyboard, if the card is there: its pending interrupts
;     cleared, its key interrupt alone on, and Pause/Break to the monitor by NMI.
sys_init:
        lda     #<IVTABLE
        sta     f:NB_IVBASEL
        lda     #>IVTABLE
        sta     f:NB_IVBASEH
        lda     #1
        sta     f:NB_ROMPG0
        lda     #2
        sta     f:NB_ROMPG1
        lda     #3
        sta     f:NB_ROMPG2
        lda     #0
        sta     f:NB_ROMCTL
        lda     #NB_TB_MSF | NB_TB_OVR ; MSIE 0
        sta     f:NB_TBCTL
        lda     #NB_MIR_MLATE          ; MIRE 0
        sta     f:NB_MIRCTL
        lda     #DMA_ALL
        sta     f:DMA_ABORT
        sta     f:DMA_STATUS
        lda     #0
        sta     f:DMA_IEN
        lda     #DMA_ON
        sta     f:DMA_CONTROL
        lda     #0
        sta     f:COM2 + UART_IER
        sta     f:SD_IEN
        sta     f:CONSOLE_IEN
        lda     #VIA_IRQ_T1 | VIA_IRQ_OTHERS ; bit 7 clear: these off
        sta     f:VIA_IER
        stz     ptr                    ; each module's block, 0-$E, its DP_MAGIC read
        stz     ptr + 1
        lda     #^IO_BASE
        sta     ptr + 2
@dp:    ldy     #<DP_MAGIC
        lda     [ptr],y
        cmp     #<DP_MAGIC_V
        bne     @next
        iny
        lda     [ptr],y
        cmp     #>DP_MAGIC_V
        bne     @next
        ldy     #<DP_IEN
        lda     #0
        sta     [ptr],y
@next:  lda     ptr + 1
        clc
        adc     #>IO_BLOCK
        sta     ptr + 1
        cmp     #>(15 * IO_BLOCK)
        bne     @dp
        SERSET
        lda     #UART_IER_DATA
        sta     f:COM1 + UART_IER
        lda     f:USB_ID
        CARD_AT_LEAST USB_ID_V2        ; (BIOS 0.11: $B2 or a later revision)
        bcs     :+
        lda     #USB_IRQ_ALL
        sta     f:USB_ISR              ; what was pending, cleared
        lda     #USB_IRQ_KEY
        sta     f:USB_IEN
        lda     f:USB_KBCFG            ; (read-modify-write since BIOS 0.10: bits 4-6 kept for the card's growth)
        ora     #USB_NMI_PAUSE
        sta     f:USB_KBCFG
:       cli
        rts

; iie_seek (BIOS_APPLE's and cards.s's iie_find): A the image asked, 0-3, or IIE_ANY for the first there is. Carry
; clear: A the image, which is there. Carry set: none (A as asked). An image is there when its machine byte, at
; IIE_ID_AT, is IIE_ID; slot 2 shows page 4 while they are read, and its own page after. No RAM but the stack, so it
; serves a caller whose bank 0 isn't the BIOS's. X kept; Y changed. RTL.
iie_seek:
        phx
        tay
        lda     f:NB_ROMPG2
        pha                            ; slot 2's page
        lda     #IIE_PAGE
        sta     f:NB_ROMPG2
        cpy     #IIE_ANY
        bne     @one
        ldy     #0
@any:   jsr     iie_there
        bcc     @done
        iny
        cpy     #IIE_IMAGES
        bne     @any
        ldy     #IIE_ANY
        bra     @done                  ; (carry set)
@one:   cpy     #IIE_IMAGES
        bcs     @done                  ; not an image's number
        jsr     iie_there
@done:  pla                            ; (the carry kept)
        sta     f:NB_ROMPG2
        tya
        plx
        rtl

; iie_there: image Y (0-3, in slot 2's page 4) is a IIe's: carry clear. A and X changed.
iie_there:
        tya
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a                      ; x $40: image Y's 16 KB, in the address's middle byte
        clc
        adc     #>IIE_ID_AT
        xba
        lda     #<IIE_ID_AT
        rep     #$10
        .i16
        tax                            ; (the whole 16-bit accumulator)
        lda     f:ROM_SLOT2,x
        sep     #$10
        .i8
        cmp     #IIE_ID
        beq     :+
        sec
        rts
:       clc
        rts

; com1_puts: the 0-ended string at $FF:X (X 16 bits) on COM1 alone; com1_putc: A; com1_hex: A as two hex digits. No
; RAM but the stack, for BIOS_APPLE's refusal: the line as the caller left it. A and X changed.
        .i16
com1_puts:
        lda     f:ROM_FIXED,x
        beq     @done
        jsr     com1_putc
        inx
        bra     com1_puts
@done:  rts
com1_hex:
        pha
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jsr     @digit
        pla
@digit: and     #$0F
        cmp     #10
        bcc     :+
        adc     #'A' - '0' - 10 - 1    ; carry set: A-F
:       adc     #'0'
com1_putc:
        pha
:       lda     f:COM1 + UART_LSR
        and     #UART_LSR_THRE
        beq     :-
        pla
        sta     f:COM1 + UART_THR
        rts
        .i8

; boot_call: the OS boot's call (page 1's os_boot jumps here, its stack left behind; hw/bios.md, "The call"): JSL to
; BOOT.BIN at BOOT_LOAD in native mode, A, X and Y 16 bits; A the boot record's address's low 16 bits and Y its bank
; (OODOS 2.x's D1 form for a 24-bit pointer), X 0; D = 0, the data bank BOOT.BIN's; the stack the BIOS's, afresh;
; interrupts on, the BIOS's handlers serving the keys; the slots as at reset. If it comes back by RTL, in whatever
; mode, that is said and the monitor starts afresh.
boot_call:
        AXY16
        lda     #STACK_TOP
        tcs
        lda     #0
        tcd
        AXY8
        lda     #^BOOT_LOAD
        pha
        plb
        AXY16
        lda     #.loword(BOOTREC)
        ldy     #^BOOTREC
        ldx     #0
        cld
        cli
        jsl     BOOT_LOAD
        clc                            ; back: native, whatever it left
        xce
        AXY8
        lda     #0
        pha
        plb
        pea     BIOS_DP
        pld
        PUTS    s_back
        jml     monitor_entry

; BRK in native mode (the system area's brk_n): where it was, then the monitor. The stack holds P, then the PC past
; BRK's signature byte, then PBR.
brk_entry:
        AXY16
        pea     BIOS_DP
        pld
        AXY8
        CPU1_STOP                      ; (BIOS 0.16: before anything is printed or quieted)
        PUTS    s_brk
        lda     4,s
        jsl     puthex
        AXY16
        lda     2,s
        sec
        sbc     #2                     ; the BRK's own address
        sta     tmp
        AXY8
        lda     tmp + 1
        jsl     puthex
        lda     tmp
        jsl     puthex
        jsl     crlf
        jml     monitor_entry

; NMI in native mode (the system area's nmi_n): the USB card's Pause/Break or the Console card's breakpoint. The
; sound card quieted (Break stops every sound, the splash's among them), then where the CPU was, then the monitor.
nmi_entry:
        AXY16
        pea     BIOS_DP
        pld
        AXY8
        CPU1_STOP                      ; (BIOS 0.16: before anything is printed or quieted)
        jsr     snd_quiet
        PUTS    s_break
        lda     4,s
        jsl     puthex
        lda     3,s
        jsl     puthex
        lda     2,s
        jsl     puthex
        jsl     crlf
        jml     monitor_entry

; --- the far call -------------------------------------------------------------------------------------------------
; JSL far_call, then 4 bytes: the target's 24-bit address and the flash page it is in (bios.inc's FAR). If the
; target is in a slot ($FC0000-$FEFFFF), that slot shows the page for the call and gets back the page it showed
; before; if it is in ROM_FIXED, nothing is switched. The target is entered with A, X and Y 8 bits holding the
; caller's low bytes, D = BIOS_DP, and returns by RTL, keeping D. The call returns past the 4 bytes with the
; target's A, X, Y and carry, the caller's direct page, widths and other flags.
;
; Code in a slot never switches its own slot: a call from a slot into the same slot is refused (a BIOS bug: it says
; so and goes to the monitor) unless that slot already shows the page.
far_call:
        php
        AXY16
        phd
        pha                            ; room for the slot's number and the page it showed
        pha
        phx
        phy
        ; the frame: Y 1-2, X 3-4, A 5-6, slot 7, old page 8, D 9-10, P 11, the return 12-14
        lda     #BIOS_DP
        tcd
        lda     12,s                   ; the inline bytes follow the JSL's last byte, where the return points
        sta     fc_ptr
        clc
        adc     #4
        sta     12,s                   ; the return passes them (they never cross a bank)
        AXY8
        lda     14,s
        sta     fc_ptr + 2
        ldy     #4
        lda     [fc_ptr],y
        sta     fc_page
        ldx     #2
@addr:  dey                            ; +3 to +1: the target, bank first
        lda     [fc_ptr],y
        sta     fc_target,x
        dex
        bpl     @addr
        lda     #$FF                   ; no slot to give back, unless the target is in one
        sta     7,s
        lda     fc_target + 2
        sec
        sbc     #^ROM_SLOT0
        cmp     #3
        bcs     @go                    ; ROM_FIXED (or RAM): no slot
        tax
        lda     14,s                   ; the caller's bank: the same slot?
        cmp     fc_target + 2
        bne     @switch
        lda     f:NB_ROMPG0,x
        cmp     fc_page
        beq     @go                    ; it shows the page already: nothing to switch
        jmp     own_slot
@switch:
        txa
        sta     7,s
        lda     f:NB_ROMPG0,x
        sta     8,s
        lda     fc_page
        sta     f:NB_ROMPG0,x          ; from the next cycle
@go:    AXY16
        ply
        plx
        pla
        AXY8
        phk                            ; the target's RTL comes back to @back
        per     @back - 1
        jml     [BIOS_DP + fc_target]
@back:  ; the frame: slot 1, old page 2, D 3-4, P 5, the return 6-8
        php
        AXY8
        sta     fc_a
        stx     fc_x
        lda     1,s                    ; the target's carry
        and     #$01
        sta     fc_c
        lda     2,s                    ; the slot ($FF: none)
        bmi     @kept
        tax
        lda     3,s
        sta     f:NB_ROMPG0,x          ; its page back
@kept:  lda     6,s                    ; the caller's flags, with the target's carry
        and     #$FE
        ora     fc_c
        sta     6,s
        ldx     fc_x
        lda     fc_a
        plp
        pld                            ; the slot's two bytes, dropped
        pld                            ; the caller's direct page
        plp                            ; the caller's flags and widths, the target's carry
        rtl

own_slot:
        PUTS    s_own
        lda     fc_target + 2
        jsl     puthex
        lda     fc_target + 1
        jsl     puthex
        lda     fc_target
        jsl     puthex
        jsl     crlf
        jml     monitor_entry

; --- the console --------------------------------------------------------------------------------------------------
; putc: A to COM1, once its transmitter is empty, and to the screen if it is up. A, X and Y kept (scr_putc keeps
; X and Y; A is put back here).
putc:   pha
@wait:  lda     f:COM1 + UART_LSR
        and     #UART_LSR_THRE
        beq     @wait
        lda     1,s
        sta     f:COM1 + UART_THR
        cmp     #$07
        bne     :+
        jsr     bell                   ; BEL: the sound card's bell too (the terminal rings its own)
:       bit     scr_on
        bpl     @done
        jsr     scr_putc
@done:  pla
        rtl

; puts: the 0-ended string at [ptr]. A, X and Y kept; ptr moved on by its pages.
puts:   pha
        phy
        ldy     #0
@next:  lda     [ptr],y
        beq     @done
        jsl     putc
        iny
        bne     @next
        inc     ptr + 1                ; a string longer than a page (it never crosses a bank)
        bra     @next
@done:  ply
        pla
        rtl

; puthex: A as two hex digits. A, X and Y kept.
puthex: pha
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
        adc     #'A' - '0' - 10 - 1    ; carry set: A-F
:       adc     #'0'
        jsl     putc
        rts

crlf:   pha
        lda     #$0D
        jsl     putc
        lda     #$0A
        jsl     putc
        pla
        rtl

space:  pha
        lda     #' '
        jsl     putc
        pla
        rtl

; The screen: the video card's text layer 0, its cells held through the aperture (cards.s's video_init made them
; and set scr_cells). The cursor is a row of the screen and a column; the screen's top row is the cells' row
; scr_top, which VSCROLL shows at the top, so a scroll moves scr_top, clears one row and sets VSCROLL, and nothing
; is copied. CR, LF and backspace move the cursor; other control characters show nothing.
scr_putc:
        cmp     #$0D
        bne     :+
        stz     scr_col
        rts
:       cmp     #$0A
        beq     scr_lf
        cmp     #$08
        bne     :+
        lda     scr_col
        beq     @none
        dec     scr_col
        rts
:       cmp     #' '
        bcc     @none
        phy
        pha
        jsr     scr_at
        pla
        sta     [scr_cur]
        ldy     #1
        lda     #ATTR
        sta     [scr_cur],y
        ply
        inc     scr_col
        lda     scr_col
        cmp     #SCR_COLS
        bcc     @none
        stz     scr_col                ; past the last column: on to the next line
        bra     scr_lf
@none:  rts

; The cursor down a line, the screen scrolled if it was on the last. A, X and Y kept.
scr_lf: pha
        phy
        inc     scr_row
        lda     scr_row
        cmp     #SCR_ROWS
        bcc     @done
        dec     scr_row                ; the last row again,
        lda     scr_top                ;   the cells' next row at the top,
        inc     a
        cmp     #SCR_ROWS
        bcc     :+
        lda     #0
:       sta     scr_top
        jsr     scr_clear_row          ;   the old top row, now the bottom, cleared
        AXY16
        lda     scr_top
        and     #$00FF
        asl     a
        asl     a
        asl     a
        asl     a                      ; 16 lines a row
        ldy     #VSCROLL_AT
        sta     [vblk],y               ; low byte, then the high one, which takes it (at the next vertical blank)
        AXY8
@done:  ply
        pla
        rts

; Clear the cursor's row: spaces in the console's colours. A, X and Y kept.
scr_clear_row:
        pha
        phy
        lda     scr_col
        pha
        stz     scr_col
        jsr     scr_at
        ldy     #0
@cell:  lda     #' '
        sta     [scr_cur],y
        iny
        lda     #ATTR
        sta     [scr_cur],y
        iny
        cpy     #SCR_PITCH
        bne     @cell
        pla
        sta     scr_col
        ply
        pla
        rts

; scr_out: A on the screen only (the diagnostics' form, which COM1 has had already). A, X and Y kept. RTL.
scr_out:
        pha
        jsr     scr_putc
        pla
        rtl

; Clear the whole screen and home the cursor (cards.s, once the cells are held). A, X and Y kept.
scr_clear:
        pha
        stz     scr_top
        stz     scr_col
        lda     #SCR_ROWS - 1
        sta     scr_row
@row:   jsr     scr_clear_row
        dec     scr_row
        bpl     @row
        stz     scr_row
        pla
        rtl

; scr_cur: the cell at the cursor, the cells' row (scr_top + scr_row) mod 30. A and Y kept.
scr_at: pha
        lda     scr_top
        clc
        adc     scr_row
        cmp     #SCR_ROWS
        bcc     :+
        sbc     #SCR_ROWS
:       A16
        and     #$00FF
        asl     a                      ; x 160: x 32, plus x 128
        asl     a
        asl     a
        asl     a
        asl     a
        sta     tmp
        asl     a
        asl     a
        clc
        adc     tmp
        sta     tmp
        lda     scr_col
        and     #$00FF
        asl     a
        clc
        adc     tmp
        clc
        adc     scr_cells
        sta     scr_cur
        A8
        lda     scr_cells + 2
        adc     #0
        sta     scr_cur + 2
        pla
        rts

; The cursor shown while getc waits, and taken away: an underline in its cell, then a space.
cursor: bit     scr_on
        bpl     @none
        pha
        phy
        jsr     scr_at
        lda     scr_curch
        sta     [scr_cur]
        ldy     #1
        lda     #ATTR
        sta     [scr_cur],y
        ply
        pla
@none:  rts

; --- the keys -----------------------------------------------------------------------------------------------------
; keyhit: the next key from the ring, if there is one: carry set and A; else carry clear. X and Y kept.
keyhit: phx
        ldx     kb_tail
        cpx     kb_head
        beq     @none
        lda     f:KEYRING,x
        pha
        txa
        inc     a
        and     #KEYRING_SIZE - 1
        sta     kb_tail
        pla
        plx
        sec
        rtl
@none:  plx
        clc
        rtl

; getc: wait for a key, the cursor shown meanwhile: A. X and Y kept.
getc:   jsl     keyhit
        bcs     @got
        lda     #'_'
        sta     scr_curch
        jsr     cursor
@wait:  jsl     keyhit
        bcc     @wait
        pha
        lda     #' '
        sta     scr_curch
        jsr     cursor
        pla
@got:   rtl

; --- the sound card -----------------------------------------------------------------------------------------------
; The sound card (module $A, SOUND) on the device protocol (hw/design.md, "Sound"; hw/bios.md, "The sound card").
; cards.s's sound_init finds it at the boot (its ID read twice, DP_MAGIC, the sound class), strobes its CTRL's RESET
; (both rings empty, every head and tail 0) and waits for READY; then snd_on's bit 7 says it is up, and the bell,
; BEEP and STOP reach it. With no card, or one that didn't come up, they do nothing: BEL rings only the terminal's
; bell, and BEEP and STOP return carry set. One command at a time, each REPLY waited for, so the command ring always
; has room; the events that aren't the one waited for (a BELL's BEEP_DONE) are passed over.

; bell: BEL's: the card's BELL, if it is up. A, X and Y kept; any direct page (the BIOS's for the call).
bell:   pha
        phx
        phy
        phd
        pea     BIOS_DP
        pld
        bit     snd_on
        bpl     @done
        lda     #<c_bell
        sta     snd_cmd
        lda     #>c_bell
        sta     snd_cmd + 1
        lda     #^c_bell
        sta     snd_cmd + 2
        jsr     snd_call
@done:  pld
        ply
        plx
        pla
        rts

; snd_beep (BIOS_BEEP's, D = BIOS_DP): BEEP, 800 Hz for A x 10 ms (0: 250 ms), at the card's default volume. Carry
; clear: the card took it. X and Y kept. RTL.
snd_beep:
        phx
        phy
        bit     snd_on
        bpl     snd_none
        A16
        and     #$00FF
        bne     :+
        lda     #25                    ; 0: 250 ms
:       asl     a                      ; x 10: x 2, plus x 8
        sta     snd_buf + DP_CR_ARGS + 2
        asl     a
        asl     a
        clc
        adc     snd_buf + DP_CR_ARGS + 2
        sta     snd_buf + DP_CR_ARGS + 2 ; +2-3 the length in ms
        lda     #BEEP_HZ
        sta     snd_buf + DP_CR_ARGS   ; +0-1 the pitch
        lda     #SOUND_BEEP | (5 << 8)
        sta     snd_buf                ; the op, the arguments' length,
        lda     #SND_TAG
        sta     snd_buf + DP_CR_TAG    ;   the tag, no flags
        A8
        stz     snd_buf + DP_CR_ARGS + 4 ; +4 the volume: the default
        lda     #<(BIOS_DP + snd_buf)
        sta     snd_cmd
        lda     #>(BIOS_DP + snd_buf)
        sta     snd_cmd + 1
        stz     snd_cmd + 2            ; bank 0
        bra     snd_go

; snd_stop (BIOS_STOP's, D = BIOS_DP): the protocol's STOP: every sound stopped (tunes, music, effects, MOD, streams,
; the beep, the boot sound). Carry as snd_beep's. X and Y kept. RTL.
snd_stop:
        phx
        phy
        bit     snd_on
        bpl     snd_none
        lda     #<c_stop
        sta     snd_cmd
        lda     #>c_stop
        sta     snd_cmd + 1
        lda     #^c_stop
        sta     snd_cmd + 2
snd_go: jsr     snd_call
        ply
        plx
        rtl
snd_none:
        ply
        plx
        sec
        rtl

; snd_quiet (Break's): the card's CTRL's RESET, if it is up: every sound stops at once, the rings are emptied (a
; record half written is never published), and the BIOS's view of them starts again at 0. D = BIOS_DP; A changed.
snd_quiet:
        bit     snd_on
        bpl     :+
        lda     #DP_CTRL_RESET
        sta     f:SOUND + DP_CTRL
        stz     snd_head
        stz     snd_head + 1
        stz     snd_tail
        stz     snd_tail + 1
:       rts

; snd_call: the record at [snd_cmd] to the card, then its REPLY (snd_wait). Carry clear: the REPLY came with status 0.
; Carry set: A the REPLY's status, or $FF if none came within 1 s. D = BIOS_DP; X and Y changed. RTS, and snd_send and
; snd_wait the same; the drivers' pages reach the three by JSL, through snd_call_l, snd_send_l and snd_wait_l.
snd_call_l:
        jsr     snd_call
        rtl
snd_send_l:
        jsr     snd_send
        rtl
snd_wait_l:
        jsr     snd_wait
        rtl
snd_call:
        jsr     snd_send
        lda     #DP_EV_REPLY
        ; on into snd_wait

; snd_wait: events taken from the card's ring until one of kind A, the others passed over, 1 s at most. Carry clear:
; it came with status 0 (A 0). Carry set: A its status, or $FF if none came.
snd_wait:
        sta     snd_want
        jsl     ms_start
@poll:  lda     f:SOUND + DP_EVTHEAD   ; the low byte latches the high
        cmp     snd_tail
        bne     @got
        lda     f:SOUND + DP_EVTHEAD + 1
        cmp     snd_tail + 1
        bne     @got
        jsl     ms_late
        bcc     @poll
        lda     #$FF
        rts                            ; (carry set: late)
@got:   A16
        lda     snd_tail
        clc
        adc     #.loword(SOUND + DP_EVTRING)
        sta     snd_ptr
        A8
        lda     #^SOUND
        sta     snd_ptr + 2
        lda     [snd_ptr]
        cmp     #DP_WRAP
        bne     @rec
        stz     snd_tail               ; the wrap marker: on from 0
        stz     snd_tail + 1
        bra     @poll
@rec:   ldy     #DP_ER_LEN
        lda     [snd_ptr],y
        clc
        adc     #DP_ER_HDR + DP_ALIGN - 1
        and     #<(-DP_ALIGN)
        sta     snd_rec                ; 8 + LEN, rounded up to 4
        lda     #0
        rol     a
        sta     snd_rec + 1
        ldy     #DP_ER_STATUS
        lda     [snd_ptr],y
        tax                            ; its status
        lda     [snd_ptr]              ; its kind
        tay
        A16
        lda     snd_tail
        clc
        adc     snd_rec
        and     #DP_EVT_SIZE - 1
        sta     snd_tail
        A8
        lda     snd_tail
        sta     f:SOUND + DP_EVTTAIL
        lda     snd_tail + 1
        sta     f:SOUND + DP_EVTTAIL + 1 ; the room given back
        cpy     snd_want
        bne     @poll
        txa
        cmp     #1                     ; carry set: a status not 0
        rts

; snd_send: the record at [snd_cmd] into the command ring at snd_head, a wrap marker first if it wouldn't fit before
; the ring's end (the protocol's rule), then DP_CMDHEAD, its high byte the doorbell.
snd_send:
        ldy     #DP_CR_LEN
        lda     [snd_cmd],y
        clc
        adc     #DP_CR_HDR + DP_ALIGN - 1
        and     #<(-DP_ALIGN)
        sta     snd_rec                ; 4 + LEN, rounded up to 4
        lda     #0
        rol     a
        sta     snd_rec + 1
        A16
        lda     snd_head
        clc
        adc     snd_rec
        cmp     #DP_CMD_SIZE + 1
        A8
        bcc     @fits
        jsr     snd_cptr               ; no room before the end: the marker, and on from 0
        lda     #DP_WRAP
        sta     [snd_ptr]
        stz     snd_head
        stz     snd_head + 1
@fits:  jsr     snd_cptr
        ldy     #DP_CR_LEN
        lda     [snd_cmd],y
        clc
        adc     #DP_CR_HDR
        tax                            ; the header and the arguments
        ldy     #0
:       lda     [snd_cmd],y
        sta     [snd_ptr],y
        iny
        dex
        bne     :-
        A16
        lda     snd_head
        clc
        adc     snd_rec
        and     #DP_CMD_SIZE - 1
        sta     snd_head
        A8
        lda     snd_head
        sta     f:SOUND + DP_CMDHEAD
        lda     snd_head + 1
        sta     f:SOUND + DP_CMDHEAD + 1 ; the doorbell
        rts

; snd_ptr at the command ring's snd_head.
snd_cptr:
        A16
        lda     snd_head
        clc
        adc     #.loword(SOUND + DP_CMDRING)
        sta     snd_ptr
        A8
        lda     #^SOUND
        sta     snd_ptr + 2
        rts

; --- time ---------------------------------------------------------------------------------------------------------
; ms_start: note the bridge's millisecond count. ms_late: carry set once TIMEOUT_MS have passed since. A, X and Y
; kept. The count is read with 8-bit loads, MS0 first, which latches the rest (hw/design.md, "The timebase").
ms_start:
        pha
        lda     f:NB_MS0
        sta     t0
        lda     f:NB_MS1
        sta     t0 + 1
        pla
        rtl

ms_late:
        pha
        lda     f:NB_MS0
        sta     tmp
        lda     f:NB_MS1
        sta     tmp + 1
        A16
        lda     tmp
        sec
        sbc     t0
        cmp     #TIMEOUT_MS            ; carry set: as long or longer
        A8
        pla
        rtl

        .rodata
banner:         .byte   BIOS_TITLE, $0D, $0A, 0
s_brk:          .byte   $0D, $0A, "BRK at ", 0
s_break:        .byte   $0D, $0A, "Break at ", 0
s_own:          .byte   $0D, $0A, "BIOS: a far call into its own slot, to ", 0
c_bell:         .byte   SOUND_BELL, 0, SND_TAG, 0      ; the console's bell, from the card's flash
c_stop:         .byte   DP_STOP, 0, SND_TAG, 0         ; every sound stopped
s_ask:          .byte   $0D, $0A, "OO-2: the diagnostics? CONT or Y within 5 s; any other key boots", $0D, $0A, 0
s_nodiag:       .byte   "OO-2: no diagnostics in flash pages 6-7", $0D, $0A, 0
s_switch20:     .byte   "OO-2: switch 20 is up: Apple IIe mode", $0D, $0A, 0
s_back:         .byte   $0D, $0A, "boot: BOOT.BIN came back", $0D, $0A, 0
s_anone:        .byte   "Apple IIe: no IIe ROM in flash images 0-3 (page 4)", $0D, $0A, 0
s_anoimage:     .byte   "Apple IIe: no IIe ROM in flash image ", 0
dg_sig:         .byte   "OO2DIAG"              ; pages 6 and 7 start with it, then their digit

; --- the system area's image: $FFF800-$FFFFFF, copied to bank 0's $00F800 at the boot ------------------------------
; Linked at its bank 0 addresses (bios.cfg). The direct page and the buffers are zeros; then the code that runs
; from bank 0 (an interrupt handler never lives in a slot, and after the boot they all run from here), the IRQ
; vector table, and the vectors.
        .segment "SYSCODE"
        .a8
        .i8
sys_rti:
        rti
brk_n:  jml     brk_entry
nmi_n:  jml     nmi_entry

; The vectored IRQs' handlers, entered from the table by a JML in native mode, with whatever widths the interrupted
; code had: A, X, Y and D kept, all three registers at 16 bits (AXY8 clears X's and Y's high bytes, which code with
; 16-bit index registers keeps: an MVN or MVP resumes from A, X and Y), the BIOS's direct page for the handler. P,
; the widths among it, comes back by RTI; the data bank isn't used. (BIOS 0.9: Y was not kept before.)
.macro IRQ_IN
        AXY16
        pha
        phx
        phy
        phd
        lda     #BIOS_DP
        tcd
        AXY8
.endmacro
.macro IRQ_OUT
        AXY16
        pld
        ply
        plx
        pla
        rti
        .a8                            ; what follows is assembled 8-bit again
        .i8
.endmacro

; COM1 (module 6): every byte its receive FIFO holds, into the key ring.
irq_serial:
        IRQ_IN
@more:  lda     f:COM1 + UART_LSR
        and     #UART_LSR_DR
        beq     @done
        lda     f:COM1 + UART_RBR
        jsr     ring_put
        bra     @more
@done:  IRQ_OUT

; The USB card (module B): its ISR cleared, then the cooked key, if KEY has a new one, into the ring.
irq_usb:
        IRQ_IN
        lda     f:USB_ISR
        sta     f:USB_ISR              ; 1s written back: cleared
        lda     f:USB_KEY
        bpl     @done                  ; no strobe: a release, or nothing new
        sta     f:USB_KEYCLR           ; any access clears the strobe
        and     #$7F
        jsr     ring_put
@done:  IRQ_OUT

; Every other entry, the spurious one (15) among them: nothing of the BIOS's interrupts there.
irq_none:
        rti

; A into the key ring at its head; a key that finds it full is dropped. X changed.
ring_put:
        ldx     kb_head
        sta     f:KEYRING,x
        txa
        inc     a
        and     #KEYRING_SIZE - 1
        cmp     kb_tail
        beq     @full
        sta     kb_head
@full:  rts

; The IRQ vector table, at IVBASE ($00FF80): entry n, four bytes, for module ID n; 15 the spurious one.
        .segment "IVTABLE"
        .repeat 16, n
        .if n = SER_MODULE
        jml     irq_serial
        .elseif n = USB_MODULE
        jml     irq_usb
        .else
        jml     irq_none
        .endif
        .endrepeat

; Native mode's COP, BRK, ABORT, NMI and IRQ (the bridge answers IRQ's fetch with IVBASE + 4 x ID), then emulation
; mode's COP, ABORT, NMI, RESET and IRQ: bank 0 addresses. RESET's is read through the shadow, from this page.
        .segment "VECTORS"
        .word   $FFFF, $FFFF, .loword(sys_rti), .loword(brk_n)
        .word   .loword(sys_rti), .loword(nmi_n), $FFFF, .loword(irq_none)
        .word   $FFFF, $FFFF, .loword(sys_rti), $FFFF
        .word   .loword(sys_rti), .loword(sys_rti), .loword(reset), .loword(sys_rti)
