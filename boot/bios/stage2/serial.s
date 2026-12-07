.global serial_init
.global serial_putchar_16
.global serial_putchar_64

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

serial_putchar_16:
    cld

    movb %al, %bl

1:
    movw $0x03FD, %dx
    inb %dx, %al
    testb $0x20, %al
    jz 1b

    movw $0x03F8, %dx
    movb %bl, %al
    outb %al, %dx

    ret

.code64

serial_putchar_64:
    cld

    movb %al, %bl

1:
    movw $0x03FD, %dx
    inb %dx, %al
    testb $0x20, %al
    jz 1b

    movw $0x03F8, %dx
    movb %bl, %al
    outb %al, %dx

    ret
