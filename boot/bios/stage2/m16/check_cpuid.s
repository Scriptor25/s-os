.global check_cpuid

.section .text, "ax"
.code16

check_cpuid:
    cld

    pushfl
    popl %eax

    movl %eax, %ecx
    xorl $0x00200000, %eax

    pushl %eax
    popfl

    pushfl
    popl %eax

    pushl %ecx
    popfl

    xorl %ecx, %eax
    andl $0x00200000, %eax
    shrl $21, %eax

    ret
