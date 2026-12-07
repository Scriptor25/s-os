.global print_hex64_16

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
