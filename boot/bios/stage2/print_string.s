.global print_string

.section .text, "ax"
.code16

print_string:
    cld

    pushl %esi

    movw %ax, %si

1:
    lodsb

    testb %al, %al
    jz 2f

    call serial_putchar

    jmp 1b

2:
    popl %esi
    ret
