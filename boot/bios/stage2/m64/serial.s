.include "abi.inc"

.global serial_putchar

.global serial_putchar_c

.section .text, "ax"
.code64

serial_putchar:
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

serial_putchar_c:
    ABI_SYSV_TO_CUSTOM_CALL
    movl %edi, %eax
    call serial_putchar
    ABI_CUSTOM_TO_SYSV_RETURN
    ret
