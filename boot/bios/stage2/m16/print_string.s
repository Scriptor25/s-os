.global print_string_16

.section .text, "ax"
.code16

print_string_16:
    cld

    pushl %esi

    movw %ax, %si

1:
    lodsb

    testb %al, %al
    jz 2f

    call serial_putchar_16

    jmp 1b

2:
    popl %esi
    ret
