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
    cld

    pushq %rsi
    pushq %rdi

    movq %rax, %rsi
    movl $0x00000010, %edi

1:
    rolq $4, %rsi

    movq %rsi, %rax
    andb $0x0F, %al

    cmpb $0x09, %al
    jbe 2f

    addb $0x37, %al
    jmp 3f

2:
    addb $0x30, %al

3:
    call serial_putchar_64

    decl %edi
    jnz 1b

    popq %rdi
    popq %rsi
    ret
