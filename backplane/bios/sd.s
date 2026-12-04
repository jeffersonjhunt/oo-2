; sd.s: flash page 3, in slot 1: the SD card (hw/design.md, "The SD card", "Mass storage registers"), and the font,
; which DMA reads from this page's flash (bios.inc).
;
; sd_boot reads the card's boot sector, LBA 0, into SECBUF for the monitor's B command: the card's IDENTIFY sector
; first, by the CPU through the word port (DATAW, a 16-bit read a word), for its size and its word port's flag; then
; LBA 0 by DMA channel 0 with WIDE grants (a word a grant through DATA).
;
; boot_find and boot_load are the OS boot's (boot.s; hw/bios.md, "The OS boot"): boot_find lists the FAT volume's root
; (LIST), finds BOOT.BIN in it and its length, and mounts it as unit 1 (MOUNT), read-only; boot_load reads it into
; BOOT_LOAD by DMA channel 0. The card walks the FAT for both: the ROM has no file system of its own.
;
; A card that isn't there, doesn't start, or fails says so, and every wait gives up after 1 s.

        .include "bios.inc"

        .export sd_boot, font

        .zeropage
sd_wide:        .res    1              ; DMA_WIDE if the word port works, else 0
bt_size:        .res    4              ; BOOT.BIN's length in bytes, from LIST
bt_secs:        .res    2              ;   and its sectors, 1-128
bt_got:         .res    1              ; bit 7: LIST had BOOT.BIN
bt_ent:         .res    3              ; a LIST entry, in SECBUF
bt_n:           .res    1              ; the entries left in the sector
dd_dst:         .res    3              ; sd_read's destination,
dd_secs:        .res    2              ;   its sectors from LBA 0, 1-128,
dd_unit:        .res    1              ;   and its unit

        .segment "SDCARD"

; sd_boot: carry clear and LBA 0 in SECBUF; or carry set, the reason printed. RTL.
sd_boot:
        jsr     sd_up
        bcc     :+
        rtl
:       ; IDENTIFY: one sector through DATA, read by the CPU a word at a time at DATAW.
        lda     #SD_IDENTIFY
        sta     f:SD_CMD
        jsr     data_ready
        JCS     sd_late
        lda     f:SD_STATUS
        and     #SD_ERR
        JNE     sd_error
        jsr     get_sector
        jsr     idle
        JCS     sd_late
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
        ; LBA 0 of the whole card, into SECBUF.
        lda     #<SECBUF
        sta     dd_dst
        lda     #>SECBUF
        sta     dd_dst + 1
        lda     #^SECBUF
        sta     dd_dst + 2
        lda     #1
        sta     dd_secs
        stz     dd_secs + 1
        stz     dd_unit
        jsr     sd_read
        rtl

; boot_find: BOOT.BIN in the FAT volume's root, its length in bt_size and its sectors in bt_secs, mounted as unit
; BOOT_UNIT, read-only. Carry clear; or carry set, the reason printed (the end of a line that boot.s began). RTL.
boot_find:
        jsr     sd_up
        bcc     :+
        rtl
:       lda     #DMA_WIDE              ; the OO-2's card ($72) has the word port (hw/design.md, its IDENTIFY's bit 2)
        sta     sd_wide
        ; LIST "/": its parameter sector into DATA, then the listing out of it, a sector at a time, each looked
        ; through for BOOT.BIN. Every sector is taken, so the command ends.
        lda     #SD_LIST
        sta     f:SD_CMD
        jsr     data_ready             ; room for the parameter sector, or the command's failure
        JCS     sd_late
        lda     f:SD_STATUS
        and     #SD_ERR
        JNE     boot_error
        AXY16
        lda     #'/'                   ; the root: "/" and its NUL, then zeros
        sta     f:SD_DATAW
        ldx     #SECTOR_SIZE - 2
        lda     #0
:       sta     f:SD_DATAW
        dex
        dex
        bne     :-
        AXY8
        stz     bt_got
@sector:
        jsr     data_ready
        JCS     sd_late
        lda     f:SD_STATUS
        and     #SD_ERR
        JNE     boot_error
        jsr     get_sector
        jsr     scan
        lda     f:SD_STATUS            ; BUSY until the listing's last sector is taken
        and     #SD_BUSY
        bne     @sector
        bit     bt_got
        bmi     @size
        PUTS    s_noboot
        sec
        rtl
        ; 1 to BOOT_MAX bytes: 1-128 sectors.
@size:  lda     bt_size + 3
        bne     @big
        lda     bt_size + 2
        beq     @small
        cmp     #1
        bne     @big
        lda     bt_size + 1            ; 64 KB and no more
        ora     bt_size
        beq     @secs
@big:   PUTS    s_big
        sec
        rtl
@small: lda     bt_size + 1
        ora     bt_size
        bne     @secs
        PUTS    s_empty
        sec
        rtl
@secs:  A16
        lda     bt_size + 1            ; (bytes 1-2) / 2: the whole sectors
        lsr     a
        sta     bt_secs
        lda     bt_size
        and     #SECTOR_SIZE - 1
        beq     :+
        inc     bt_secs                ; and a last part of one
:       A8
        ; MOUNT: unit BOOT_UNIT, read-only, the path, then zeros.
        lda     #SD_MOUNT
        sta     f:SD_CMD
        jsr     data_ready
        JCS     sd_late
        lda     f:SD_STATUS
        and     #SD_ERR
        JNE     boot_error
        AXY16
        lda     #BOOT_UNIT | ($01 << 8) ; +0 the unit, +1 its flags: bit 0 read-only
        sta     f:SD_DATAW
        ldx     #0
:       lda     f:s_bootpath,x
        sta     f:SD_DATAW
        inx
        inx
        cpx     #BOOTPATH_SIZE
        bne     :-
        ldx     #SECTOR_SIZE - 2 - BOOTPATH_SIZE
        lda     #0
:       sta     f:SD_DATAW
        dex
        dex
        bne     :-
        AXY8
        jsr     idle
        JCS     sd_late
        lda     f:SD_STATUS
        and     #SD_ERR
        JNE     boot_error
        clc
        rtl

; boot_load: BOOT.BIN, bt_secs sectors of unit BOOT_UNIT, into BOOT_LOAD by DMA. Carry clear; or set, said. RTL.
boot_load:
        lda     #<BOOT_LOAD
        sta     dd_dst
        lda     #>BOOT_LOAD
        sta     dd_dst + 1
        lda     #^BOOT_LOAD
        sta     dd_dst + 2
        lda     bt_secs
        sta     dd_secs
        lda     bt_secs + 1
        sta     dd_secs + 1
        lda     #BOOT_UNIT
        sta     dd_unit
        jsr     sd_read
        rtl

; scan: the 8 entries of a LIST sector in SECBUF looked through for BOOT.BIN (a file, not a folder; its name in either
; case), which sets bt_got and bt_size.
scan:   lda     #<SECBUF
        sta     bt_ent
        lda     #>SECBUF
        sta     bt_ent + 1
        lda     #^SECBUF
        sta     bt_ent + 2
        lda     #SECTOR_SIZE / 64
        sta     bt_n
@ent:   ldy     #4                     ; +4 the attributes: bit 4 a folder
        lda     [bt_ent],y
        and     #$10
        bne     @next
        ldx     #0
        ldy     #8                     ; +8 the name, NUL-padded
@char:  lda     [bt_ent],y
        cmp     #'a'
        bcc     :+
        cmp     #'z' + 1
        bcs     :+
        and     #$DF                   ; a capital
:       cmp     f:s_bootname,x
        bne     @next
        cmp     #0
        beq     @hit                   ; both ended together
        iny
        inx
        bra     @char
@hit:   ldy     #0                     ; +0 the size, 4 bytes
        lda     [bt_ent],y
        sta     bt_size
        iny
        lda     [bt_ent],y
        sta     bt_size + 1
        iny
        lda     [bt_ent],y
        sta     bt_size + 2
        iny
        lda     [bt_ent],y
        sta     bt_size + 3
        lda     #$80
        sta     bt_got
@next:  A16
        lda     bt_ent
        clc
        adc     #64
        sta     bt_ent
        A8
        dec     bt_n
        bne     @ent
        rts

; boot_error: the card's ERROR for the boot's commands: no FAT volume and not found in words, the rest as numbers.
boot_error:
        lda     f:SD_ERROR
        cmp     #SD_NO_FAT
        bne     :+
        PUTS    s_nofat
        sec
        rtl
:       cmp     #SD_NOT_FOUND
        bne     sd_error
        PUTS    s_noboot
        sec
        rtl

; sd_error, sd_late: a command's failure said, carry set. RTL: the far call's targets end here.
sd_error:
        PUTS    s_error
        lda     f:SD_ERROR
        jsl     puthex
        jsl     crlf
        sec
        rtl
sd_late:
        PUTS    s_late
        sec
        rtl

; sd_up: the card module there, a card in it, and the card started up and idle. Carry clear; or set, said.
sd_up:  lda     f:SD_ID
        cmp     #SD_ID_V2
        beq     :+
        PUTS    s_nosd
        sec
        rts
:       lda     f:SD_STATUS
        and     #SD_PRESENT
        bne     :+
        PUTS    s_nocard
        sec
        rts
:       jsl     ms_start               ; started up: about 50 ms from power-on or the card put in
@ready: lda     f:SD_STATUS
        and     #SD_READY
        bne     :+
        jsl     ms_late
        bcc     @ready
        PUTS    s_notready
        sec
        rts
:       jsr     idle
        bcc     :+
        PUTS    s_late
        sec
:       rts

; get_sector: the sector at DATA into SECBUF, by the CPU a word at a time at DATAW ($14 then $15: the even byte in
; the low half).
get_sector:
        AXY16
        ldx     #0
:       lda     f:SD_DATAW
        sta     f:SECBUF,x
        inx
        inx
        cpx     #SECTOR_SIZE
        bne     :-
        AXY8
        rts

; sd_read: dd_secs sectors (1-128: 64 KB at most, one DMA run) of unit dd_unit from its LBA 0 into dd_dst, by DMA
; channel 0: the channel armed first, card to memory on demand, then READ, then the card's /DREQ on. Carry clear; or
; set, said. UNIT is put back to 0, the whole card.
sd_read:
        lda     dd_dst
        sta     f:DMA_ADDR + DMA_B0
        lda     dd_dst + 1
        sta     f:DMA_ADDR + DMA_B0 + 1
        lda     dd_dst + 2
        sta     f:DMA_ADDR + DMA_B0 + 2
        lda     #0
        sta     f:DMA_ASPACE + DMA_B0
        sta     f:DMA_COUNT + DMA_B0   ; whole sectors: the low byte 0,
        lda     dd_secs
        asl     a
        sta     f:DMA_COUNT + DMA_B0 + 1 ;   the high byte twice the sectors (128: 0, which is 65,536)
        lda     #DMA_MOD_SD
        ora     sd_wide
        sta     f:DMA_CARD + DMA_B0
        lda     #DMA_DEMAND_IN
        sta     f:DMA_MODE + DMA_B0
        lda     #DMA_ENABLE
        sta     f:DMA_CTRL + DMA_B0
        lda     dd_unit
        sta     f:SD_UNIT
        lda     #0
        sta     f:SD_LBA
        sta     f:SD_LBA + 1
        sta     f:SD_LBA + 2
        sta     f:SD_LBA + 3
        lda     dd_secs + 1
        sta     f:SD_COUNT + 1
        lda     dd_secs
        sta     f:SD_COUNT
        lda     #SD_READ
        sta     f:SD_CMD
        lda     #SD_CTRL_DMA
        sta     f:SD_CTRL
        jsl     ms_start
@dma:   lda     f:DMA_STATUS
        and     #DMA_CH0
        bne     @tc
        lda     f:SD_STATUS            ; a failed READ ends at once, its sectors never coming
        and     #SD_ERR
        bne     @stop
        jsl     ms_late
        bcc     @dma
@stop:  lda     #DMA_CH0
        sta     f:DMA_ABORT
        jsr     @off
        lda     f:SD_STATUS
        and     #SD_ERR
        bne     @error
@late:  PUTS    s_late
        sec
        rts
@tc:    lda     #DMA_CH0
        sta     f:DMA_STATUS           ; the terminal count cleared
        jsr     @off
        jsr     idle
        bcs     @late
        lda     f:SD_STATUS
        and     #SD_ERR
        bne     @error
        clc
        rts
@error: PUTS    s_error
        lda     f:SD_ERROR
        jsl     puthex
        jsl     crlf
        sec
        rts
@off:   lda     #0
        sta     f:SD_CTRL
        sta     f:SD_UNIT
        rts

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
s_nofat:    .byte   "no FAT volume on the card", $0D, $0A, 0
s_noboot:   .byte   "no BOOT.BIN on the card", $0D, $0A, 0
s_empty:    .byte   "BOOT.BIN is empty", $0D, $0A, 0
s_big:      .byte   "BOOT.BIN is over 64 KB", $0D, $0A, 0
s_bootname: .byte   "BOOT.BIN", 0          ; as LIST names it, made capitals
s_bootpath: .byte   "/BOOT.BIN", 0         ; as MOUNT takes it: from the root
BOOTPATH_SIZE = * - s_bootpath
        .assert BOOTPATH_SIZE .mod 2 = 0, error, "the path goes out a word at a time"

; The font: the VGA 8x16 font (font/README.md; CC BY-SA 4.0, font/LICENSE-CC-BY-SA-4.0.txt), 256 characters of 16
; rows, the leftmost pixel in bit 7, as the video card's text layer reads it. cards.s sends it to the card by DMA
; from this page's flash (FONT_PAGE), never through a slot.
        .segment "FONT"
font:   .incbin "font/vga8x16.bin"
        .assert * - font = FONT_SIZE, error, "the font is 4,096 bytes"
