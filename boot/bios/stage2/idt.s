.section .text, "ax"
.code32

.equ IDT_ADDRESS,    0x00013000
.equ IDT_ENTRIES,    0x00000100
.equ IDT_ENTRY_SIZE, 0x00000010

.global setup_idt
setup_idt:
    pushal

    movl $IDT_ADDRESS, %edi
    movl $exception_handler, %eax
    movl $IDT_ENTRIES, %ecx

1:
    movw %ax,     0(%edi)
    movw $0x0018, 2(%edi)
    movb $0x00,   4(%edi)
    movb $0x8E,   5(%edi)

    movl %eax, %edx
    shrl $0x10, %edx
    movw %dx, 6(%edi)

    movl $0x00000000,  8(%edi)
    movl $0x00000000, 12(%edi)

    addl $IDT_ENTRY_SIZE, %edi
    loop 1b

    popal
    ret

.section .rodata
.balign 8

.global idt_descriptor
idt_descriptor:
    .word (IDT_ENTRIES * IDT_ENTRY_SIZE) - 1
    .quad IDT_ADDRESS

.section .text, "ax"
.code64

.global exception_handler
exception_handler:
    cli

1:
    hlt
    jmp 1b
