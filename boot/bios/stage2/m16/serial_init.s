.global serial_init

.section .text, "ax"
.code16

serial_init:
    cld

    movb $0x00, %al
    outb %al, $0x03F9

    movb $0x80, %al
    outb %al, $0x03FB

    movb $0x01, %al
    outb %al, $0x03F8

    movb $0x00, %al
    outb %al, $0x03F9

    movb $0x03, %al
    outb %al, $0x03FB

    movb $0xC7, %al
    outb %al, $0x03FA

    movb $0x0B, %al
    outb %al, $0x03FC

    ret
