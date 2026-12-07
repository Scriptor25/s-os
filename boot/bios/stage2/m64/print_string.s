.global print_string_64

.section .text, "ax"
.code64

print_string_64:
    cld

    pushq %rsi

    movq %rax, %rsi

1:
    lodsb

    testb %al, %al
    jz 2f

    call serial_putchar_64

    jmp 1b

2:
    popq %rsi
    ret
