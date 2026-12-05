.global print_memory_map

.equ E820_BUFFER_SEGMENT, 0x2000

.section .text, "ax"
.code16

print_memory_map:
    pushw %ds
    pushw %es
    pushw %bp

    cld

    xorw %ax, %ax
    movw %ax, %ds

    movw $E820_BUFFER_SEGMENT, %ax
    movw %ax, %es

    movw e820_entry_count, %bp
    xorw %di, %di

1:
    testw %bp, %bp
    jz 2f

    movw $text_e820_base, %si
    call print_text

    movl %es:0(%di), %eax
    movl %es:4(%di), %edx
    call print_hex64

    movw $text_e820_length, %si
    call print_text

    movl %es:8(%di), %eax
    movl %es:12(%di), %edx
    call print_hex64

    movw $text_e820_type, %si
    call print_text

    movl %es:16(%di), %eax
    call print_hex32

    movw $text_e820_attr, %si
    call print_text

    movl %es:20(%di), %eax
    call print_hex32

    movb $0x0D, %al
    call print_char
    movb $0x0A, %al
    call print_char

    addw $0x0018, %di
    decw %bp
    jmp 1b

2:
    popw %bp
    popw %es
    popw %ds
    ret

print_char:
    jmp serial_putchar

    pushal
    pushw %ds
    pushw %es

    movb $0x0E, %ah
    movb $0x00, %bh
    int $0x10

    popw %es
    popw %ds
    popal
    ret

print_text:
1:
    lodsb
    testb %al, %al
    jz 2f

    call print_char
    jmp 1b

2:
    ret


print_hex64:
    pushl %eax

    movl %edx, %eax
    call print_hex32

    popl %eax
    call print_hex32

    ret

.section .rodata

text_e820_base:
    .asciz "e820: base=0x"
text_e820_length:
    .asciz " length=0x"
text_e820_type:
    .asciz " type=0x"
text_e820_attr:
    .asciz " attr=0x"
