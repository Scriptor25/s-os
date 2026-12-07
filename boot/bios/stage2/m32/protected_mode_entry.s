.include "layout.inc"

.global protected_mode_entry

.section .entry, "ax"
.code32

protected_mode_entry:
    movw $0x0010, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl $STACK_TOP, %esp

    jmp enter_long_mode
