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

    movw $0x55AA, %bx
    movb $0x41, %ah
    movb boot_drive, %dl
    int $0x13
    jc disk_error

    cmpw $0xAA55, %bx
    jne disk_error

    testw $0x0001, %cx
    jz disk_error

    movw $disk_packet, %si
    movb boot_drive, %dl
    movb $0x42, %ah
    int $0x13
    jc disk_error

    ljmp $0x0000, $0x8000

disk_error:
    movw $error_message, %si

print_error:
    lodsb
    testb %al, %al
    jz halt

    movb $0x0E, %ah
    movw $0x0007, %bx
    int $0x10
    jmp print_error

halt:
    cli
1:
    hlt
    jmp 1b

boot_drive:
    .byte 0

.balign 4
disk_packet:
    .byte 0x10
    .byte 0x00
    .word 32
    .word 0x8000
    .word 0x0000
    .quad 1

error_message:
    .asciz "stage 1: disk read error"
