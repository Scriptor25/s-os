.global print_hex32_16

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
