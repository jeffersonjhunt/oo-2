; sd.s: flash page 3, in slot 1: the SD card (hw/design.md, "The SD card", "Mass storage registers"), and the font,
; which DMA reads from this page's flash (bios.inc).
;
; sd_boot reads the card's boot sector, LBA 0, into SECBUF for the monitor's B command: the card's IDENTIFY sector
; first, by the CPU through the word port (DATAW, a 16-bit read a word), for its size and its word port's flag; then
; LBA 0 by DMA channel 0 with WIDE grants (a word a grant through DATA). A card that isn't there, doesn't start, or
; fails says so, and every wait gives up after 1 s.

        .include "bios.inc"

        .export sd_boot, font

        .zeropage
sd_wide:        .res    1              ; DMA_WIDE if IDENTIFY says the word port works, else 0

        .segment "SDCARD"

; sd_boot: carry clear and LBA 0 in SECBUF; or carry set, the reason printed. RTL.
sd_boot:
        lda     f:SD_ID
        cmp     #SD_ID_V2
        beq     :+
        PUTS    s_nosd
        sec
        rtl
:       lda     f:SD_STATUS
        and     #SD_PRESENT
        bne     :+
        PUTS    s_nocard
        sec
        rtl
:       jsl     ms_start               ; started up: about 50 ms from power-on or the card put in
@ready: lda     f:SD_STATUS
        and     #SD_READY
        bne     :+
        jsl     ms_late
        bcc     @ready
        PUTS    s_notready
        sec
        rtl
:       jsr     idle
        JCS     @late
        ; IDENTIFY: one sector through DATA, read by the CPU a word at a time at DATAW.
        lda     #SD_IDENTIFY
        sta     f:SD_CMD
        jsr     data_ready
        JCS     @late
        lda     f:SD_STATUS
        and     #SD_ERR
        JNE     @error
        AXY16
        ldx     #0
@word:  lda     f:SD_DATAW             ; $14 then $15: the even byte in the low half
        sta     f:SECBUF,x
        inx
        inx
        cpx     #SECTOR_SIZE
        bne     @word
        AXY8
        jsr     idle
        JCS     @late
        PUTS    s_card                 ; its size: IDENTIFY's +0-3, the sectors
        ldx     #3
:       lda     f:SECBUF,x
        jsl     puthex
        dex
        bpl     :-
        PUTS    s_sectors
        stz     sd_wide
        lda     f:SECBUF + 5           ; its flags
        and     #SD_IDENT_WORD
        beq     :+
        lda     #DMA_WIDE
        sta     sd_wide
        PUTS    s_word
:       jsl     crlf
        ; LBA 0 by DMA: channel 0 armed first, card to memory on demand, then READ, then the card's /DREQ on.
        lda     #<SECBUF
        sta     f:DMA_ADDR + DMA_B0
        lda     #>SECBUF
        sta     f:DMA_ADDR + DMA_B0 + 1
        lda     #^SECBUF
        sta     f:DMA_ADDR + DMA_B0 + 2
        lda     #0
        sta     f:DMA_ASPACE + DMA_B0
        lda     #<SECTOR_SIZE
        sta     f:DMA_COUNT + DMA_B0
        lda     #>SECTOR_SIZE
        sta     f:DMA_COUNT + DMA_B0 + 1
        lda     #DMA_MOD_SD
        ora     sd_wide
        sta     f:DMA_CARD + DMA_B0
        lda     #DMA_DEMAND_IN
        sta     f:DMA_MODE + DMA_B0
        lda     #DMA_ENABLE
        sta     f:DMA_CTRL + DMA_B0
        lda     #0
        sta     f:SD_UNIT              ; the whole card
        sta     f:SD_LBA
        sta     f:SD_LBA + 1
        sta     f:SD_LBA + 2
        sta     f:SD_LBA + 3
        sta     f:SD_COUNT + 1
        lda     #1
        sta     f:SD_COUNT
        lda     #SD_READ
        sta     f:SD_CMD
        lda     #SD_CTRL_DMA
        sta     f:SD_CTRL
        jsl     ms_start
@dma:   lda     f:DMA_STATUS
        and     #DMA_CH0
        bne     @tc
        lda     f:SD_STATUS            ; a failed READ ends at once, its sector never coming
        and     #SD_ERR
        bne     @stop
        jsl     ms_late
        bcc     @dma
@stop:  lda     #DMA_CH0
        sta     f:DMA_ABORT
        lda     #0
        sta     f:SD_CTRL
        lda     f:SD_STATUS
        and     #SD_ERR
        bne     @error
@late:  PUTS    s_late
        sec
        rtl
@tc:    lda     #DMA_CH0
        sta     f:DMA_STATUS           ; the terminal count cleared
        lda     #0
        sta     f:SD_CTRL
        jsr     idle
        bcs     @late
        lda     f:SD_STATUS
        and     #SD_ERR
        bne     @error
        clc
        rtl
@error: PUTS    s_error
        lda     f:SD_ERROR
        jsl     puthex
        jsl     crlf
        sec
        rtl

; Wait for the card to be done (BUSY clear): carry clear, or set after 1 s.
idle:   jsl     ms_start
@wait:  lda     f:SD_STATUS
        and     #SD_BUSY
        beq     @done
        jsl     ms_late
        bcc     @wait
        rts
@done:  clc
        rts

; Wait for a sector at DATA, or the command's failure: carry clear, or set after 1 s.
data_ready:
        jsl     ms_start
@wait:  lda     f:SD_STATUS
        and     #SD_DATA_READY | SD_ERR
        bne     @done
        jsl     ms_late
        bcc     @wait
        rts
@done:  clc
        rts

s_nosd:     .byte   "SD: no SD card module", $0D, $0A, 0
s_nocard:   .byte   "SD: no card", $0D, $0A, 0
s_notready: .byte   "SD: the card didn't start", $0D, $0A, 0
s_late:     .byte   "SD: the card didn't answer", $0D, $0A, 0
s_error:    .byte   "SD: error ", 0
s_card:     .byte   "SD: a card of $", 0
s_sectors:  .byte   " sectors", 0
s_word:     .byte   ", word port", 0

; The font: the VGA 8x16 font (font/README.md; CC BY-SA 4.0, font/LICENSE-CC-BY-SA-4.0.txt), 256 characters of 16
; rows, the leftmost pixel in bit 7, as the video card's text layer reads it. cards.s sends it to the card by DMA
; from this page's flash (FONT_PAGE), never through a slot.
        .segment "FONT"
font:   .incbin "font/vga8x16.bin"
        .assert * - font = FONT_SIZE, error, "the font is 4,096 bytes"
