.global print_hex64_16
.global print_hex64_64

.section .text, "ax"
.code16

print_hex64_16:
    pushl %esi
    pushl %edi

    movl %ebx, %esi
    movl %eax, %edi

    movl %esi, %eax
    call print_hex32_16

    movl %edi, %eax
    call print_hex32_16

    popl %edi
    popl %esi
    ret

.code64

print_hex64_64:
    pushq %rsi
    pushq %rdi

    movq %rbx, %rsi
    movq %rax, %rdi

    movq %rsi, %rax
    call print_hex32_64

    movq %rdi, %rax
    call print_hex32_64

    popq %rdi
    popq %rsi
    ret
