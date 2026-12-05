.global print_hex32

.section .text, "ax"

print_hex32:
    pushw %cx
    pushw %dx

    movw $0x0008, %cx

1:
    roll $0x04, %eax

    movb %al, %dl
    andb $0x0F, %dl

    cmpb $0x09, %dl
    jbe 2f

    addb $0x37, %dl
    jmp 3f

2:
    addb $0x30, %dl

3:
    movb %dl, %al
    call print_char

    loop 1b

    popw %dx
    popw %cx
    ret
