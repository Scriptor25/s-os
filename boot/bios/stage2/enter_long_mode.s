.global enter_long_mode

.equ PML4_ADDRESS, 0x00010000
.equ PDPT_ADDRESS, 0x00011000
.equ PD_ADDRESS,   0x00012000

.section .text, "ax"
.code32

enter_long_mode:
    cli
    cld

    movl $PML4_ADDRESS, %edi
    xorl %eax, %eax
    movl $(3 * 4096 / 4), %ecx
    rep stosl

    movl $(PDPT_ADDRESS | 0x00000003), PML4_ADDRESS

    movl $(PD_ADDRESS | 0x00000003), PDPT_ADDRESS

    movl $PD_ADDRESS, %edi
    movl $0x00000083, %eax
    movl $0x00000200, %ecx

1:
    movl %eax, (%edi)
    movl $0x00000000, 4(%edi)

    addl $0x00200000, %eax
    addl $0x00000008, %edi

    loop 1b

    movl %cr4, %eax
    orl $0x00000020, %eax
    movl %eax, %cr4

    movl $PML4_ADDRESS, %eax
    movl %eax, %cr3

    movl $0xC0000080, %ecx
    rdmsr

    orl $0x00000100, %eax
    wrmsr

    movl %cr0, %eax
    orl $0x80000000, %eax
    movl %eax, %cr0

    ljmp $0x0018, $long_mode_entry

.code64

long_mode_entry:
    call load_idt

    movw $0x0010, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl $0x00007000, %esp

    call init_cpu

    // TODO: load kernel image
    // TODO: load kernel modules
    // TODO: build boot structure from collected data
    // TODO: handoff execution to kernel

    jmp long_mode_halt

long_mode_halt:
    cli

1:
    hlt
    jmp 1b
