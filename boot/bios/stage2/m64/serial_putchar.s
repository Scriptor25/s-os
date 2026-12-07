.global serial_putchar_64

.section .text, "ax"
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
