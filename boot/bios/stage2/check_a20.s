.global check_a20

.section .text, "ax"
.code16

check_a20:
    pushf
    cli
    cld

    pushw %ds
    pushw %es
    pushw %bx

    xorw %ax, %ax
    movw %ax, %ds

    movw $0xFFFF, %ax
    movw %ax, %es

    movb 0x0500, %bl
    movb %es:0x0510, %bh

    movb $0x00, 0x0500
    movb $0xFF, %es:0x0510

    cmpb $0xFF, 0x0500
    je check_a20_disabled

check_a20_enabled:
    movl $0x00000001, %eax
    jmp check_a20_restore

check_a20_disabled:
    xorl %eax, %eax

check_a20_restore:
    movb %bh, %es:0x0510
    movb %bl, 0x0500

    popw %bx
    popw %es
    popw %ds

    popf
    cld
    ret
