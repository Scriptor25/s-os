.global print_memory_map

.equ E820_BUFFER_SEGMENT, 0x2000
.equ E820_ENTRY_SIZE,     0x0018

.section .text, "ax"
.code16

print_memory_map:
    cld

    pushl %esi
    pushl %edi
    pushl %ebp
    pushw %ds
    pushw %es

    xorw %ax, %ax
    movw %ax, %ds

    movw $E820_BUFFER_SEGMENT, %ax
    movw %ax, %es

    movl e820_entry_count, %ebp
    xorw %di, %di

1:
    testl %ebp, %ebp
    jz 2f

    movl $text_e820_base, %eax
    call print_string_16

    movl %es:0(%di), %eax
    movl %es:4(%di), %ebx
    call print_hex64_16

    movl $text_e820_length, %eax
    call print_string_16

    movl %es:8(%di), %eax
    movl %es:12(%di), %ebx
    call print_hex64_16

    movl $text_e820_type, %eax
    call print_string_16

    movl %es:16(%di), %eax
    call print_hex32_16

    movl $text_e820_attr, %eax
    call print_string_16

    movl %es:20(%di), %eax
    call print_hex32_16

    movl $0x0000000D, %eax
    call serial_putchar_16
    movl $0x0000000A, %eax
    call serial_putchar_16

    addw $E820_ENTRY_SIZE, %di
    decl %ebp
    jmp 1b

2:
    popw %es
    popw %ds
    popl %ebp
    popl %edi
    popl %esi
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
