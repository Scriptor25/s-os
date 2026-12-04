.section .text, "ax"
.code16

.global print_string
print_string:
    pushf

    pushw %bx

print_string_loop:
    lodsb
    testb %al, %al
    jz print_string_done

    movb $0x0E, %ah
    movw $0x0007, %bx

    pushw %ds
    pushw %si
    
    int $0x10
    
    popw %si
    popw %ds

    jmp print_string_loop

print_string_done:
    popw %bx

    popf
    ret
