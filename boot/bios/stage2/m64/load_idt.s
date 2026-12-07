.global load_idt

.equ IDT_ADDRESS,    0x00013000
.equ IDT_ENTRIES,    0x00000100
.equ IDT_ENTRY_SIZE, 0x00000010

.section .text, "ax"
.code64

load_idt:
    cli
    cld
    movl $idt_descriptor, %eax
    lidt (%rax)
    ret

exception_handler:
    cli

    movl $exception_message, %eax
    call print_string_64

1:
    hlt
    jmp 1b

.section .rodata
.balign 8

idt_descriptor:
    .word (IDT_ENTRIES * IDT_ENTRY_SIZE) - 1
    .quad IDT_ADDRESS

.balign 8

exception_message:
    .asciz "exception occurred\r\n"
