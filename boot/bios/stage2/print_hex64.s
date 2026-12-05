.global print_hex64

.section .text, "ax"
.code16

print_hex64:
    pushl %esi
    pushl %edi

    movl %ebx, %esi
    movl %eax, %edi

    movl %esi, %eax
    call print_hex32

    movl %edi, %eax
    call print_hex32

    popl %edi
    popl %esi
    ret
