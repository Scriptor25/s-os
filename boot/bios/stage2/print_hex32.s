.global print_hex32_16
.global print_hex32_64

.section .text, "ax"
.code16

print_hex32_16:
    cld

    pushl %esi
    pushl %edi

    movl %eax, %esi
    movl $0x00000008, %edi

1:
    roll $4, %esi

    movl %esi, %eax
    movb %al, %dl
    andb $0x0F, %dl

    cmpb $0x09, %dl
    jbe 2f

    addb $0x37, %dl
    jmp 3f

2:
    addb $0x30, %dl

3:
    movzbl %dl, %eax
    call serial_putchar_16

    decl %edi
    jnz 1b

    popl %edi
    popl %esi
    ret

.code64

print_hex32_64:
    cld

    pushq %rsi
    pushq %rdi

    movq %rax, %rsi
    movl $0x00000008, %edi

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
