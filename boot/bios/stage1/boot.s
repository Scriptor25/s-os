.section .boot, "ax"
.code16

.global _start
_start:
    ljmp $0x0000, $real_start

real_start:
    cli
    cld

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss

    movw $0x7C00, %sp
    movb %dl, boot_drive
.halt:
    hlt
    jmp .halt

boot_drive:
    .byte 0
