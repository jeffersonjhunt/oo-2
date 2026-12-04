; cards.s: flash page 2, in slot 1: the sound card's start, the video card as the console's screen, the boot splash
; and its sound, and the card table (bios.inc).
;
; sound_init finds the sound card (module $A: its ID byte read twice, DP_MAGIC, the sound class), strobes its CTRL's
; RESET and waits for READY (1 s); then core.s's snd_ routines reach it (snd_on). With no card, or none ready, the
; boot carries on: the splash is silent, BEL rings the terminal alone, BEEP and STOP return carry set.
;
; video_init finds the video card by its ID byte and DP_MAGIC (hw/design.md, "Identification and discovery"), waits
; for its firmware (READY, up to 1 s), and sets up the console's screen through the device protocol: a palette of 16
; colours, the font (DMA channel 1 from its flash page into the card), and text layer 0's cells, which the BIOS holds
; through the aperture and writes as it prints. Then it starts the boot splash (hw/design.md, "Boot splash"): its
; image from flash page 8 into a handle by DMA, and its sound from pages 9-10 into the sound card (BOOT_LOAD, DMA
; channel 2), then SPLASHSRC, SPLASH, and BOOTSOUND at the vertical blank where the splash's frame 0 begins; the boot
; carries on behind it, and the monitor frees both handles once the card says the splash is over (splash_poll).
; card_table walks the 16 modules and names what answers.
;
; Commands go into the card's ring one at a time, each one's REPLY waited for (dp_call). Every wait gives up after
; 1 s (core.s's ms_late), and a card that doesn't answer leaves the BIOS on COM1 alone.

        .include "bios.inc"

        .export video_init, card_table, splash_poll, sound_init
        .import BOOTSND_SIZE: far

; The BIOS's handles on the video card, its own choice (the protocol's: the host names them).
H_PAL           = 1                    ; the palette: 256 entries of 2 bytes, held through the aperture
H_FONT          = 2                    ; the font: 4,096 bytes, written by DMA
H_TEXT          = 3                    ; the text layer's cells: 80 x 30 of a character and its attribute
H_SPLASH        = 4                    ; the boot splash's image, 32 KB, written by DMA; freed when the splash ends
TEXT_SIZE       = 80 * 30 * 2
PAL_SIZE        = 256 * 2
FONT_FLASH      = (FONT_PAGE << 16) | .loword(font) ; the font's flash offset, as DMA_SP_FLASH addresses it
EV_SIZE         = 16                   ; the event header and the first 8 bytes of its payload, kept in dp_ev

        .import font

        .zeropage
dp_blk:         .res    3              ; the card's block: IO_BASE + module x IO_BLOCK
dp_ptr:         .res    3              ; into its rings, or the aperture
dp_cmd:         .res    3              ; the command record dp_send sends
dp_head:        .res    2              ; DP_CMDHEAD as the BIOS last wrote it
dp_tail:        .res    2              ; DP_EVTTAIL as the BIOS last wrote it
dp_rec:         .res    2              ; a record's length
dp_ev:          .res    EV_SIZE        ; the last event: its header, then its payload's first bytes
fd_src:         .res    3              ; flash_dma's source: a flash offset (DMA_SP_FLASH)
fd_len:         .res    2              ;   and its bytes
c_id:           .res    2              ; a card's ID byte, or a length (not the core's tmp: putc changes that)
module:         .res    1              ; the module being looked at

; The same for the sound card, by core.s's snd_call: carry clear with its status 0, else set and A the status ($FF:
; none came).
.macro SCALL rec
        lda     #<(rec)
        sta     snd_cmd
        lda     #>(rec)
        sta     snd_cmd + 1
        lda     #^(rec)
        sta     snd_cmd + 2
        jsl     snd_call_l
.endmacro

; Send the command record at `rec` (in this page) and wait for its REPLY: carry clear with its status 0, else set.
.macro CALL rec
        lda     #<(rec)
        sta     dp_cmd
        lda     #>(rec)
        sta     dp_cmd + 1
        lda     #^(rec)
        sta     dp_cmd + 2
        jsr     dp_call
.endmacro

; A command record: its op, its tag, the arguments' length (the 4-byte header; the arguments follow).
.macro CMD op, tag, len
        .byte   op, len, tag, 0
.endmacro

        .segment "CARDS"

; --- the sound card ---------------------------------------------------------------------------------------------
; sound_init (the boot's, before video_init): the sound card found and started, snd_on's SND_UP set. Its block is
; module $A's (SOUND): the module decode gives each card type its ID, so there is nowhere else to look. Its ID byte
; read twice and agreeing (a floating bus doesn't), DP_MAGIC "DP", DP_CLASS sound; then CTRL's RESET (both rings
; empty, every head and tail 0; card memory and its handles kept, the firmware's sounds stopped) and READY, within
; 1 s (the protocol's: power-on's 250 ms, and more). RTL.
sound_init:
        stz     snd_on
        lda     f:SOUND_ID
        cmp     #SOUND_ID_V3
        bne     @none
        lda     f:SOUND_ID
        cmp     #SOUND_ID_V3
        bne     @none
        lda     f:SOUND + DP_MAGIC
        cmp     #<DP_MAGIC_V
        bne     @none
        lda     f:SOUND + DP_MAGIC + 1
        cmp     #>DP_MAGIC_V
        bne     @none
        lda     f:SOUND + DP_CLASS
        cmp     #DP_CLASS_SOUND
        bne     @none
        lda     #DP_CTRL_RESET
        sta     f:SOUND + DP_CTRL
        stz     snd_head
        stz     snd_head + 1
        stz     snd_tail
        stz     snd_tail + 1
        jsl     ms_start
@ready: lda     f:SOUND + DP_STATUS
        and     #DP_ST_READY
        bne     @up
        jsl     ms_late
        bcc     @ready
        PUTS    s_snotready
@none:  rtl
@up:    lda     #SND_UP
        sta     snd_on
        rtl

; sound_load (splash_start's, before SPLASH): the splash's sound into the sound card, if it is up (hw/design.md, "The
; splash's sound"): BOOT_LOAD with H_BOOTSND and the object's length opens a transfer; DMA channel 2 feeds it straight
; from the flash (ASPACE's FLASH, WIDE, on the card's demand), in two runs, as a channel's COUNT is 64 KB at most:
; page 9 whole, then the rest from page 10's start; then its XFERDONE, where the card checks the object (its magic,
; version, lengths and CRC-32). SND_BOOT set once it took it. A step that fails says so, and the splash runs silent.
sound_load:
        bit     snd_on
        bmi     :+
        rts
:       SCALL   c_bload
        bcs     @bad
        lda     #DP_CTRL_DRQ           ; the card asks while the transfer is open and DP_DATA has room
        sta     f:SOUND + DP_CTRL
        ldx     #0                     ; page 9, whole
        jsr     bs_run
        bcs     @off
        ldx     #4                     ; then page 10's part
        jsr     bs_run
@off:   php
        lda     #0
        sta     f:SOUND + DP_CTRL
        plp
        bcs     @abort
        lda     #DP_EV_XFERDONE
        jsl     snd_wait_l             ; its status: 0, or E_DATA for an object the card refused
        bcs     @bad
        lda     snd_on
        ora     #SND_BOOT
        sta     snd_on
        rts
@abort: lda     #DP_CTRL_XABORT        ; a run that didn't end: the transfer ended here (the handle left free)
        sta     f:SOUND + DP_CTRL
        lda     #$FF
@bad:   pha
        PUTS    s_nosound
        pla
        jsl     puthex
        jsl     crlf
        rts

; bs_run: one DMA run of the boot sound, channel 2 from the flash into the sound card's DP_DATA: run X/4 of bs_runs
; (its flash offset and its COUNT, 0 for 65,536). Carry clear at its terminal count; set after 1 s (the channel
; aborted).
bs_run: lda     f:bs_runs,x
        sta     f:DMA_ADDR + DMA_B2
        lda     f:bs_runs + 1,x
        sta     f:DMA_ADDR + DMA_B2 + 1
        lda     f:bs_runs + 2,x
        sta     f:DMA_ADDR + DMA_B2 + 2
        lda     #DMA_SP_FLASH
        sta     f:DMA_ASPACE + DMA_B2
        lda     f:bs_count,x
        sta     f:DMA_COUNT + DMA_B2
        lda     f:bs_count + 1,x
        sta     f:DMA_COUNT + DMA_B2 + 1
        lda     #DMA_MOD_SOUND | DMA_WIDE
        sta     f:DMA_CARD + DMA_B2
        lda     #DMA_DEMAND_OUT
        sta     f:DMA_MODE + DMA_B2
        lda     #DMA_CH2
        sta     f:DMA_STATUS
        lda     #DMA_ENABLE
        sta     f:DMA_CTRL + DMA_B2
        jsl     ms_start
@wait:  lda     f:DMA_STATUS
        and     #DMA_CH2
        bne     @tc
        jsl     ms_late
        bcc     @wait
        lda     #DMA_CH2
        sta     f:DMA_ABORT
        sec
        rts
@tc:    sta     f:DMA_STATUS           ; the terminal count cleared
        clc
        rts
bs_runs:    .faraddr BOOTSND_FLASH
            .byte   0
            .faraddr BOOTSND_FLASH + $10000
            .byte   0
bs_count:   .word   0                  ; 65,536
            .word   0
            .word   .loword(BOOTSND_SIZE - $10000)
            .word   0

; sound_play (splash_start's, once SPLASH is written): BOOTSOUND with H_BOOTSND at the vertical blank where the
; splash's frame 0 begins, if the boot sound is loaded. The card latches SPLASH at the start of the next vertical
; blank and draws frame 0 after it, so that blank is the first rising edge of VIDEO_STATUS's VBLANK from now:
; vb_edge waits for the card to be out of a blank (at once, unless SPLASH was written inside one), then for VBLANK to
; rise, and BOOTSOUND goes then. The card plays it on its own clock from there: the same 300 frames as the picture.
sound_play:
        bit     snd_on
        bvs     :+
        rts
:       jsr     vb_edge
        bcs     @bad                   ; no vertical blank in 1 s: no sound, rather than sound out of step
        SCALL   c_bplay
        bcs     @bad
        rts
@bad:   lda     snd_on                 ; not played: the handle freed now, not when the splash ends
        and     #<~SND_BOOT
        sta     snd_on
        SCALL   c_bfree
        PUTS    s_noplay
        rts

; vb_edge: wait for the video card's VIDEO_STATUS's VBLANK to rise (out of a blank, then into one). Carry set after
; 1 s.
vb_edge:
        jsl     ms_start
@out:   ldy     #VIDEO_STATUS - VIDEO
        lda     [vblk],y
        bpl     @in
        jsl     ms_late
        bcc     @out
        rts
@in:    ldy     #VIDEO_STATUS - VIDEO
        lda     [vblk],y
        bmi     @done
        jsl     ms_late
        bcc     @in
        rts
@done:  clc
        rts

; --- the video card as the console's screen -----------------------------------------------------------------------
; Sets scr_on's bit 7 once the screen is up (core.s then prints there too). RTL.
video_init:
        ldx     #0
@probe: jsr     probe                  ; the ID: is it the video card, and a protocol card of the video class?
        cmp     #VIDEO_ID_V3
        bne     @next
        jsr     is_dp
        bcc     @next
        ldy     #DP_CLASS
        lda     [dp_blk],y
        cmp     #DP_CLASS_VIDEO
        beq     @found
@next:  inx
        cpx     #$0F
        bne     @probe
        PUTS    s_novideo
        rtl
@found: stx     module
        ldx     #2
:       lda     dp_blk,x
        sta     vblk,x
        dex
        bpl     :-
        ; Its firmware up: READY, within 1 s of power-on (the protocol's).
        jsl     ms_start
@ready: ldy     #DP_STATUS
        lda     [dp_blk],y
        and     #DP_ST_READY
        bne     @up
        jsl     ms_late
        bcc     @ready
        PUTS    s_notready
        rtl
@up:    ; The rings and the card's registers afresh (CTRL's RESET: both rings empty, every head and tail 0; card memory
        ; and its handles kept), then FREEALL: a warm start finds the handles it made last time gone.
        ldy     #DP_CTRL
        lda     #DP_CTRL_RESET
        sta     [dp_blk],y
        stz     dp_head
        stz     dp_head + 1
        stz     dp_tail
        stz     dp_tail + 1
        CALL    c_freeall
        JCS     @bad
        ; The palette: a plain handle the display reads as 256 entries, held through the aperture; its first 16
        ; colours written there.
        CALL    c_pal
        JCS     @bad
        CALL    c_palhost
        JCS     @bad
        jsr     host_ptr
        ldy     #0
@pal:   tyx
        lda     f:palette,x
        sta     [dp_ptr],y
        iny
        cpy     #PALETTE_BYTES
        bne     @pal
        ; The font: a plain handle, filled by MEM_WRITE's transfer, which DMA channel 1 feeds from the flash.
        CALL    c_font
        JCS     @bad
        CALL    c_fontw
        JCS     @bad
        lda     #<FONT_FLASH
        sta     fd_src
        lda     #>FONT_FLASH
        sta     fd_src + 1
        lda     #^FONT_FLASH
        sta     fd_src + 2
        lda     #<FONT_SIZE
        sta     fd_len
        lda     #>FONT_SIZE
        sta     fd_len + 1
        jsr     flash_dma
        JCS     @bad
        ; The text layer's cells, held through the aperture: core.s's screen writes them.
        CALL    c_text
        JCS     @bad
        CALL    c_texthost
        JCS     @bad
        jsr     host_ptr
        ldx     #2
:       lda     dp_ptr,x
        sta     scr_cells,x
        dex
        bpl     :-
        jsl     scr_clear
        ; Shown: the palette, layer 0 the text over the font, the display on.
        ldx     #0
@reg:   lda     f:regs,x               ; offset, value
        tay
        lda     f:regs + 1,x
        sta     [vblk],y
        inx
        inx
        cpx     #REGS_SIZE
        bne     @reg
        lda     #$80
        sta     scr_on
        jsr     splash_start
        rtl
@bad:   PUTS    s_vbad
        lda     dp_ev + DP_ER_STATUS
        jsl     puthex
        jsl     crlf
        rtl

; The boot splash (hw/design.md, "Boot splash", the ROM's four steps; READY is video_init's): a handle of 32 KB,
; MEM_WRITE of it fed by DMA channel 1 straight from flash page 8, then SPLASHSRC and SPLASH's bit 0. The card starts
; it at the next vertical blank and covers the screen with it for its 300 frames, then shows its layers again and
; SPLASH reads 0; the boot and the monitor carry on behind it meanwhile. spl_on's bit 7 says the handle is to be
; freed (splash_poll). Its sound (hw/design.md, "The splash's sound") is loaded into the sound card before SPLASH is
; written (sound_load) and started at the blank the splash starts at (sound_play). A step that fails says so, and the
; boot goes on without the splash, or with it silent.
splash_start:
        CALL    c_spl
        bcs     @bad
        CALL    c_splw
        bcs     @bad
        lda     #<SPLASH_FLASH
        sta     fd_src
        lda     #>SPLASH_FLASH
        sta     fd_src + 1
        lda     #^SPLASH_FLASH
        sta     fd_src + 2
        lda     #<SPLASH_SIZE
        sta     fd_len
        lda     #>SPLASH_SIZE
        sta     fd_len + 1
        jsr     flash_dma
        bcs     @bad
        jsr     sound_load             ; its sound into the sound card, ready to start with it
        ldy     #VIDEO_SPLASHSRC - VIDEO
        lda     #<H_SPLASH
        sta     [vblk],y
        iny
        lda     #>H_SPLASH
        sta     [vblk],y               ; the high byte takes it
        ldy     #VIDEO_SPLASH - VIDEO
        lda     #VIDEO_SPLASH_ON
        sta     [vblk],y               ; from the next vertical blank, latched with SPLASHSRC
        lda     #$80
        sta     spl_on
        jmp     sound_play             ; BOOTSOUND at the blank the splash starts at
@bad:   PUTS    s_nosplash
        rts

; splash_poll (the monitor's, by a far call, while it waits for a key): once the splash is over (SPLASH reads 0, the
; card back to its layers by itself), its handle freed and spl_on cleared, and the boot sound's handle on the sound
; card too (its 300 frames, on the card's own clock, are over by then; the sound itself by about 2.4 s). Nothing if
; there's no splash to wait for. RTL.
splash_poll:
        bit     spl_on
        bpl     @done
        ldy     #VIDEO_SPLASH - VIDEO
        lda     [vblk],y
        and     #VIDEO_SPLASH_ON
        bne     @done                  ; still playing
        stz     spl_on
        ldx     #2                     ; the video card's block again (card_table's probe moved dp_blk on)
:       lda     vblk,x
        sta     dp_blk,x
        dex
        bpl     :-
        CALL    c_splfree              ; (a failure leaves 32 KB of card memory held: nothing else to do)
        bit     snd_on
        bvc     @done
        lda     snd_on
        and     #<~SND_BOOT
        sta     snd_on
        SCALL   c_bfree                ; (the same: 82 KB of the card's 8 MB held)
@done:  rtl

; fd_len bytes from the flash at fd_src into the open transfer (MEM_WRITE's): DMA channel 1 from the flash to the
; card's DP_DATA, by words, on demand; the terminal count waited for, then XFERDONE. Carry clear: done.
flash_dma:
        lda     fd_src
        sta     f:DMA_ADDR + DMA_B1
        lda     fd_src + 1
        sta     f:DMA_ADDR + DMA_B1 + 1
        lda     fd_src + 2
        sta     f:DMA_ADDR + DMA_B1 + 2
        lda     #DMA_SP_FLASH
        sta     f:DMA_ASPACE + DMA_B1
        lda     fd_len
        sta     f:DMA_COUNT + DMA_B1
        lda     fd_len + 1
        sta     f:DMA_COUNT + DMA_B1 + 1
        lda     module
        ora     #DMA_WIDE
        sta     f:DMA_CARD + DMA_B1
        lda     #DMA_DEMAND_OUT
        sta     f:DMA_MODE + DMA_B1
        lda     #DMA_ENABLE
        sta     f:DMA_CTRL + DMA_B1
        ldy     #DP_CTRL
        lda     #DP_CTRL_DRQ           ; the card asks while the transfer is open and DP_DATA has room
        sta     [dp_blk],y
        jsl     ms_start
@wait:  lda     f:DMA_STATUS
        and     #DMA_CH1
        bne     @tc
        jsl     ms_late
        bcc     @wait
        lda     #DMA_CH1
        sta     f:DMA_ABORT
        bra     @off
@tc:    lda     #DMA_CH1
        sta     f:DMA_STATUS           ; the terminal count cleared
@off:   ldy     #DP_CTRL
        lda     #0
        sta     [dp_blk],y
        jsr     dp_event
        cmp     #DP_EV_XFERDONE
        bne     @fail
        lda     dp_ev + DP_ER_STATUS
        bne     @fail
        clc
        rts
@fail:  sec
        rts

; dp_ptr from the last REPLY's results: MEM_HOST's aperture address (+0-2).
host_ptr:
        lda     dp_ev + DP_ER_DATA
        sta     dp_ptr
        lda     dp_ev + DP_ER_DATA + 1
        sta     dp_ptr + 1
        lda     dp_ev + DP_ER_DATA + 2
        sta     dp_ptr + 2
        rts

; --- the device protocol: one command at a time -------------------------------------------------------------------
; dp_call: send the record at [dp_cmd], wait for its REPLY. Carry clear: the REPLY came with status 0.
dp_call:
        jsr     dp_send
        jsr     dp_event
        cmp     #DP_EV_REPLY
        bne     @fail
        lda     dp_ev + DP_ER_STATUS
        bne     @fail
        clc
        rts
@fail:  sec
        rts

; dp_send: the record at [dp_cmd] into the command ring at dp_head, a wrap marker first if it wouldn't fit before the
; ring's end (the protocol's rule), then DP_CMDHEAD: its high byte written last, the doorbell. The BIOS waits for
; each reply, so the ring always has room.
dp_send:
        ldy     #DP_CR_LEN
        lda     [dp_cmd],y
        clc
        adc     #DP_CR_HDR + DP_ALIGN - 1
        sta     dp_rec
        lda     #0
        adc     #0
        sta     dp_rec + 1
        lda     dp_rec
        and     #<(-DP_ALIGN)
        sta     dp_rec                 ; 4 + LEN, rounded up to 4
        A16
        lda     dp_head
        clc
        adc     dp_rec
        cmp     #DP_CMD_SIZE + 1
        A8
        bcc     @fits
        jsr     cmd_ptr                ; no room before the end: the marker, and on from 0
        lda     #DP_WRAP
        sta     [dp_ptr]
        stz     dp_head
        stz     dp_head + 1
@fits:  jsr     cmd_ptr
        ldy     #DP_CR_LEN
        lda     [dp_cmd],y
        clc
        adc     #DP_CR_HDR
        tax                            ; the header and the arguments
        ldy     #0
@copy:  lda     [dp_cmd],y
        sta     [dp_ptr],y
        iny
        dex
        bne     @copy
        A16
        lda     dp_head
        clc
        adc     dp_rec
        and     #DP_CMD_SIZE - 1
        sta     dp_head
        A8
        ldy     #DP_CMDHEAD
        lda     dp_head
        sta     [dp_blk],y
        iny
        lda     dp_head + 1
        sta     [dp_blk],y             ; the doorbell
        rts

; dp_ptr at the command ring's dp_head.
cmd_ptr:
        A16
        lda     dp_head
        clc
        adc     #DP_CMDRING
        clc
        adc     dp_blk                 ; (a block's offsets never carry into its bank)
        sta     dp_ptr
        A8
        lda     dp_blk + 2
        sta     dp_ptr + 2
        rts

; dp_event: the next event, its header and its payload's first bytes into dp_ev, DP_EVTTAIL moved past it. A its
; kind; 0 if none came within 1 s.
dp_event:
        jsl     ms_start
@poll:  ldy     #DP_EVTHEAD
        lda     [dp_blk],y             ; the low byte latches the high
        cmp     dp_tail
        bne     @got
        iny
        lda     [dp_blk],y
        cmp     dp_tail + 1
        bne     @got
        jsl     ms_late
        bcc     @poll
        lda     #0
        rts
@got:   A16
        lda     dp_tail
        clc
        adc     #DP_EVTRING
        clc
        adc     dp_blk
        sta     dp_ptr
        A8
        lda     dp_blk + 2
        sta     dp_ptr + 2
        lda     [dp_ptr]
        cmp     #DP_WRAP
        bne     @rec
        stz     dp_tail                ; the wrap marker: on from 0
        stz     dp_tail + 1
        bra     @poll
@rec:   ldy     #DP_ER_LEN
        lda     [dp_ptr],y
        clc
        adc     #DP_ER_HDR + DP_ALIGN - 1
        sta     dp_rec
        lda     #0
        adc     #0
        sta     dp_rec + 1
        lda     dp_rec
        and     #<(-DP_ALIGN)
        sta     dp_rec                 ; 8 + LEN, rounded up to 4
        lda     dp_rec                 ; what dp_ev keeps: the record, at most EV_SIZE bytes of it
        cmp     #EV_SIZE
        bcc     :+
        lda     #EV_SIZE
:       sta     c_id
        ldy     #0
@copy:  lda     [dp_ptr],y
        tyx
        sta     dp_ev,x
        iny
        cpy     c_id
        bne     @copy
        A16
        lda     dp_tail
        clc
        adc     dp_rec
        and     #DP_EVT_SIZE - 1
        sta     dp_tail
        A8
        ldy     #DP_EVTTAIL
        lda     dp_tail
        sta     [dp_blk],y
        iny
        lda     dp_tail + 1
        sta     [dp_blk],y             ; the room given back
        lda     dp_ev + DP_ER_KIND
        rts

; --- the card table -----------------------------------------------------------------------------------------------
; Every module 0-$E (F is the idle bus's): its ID byte, $FF an empty slot; the card's name; and for a protocol card
; (DP_MAGIC "DP"), its class, firmware and memory. The CPU card's own blocks (8, the DMA controller, and D, the north
; bridge) answer too. RTL.
card_table:
        PUTS    s_head
        ldx     #0
@mod:   jsr     probe
        cmp     #$FF
        bne     :+
        jmp     @next                  ; an empty slot
:       sta     c_id
        lda     #' '
        jsl     putc
        jsl     putc
        txa
        jsl     puthex
        jsl     space
        jsl     space
        lda     c_id
        jsl     puthex
        jsl     space
        jsl     space
        jsr     name                   ; the name of ID c_id
        jsr     is_dp
        bcs     :+
        jmp     @eol
:       PUTS    s_class
        ldy     #DP_CLASS
        lda     [dp_blk],y
        jsl     puthex
        PUTS    s_fw
        ldy     #DP_FWVER
        lda     [dp_blk],y
        jsl     puthex
        lda     #'.'
        jsl     putc
        iny
        lda     [dp_blk],y
        jsl     puthex
        PUTS    s_mem
        ldy     #DP_MEMSIZE + 1        ; 64 KB units
        lda     [dp_blk],y
        jsl     puthex
        dey
        lda     [dp_blk],y
        jsl     puthex
        lda     #')'
        jsl     putc
@eol:   jsl     crlf
@next:  inx
        cpx     #$0F
        beq     :+
        jmp     @mod
:       rtl

; The name of the card whose ID is in c_id, from the table; "unknown" for an ID it hasn't. X kept.
name:   phx
        ldx     #0
@find:  lda     f:names,x
        beq     @found                 ; the table's end: its "unknown"
        cmp     c_id
        beq     @found
        inx
        inx
        inx
        bra     @find
@found: lda     f:names + 1,x
        sta     ptr
        lda     f:names + 2,x
        sta     ptr + 1
        lda     #^names
        sta     ptr + 2
        jsl     puts
        plx
        rts

; probe: module X's block into dp_blk, and its ID byte in A. X kept.
probe:  stz     dp_blk
        txa
        asl     a
        asl     a
        asl     a
        asl     a
        sta     dp_blk + 1             ; module n's block at $F8n000
        lda     #^IO_BASE
        sta     dp_blk + 2
        ldy     #IO_ID
        lda     [dp_blk],y
        rts

; is_dp: carry set if the card at dp_blk takes the device protocol (DP_MAGIC reads "DP"); a register card answers
; nothing there, so it reads $FF $FF.
is_dp:  ldy     #DP_MAGIC
        lda     [dp_blk],y
        cmp     #<DP_MAGIC_V
        bne     @no
        iny
        lda     [dp_blk],y
        cmp     #>DP_MAGIC_V
        bne     @no
        sec
        rts
@no:    clc
        rts

        .segment "CARDS"
s_novideo:  .byte   "video: no card; the console is COM1's alone", $0D, $0A, 0
s_notready: .byte   "video: the card's firmware isn't up", $0D, $0A, 0
s_vbad:     .byte   "video: a command failed, status ", 0
s_nosplash: .byte   "video: the splash didn't start", $0D, $0A, 0
s_snotready: .byte  "sound: the card's firmware isn't up", $0D, $0A, 0
s_nosound:  .byte   "sound: the boot sound didn't load, status ", 0
s_noplay:   .byte   "sound: the boot sound didn't start", $0D, $0A, 0
s_head:     .byte   "module  ID  card", $0D, $0A, 0
s_class:    .byte   " (protocol class ", 0
s_fw:       .byte   ", firmware ", 0
s_mem:      .byte   ", 64 KB x ", 0

; The names, by ID byte: the ID, then its name's address in this page; a 0 ID ends it, with the name for the rest.
names:      .byte   SER_ID_V1
            .word   .loword(n_serial)
            .byte   SD_ID_V2
            .word   .loword(n_sd)
            .byte   DMA_ID_V4
            .word   .loword(n_dma)
            .byte   VIDEO_ID_V3
            .word   .loword(n_video)
            .byte   SOUND_ID_V3
            .word   .loword(n_sound)
            .byte   USB_ID_V2
            .word   .loword(n_usb)
            .byte   DISK2_ID_V1
            .word   .loword(n_disk2)
            .byte   NB_ID_V5
            .word   .loword(n_nb)
            .byte   CONSOLE_ID_V2
            .word   .loword(n_console)
            .byte   OOAP_ID_V1
            .word   .loword(n_ooap)
            .byte   0
            .word   .loword(n_unknown)
n_serial:   .byte   "serial: COM1, COM2, LPT, VIA", 0
n_sd:       .byte   "SD card", 0
n_dma:      .byte   "DMA controller (CPU card)", 0
n_video:    .byte   "video", 0
n_sound:    .byte   "sound", 0
n_usb:      .byte   "USB: keyboard, mouse, gamepads", 0
n_disk2:    .byte   "Disk II", 0
n_nb:       .byte   "north bridge (CPU card)", 0
n_console:  .byte   "console: the front panel", 0
n_ooap:     .byte   "OO-AP", 0
n_unknown:  .byte   "unknown", 0

; Video's registers as the BIOS leaves them, an offset into its block and a value each: the palette, layer 0 text
; 80 x 30 over the font with no scroll, the border black, the display and layer 0 on (CTRL last).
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

; The palette's first 16 entries, RGB444 words ($0RGB): the PC's text colours.
palette:    .word   $0000, $000A, $00A0, $00AA, $0A00, $0A0A, $0A50, $0AAA
            .word   $0555, $055F, $05F5, $05FF, $0F55, $0F5F, $0FF5, $0FFF
PALETTE_BYTES = * - palette

; The commands, each its own tag.
c_freeall:  CMD     DP_FREEALL, 1, 0
c_pal:      CMD     DP_MEM_ALLOC, 2, 8
            .word   H_PAL
            .dword  PAL_SIZE
            .byte   DP_MA_MAPPABLE | DP_MA_CLEAR, 0
c_palhost:  CMD     DP_MEM_HOST, 3, 2
            .word   H_PAL
c_font:     CMD     DP_MEM_ALLOC, 4, 8
            .word   H_FONT
            .dword  FONT_SIZE
            .byte   0, 0
c_fontw:    CMD     DP_MEM_WRITE, 5, 10
            .word   H_FONT
            .dword  0, FONT_SIZE
c_text:     CMD     DP_MEM_ALLOC, 6, 8
            .word   H_TEXT
            .dword  TEXT_SIZE
            .byte   DP_MA_MAPPABLE, 0
c_texthost: CMD     DP_MEM_HOST, 7, 2
            .word   H_TEXT
c_spl:      CMD     DP_MEM_ALLOC, 8, 8
            .word   H_SPLASH
            .dword  SPLASH_SIZE
            .byte   0, 0
c_splw:     CMD     DP_MEM_WRITE, 9, 10
            .word   H_SPLASH
            .dword  0, SPLASH_SIZE
c_splfree:  CMD     DP_MEM_FREE, 10, 2
            .word   H_SPLASH
; The sound card's: the boot sound's object loaded from flash pages 9-10, played, and freed.
c_bload:    CMD     SOUND_BOOT_LOAD, 11, 6
            .word   H_BOOTSND
            .dword  BOOTSND_SIZE
c_bplay:    CMD     SOUND_BOOTSOUND, 12, 2
            .word   H_BOOTSND
c_bfree:    CMD     DP_MEM_FREE, 13, 2
            .word   H_BOOTSND
