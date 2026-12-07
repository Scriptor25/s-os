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
