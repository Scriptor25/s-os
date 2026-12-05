.global load_gdt

.section .text, "ax"
.code16

load_gdt:
    cli
    cld
    lgdt gdt_desc
    ret

.section .rodata
.balign 8

gdt:
    .quad 0x0000000000000000
    .quad 0x00CF9A000000FFFF
    .quad 0x00CF92000000FFFF
    .quad 0x00AF9A000000FFFF
gdt_end:

gdt_desc:
    .word gdt_end - gdt - 1
    .long gdt
