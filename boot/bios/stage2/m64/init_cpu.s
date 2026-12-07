.include "layout.inc"

.global init_cpu

.section .text, "ax"
.code64

init_cpu:
    cld

    pushq %rsi

    movq %cr0, %rax
    orl $0x00000022, %eax
    andl $0xFFFFFFF3, %eax
    movq %rax, %cr0

    movq %cr4, %rax
    orl $0x00000600, %eax
    movq %rax, %cr4

    fninit

    movl $mxcsr_default, %esi
    ldmxcsr (%rsi)

    movl $STAGE2_HANDOFF_CPU_NX, %esi
    cmpb $0x00, (%rsi)
    je 1f

    movl $0xC0000080, %ecx
    rdmsr

    orl $0x00000800, %eax
    wrmsr

1:
    popq %rsi
    ret

.section .rodata
.balign 4

mxcsr_default:
    .long 0x00001F80
