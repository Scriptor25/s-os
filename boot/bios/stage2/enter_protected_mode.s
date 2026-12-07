.global enter_protected_mode

.section .text, "ax"
.code16

enter_protected_mode:
    cli
    cld

    movl %cr0, %eax
    orl $0x00000001, %eax
    movl %eax, %cr0

    ljmpl $0x0008, $protected_mode_entry

.code32

protected_mode_entry:
    movw $0x0010, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl $0x00007000, %esp

    call collect_firmware

    jmp enter_long_mode
