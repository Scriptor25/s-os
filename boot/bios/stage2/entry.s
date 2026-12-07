.global _start

.section .entry, "ax"
.code16

_start:
    cli
    cld

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss

    movw $0x7000, %sp

    sti

    call serial_init

    call check_a20
    testl %eax, %eax
    jnz _start_a20_enabled

    movw $0x2401, %ax
    int $0x15

    call check_a20
    testl %eax, %eax
    jnz _start_a20_enabled

    inb $0x92, %al
    orb $0x02, %al
    andb $0xFE, %al
    outb %al, $0x92

    call check_a20
    testl %eax, %eax
    jz _start_a20_failed

_start_a20_enabled:
    cli

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es

    movl $success_a20_enabled_message, %eax
    call print_string

    sti

    call collect_memory_map

    testl %eax, %eax
    jnz _start_e820_failed

    call print_memory_map

    cli

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es

    movl $success_e820_message, %eax
    call print_string

    call check_cpu
    testl %eax, %eax
    jnz _start_halt

    movl $success_cpu_message, %eax
    call print_string

    call setup_idt

    call load_gdt

    cmpb $0x00, cpu_nx
    je enter_protected_mode

    movl $success_cpu_nx_message, %eax
    call print_string

    jmp enter_protected_mode

_start_halt:
    cli
1:
    hlt
    jmp 1b

_start_a20_failed:
    cli

    xorw %ax, %ax
    movw %ax, %ds

    movl $error_a20_message, %eax
    call print_string

    jmp _start_halt

_start_e820_failed:
    cli

    xorw %ax, %ax
    movw %ax, %ds

    movl $error_e820_message, %eax
    call print_string

    jmp _start_halt

.section .rodata

success_a20_enabled_message:
    .asciz "a20: enabled\r\n"

error_a20_message:
    .asciz "a20: failed to enable a20 line\r\n"

success_e820_message:
    .asciz "e820: memory map collected\r\n"

error_e820_message:
    .asciz "e820: memory map collection failed\r\n"

success_cpu_message:
    .asciz "cpu: required features available\r\n"

success_cpu_nx_message:
    .asciz "cpu: nx feature available\r\n"
