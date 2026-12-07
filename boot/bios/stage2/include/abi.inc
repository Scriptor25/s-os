.macro ABI_CUSTOM_TO_SYSV
    pushq %rdi
    pushq %rsi
    pushq %r8
    pushq %r9
    pushq %r10
    pushq %r11

    subq $8, %rsp
.endm

.macro ABI_SYSV_TO_CUSTOM
    addq $8, %rsp

    popq %r11
    popq %r10
    popq %r9
    popq %r8
    popq %rsi
    popq %rdi
.endm

.macro ABI_SYSV_TO_CUSTOM_CALL
    pushq %rbx
    pushq %rbp
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15

    subq $8, %rsp
.endm

.macro ABI_CUSTOM_TO_SYSV_RETURN
    addq $8, %rsp

    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbp
    popq %rbx
.endm
