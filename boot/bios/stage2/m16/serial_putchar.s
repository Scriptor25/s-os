.global serial_putchar_16

.section .text, "ax"
.code16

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
