.section .text.entry, "ax"
.code16

.global _start

_start:
    cli
    cld

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss

    movw $0x7000, %sp

    sti

    movw $message, %si

print_message:
    lodsb
    testb %al, %al
    jz halt

    movb $0x0E, %ah
    movw $0x0007, %bx
    int $0x10
    jmp print_message

halt:
    cli
1:
    hlt
    jmp 1b

.section .rodata
message:
    .asciz "stage 2: loaded successfully"
