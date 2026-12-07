.global serial_init

.section .text, "ax"
.code16

serial_init:
    cld

    movb $0x00, %al
    movw $0x03F9, %dx
    outb %al, %dx

    movb $0x80, %al
    movw $0x03FB, %dx
    outb %al, %dx

    movb $0x01, %al
    movw $0x03F8, %dx
    outb %al, %dx

    movb $0x00, %al
    movw $0x03F9, %dx
    outb %al, %dx

    movb $0x03, %al
    movw $0x03FB, %dx
    outb %al, %dx

    movb $0xC7, %al
    movw $0x03FA, %dx
    outb %al, %dx

    movb $0x0B, %al
    movw $0x03FC, %dx
    outb %al, %dx

    ret
