.global setup_idt
.global load_idt

.equ IDT_ADDRESS,    0x00013000
.equ IDT_ENTRIES,    0x00000100
.equ IDT_ENTRY_SIZE, 0x00000010

.section .text, "ax"
.code64

setup_idt:
    cld
    pushq %rdi
    pushq %rsi

    movl $IDT_ADDRESS, %edi
    movl $exception_handler, %eax
    movl $IDT_ENTRIES, %ecx

1:
    movw %ax,     0(%edi)
    movw $0x0018, 2(%edi)
    movb $0x00,   4(%edi)
    movb $0x8E,   5(%edi)

    movl %eax, %edx
    shrl $16, %edx
    movw %dx, 6(%edi)

    movl $0x00000000,  8(%edi)
    movl $0x00000000, 12(%edi)

    addl $IDT_ENTRY_SIZE, %edi
    loop 1b

    popq %rsi
    popq %rdi
    ret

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
