.include "layout.inc"

.global real_mode_entry

.section .entry, "ax"
.code16

real_mode_entry:
    cli
    cld

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss

    movw $STACK_TOP, %sp

    movw $SCRATCHPAD_ADDRESS, %di
    movw $12, %cx
    xorl %eax, %eax
    rep stosl

    sti

    call serial_init

    call check_a20
    testl %eax, %eax
    jnz real_mode_entry_a20_enabled

    movw $0x2401, %ax
    int $0x15

    call check_a20
    testl %eax, %eax
    jnz real_mode_entry_a20_enabled

    inb $0x92, %al
    orb $0x02, %al
    andb $0xFE, %al
    outb %al, $0x92

    call check_a20
    testl %eax, %eax
    jz real_mode_entry_a20_failed

real_mode_entry_a20_enabled:
    cli

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es

    sti
    call collect_memory_map
    cli

    testl %eax, %eax
    jnz real_mode_entry_e820_failed

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es

    sti
    call collect_vbe
    cli

    testl %eax, %eax
    jnz real_mode_entry_vbe_failed

    call check_cpu
    testl %eax, %eax
    jnz real_mode_entry_cpu_failed

    call print_memory_map

    call load_gdt

    jmp enter_protected_mode

real_mode_entry_halt:
    cli
1:
    hlt
    jmp 1b

real_mode_entry_a20_failed:
    cli

    xorw %ax, %ax
    movw %ax, %ds

    movl $error_a20_message, %eax
    call print_string_16

    jmp real_mode_entry_halt

real_mode_entry_e820_failed:
    cli

    xorw %ax, %ax
    movw %ax, %ds

    movl $error_e820_message, %eax
    call print_string_16

    jmp real_mode_entry_halt

real_mode_entry_vbe_failed:
    cli

    xorw %ax, %ax
    movw %ax, %ds

    movl $error_vbe_message, %eax
    call print_string_16

    jmp real_mode_entry_halt

real_mode_entry_cpu_failed:
    movl %eax, %edx

    movl $error_cpu_no_cpuid_message, %eax
    cmp $0x00000001, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_leaf1_message, %eax
    cmp $0x00000002, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_fpu_message, %eax
    cmp $0x00000003, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_msr_message, %eax
    cmp $0x00000004, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_pae_message, %eax
    cmp $0x00000005, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_cx8_message, %eax
    cmp $0x00000006, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_cmov_message, %eax
    cmp $0x00000007, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_fxsr_message, %eax
    cmp $0x00000008, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_sse_message, %eax
    cmp $0x00000009, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_sse2_message, %eax
    cmp $0x0000000A, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_extended_message, %eax
    cmp $0x0000000B, %edx
    je real_mode_entry_cpu_error
    
    movl $error_cpu_no_long_mode_message, %eax
    cmp $0x0000000C, %edx
    je real_mode_entry_cpu_error

    movl $error_cpu_unknown_message, %eax

real_mode_entry_cpu_error:
    call print_string_16
    jmp real_mode_entry_halt

.section .rodata

error_a20_message:
    .asciz "a20: failed to enable a20 line\r\n"

error_e820_message:
    .asciz "e820: memory map collection failed\r\n"

error_vbe_message:
    .asciz "vbe: mode selection failed\r\n"

error_cpu_no_cpuid_message:
    .asciz "cpu: cpuid unavailable\r\n"

error_cpu_no_leaf1_message:
    .asciz "cpu: cpuid leaf 1 unavailable\r\n"

error_cpu_no_fpu_message:
    .asciz "cpu: fpu unavailable\r\n"

error_cpu_no_msr_message:
    .asciz "cpu: msr unavailable\r\n"

error_cpu_no_pae_message:
    .asciz "cpu: pae unavailable\r\n"

error_cpu_no_cx8_message:
    .asciz "cpu: cmpxchg8b unavailable\r\n"

error_cpu_no_cmov_message:
    .asciz "cpu: cmov unavailable\r\n"

error_cpu_no_fxsr_message:
    .asciz "cpu: fxsave unavailable\r\n"

error_cpu_no_sse_message:
    .asciz "cpu: sse unavailable\r\n"

error_cpu_no_sse2_message:
    .asciz "cpu: sse2 unavailable\r\n"

error_cpu_no_extended_message:
    .asciz "cpu: extended cpuid unavailable\r\n"

error_cpu_no_long_mode_message:
    .asciz "cpu: long mode unavailable\r\n"

error_cpu_unknown_message:
    .asciz "cpu: unknown error\r\n"
