.section .text.entry, "ax"
.code16

.global _start

_start:
    cli
    cld

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss

    movw $0x7000, %sp

    sti

    call check_a20
    testb %al, %al
    jnz _start_a20_enabled

    movw $0x2401, %ax
    int $0x15

    call check_a20
    testb %al, %al
    jnz _start_a20_enabled

    inb $0x92, %al
    orb $0x02, %al
    andb $0xFE, %al
    outb %al, $0x92

    call check_a20
    testb %al, %al
    jz _start_a20_error

_start_a20_enabled:
    cli

    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es

    movw $success_a20_enabled_message, %si
    call print_string

    call check_cpu
    testb %al, %al
    jz _start_halt

    movw $success_cpu_message, %si
    call print_string

    cmpb $0x00, cpu_nx
    je _start_halt

    movw $success_cpu_nx_message, %si
    call print_string

    call load_gdt

_start_halt:
    cli
1:
    hlt
    jmp 1b

_start_a20_error:
    xorw %ax, %ax
    movw %ax, %ds

    movw $error_no_a20_message, %si
    call print_string
    jmp _start_halt

check_a20:
    pushf
    cli

    pushw %ds
    pushw %es
    pushw %bx

    xorw %ax, %ax
    movw %ax, %ds

    movw $0xFFFF, %ax
    movw %ax, %es

    movb 0x0500, %bl
    movb %es:0x0510, %bh

    movb $0x00, 0x0500
    movb $0xFF, %es:0x0510

    cmpb $0xFF, 0x0500
    je check_a20_disabled

check_a20_enabled:
    movb $0x01, %al
    jmp check_a20_restore

check_a20_disabled:
    xorb %al, %al

check_a20_restore:
    movb %bh, %es:0x0510
    movb %bl, 0x0500

    popw %bx
    popw %es
    popw %ds

    popf
    ret

check_cpuid:
    pushfl
    popl %eax

    movl %eax, %ecx
    xorl $0x00200000, %eax

    pushl %eax
    popfl

    pushfl
    popl %eax

    pushl %ecx
    popfl

    xorl %ecx, %eax
    andl $0x00200000, %eax
    shrl $0x15, %eax

    ret

check_cpu:
    call check_cpuid
    testb %al, %al
    jz check_cpu_no_cpuid

    xorl %eax, %eax
    cpuid

    cmpl $0x00000001, %eax
    jb check_cpu_no_leaf1

    movl $0x00000001, %eax
    cpuid

    testl $0x00000001, %edx
    jz check_cpu_no_fpu
    
    testl $0x00000020, %edx
    jz check_cpu_no_msr
    
    testl $0x00000040, %edx
    jz check_cpu_no_pae
    
    testl $0x00000100, %edx
    jz check_cpu_no_cx8
    
    testl $0x00008000, %edx
    jz check_cpu_no_cmov
    
    testl $0x01000000, %edx
    jz check_cpu_no_fxsr
    
    testl $0x02000000, %edx
    jz check_cpu_no_sse
    
    testl $0x04000000, %edx
    jz check_cpu_no_sse2

    movl $0x80000000, %eax
    cpuid

    cmpl $0x80000001, %eax
    jb check_cpu_no_extended

    movl $0x80000001, %eax
    cpuid

    cmpl $0x20000000, %edx
    jb check_cpu_no_long_mode

    xorl %eax, %eax
    testl $0x00100000, %edx
    setnz %al
    movb %al, cpu_nx

    movb $0x01, %al
    ret

check_cpu_error:
    call print_string
    xorb %al, %al
    ret

check_cpu_no_cpuid:
    movw $error_no_cpuid_message, %si
    jmp check_cpu_error
check_cpu_no_leaf1:
    movw $error_no_leaf1_message, %si
    jmp check_cpu_error
check_cpu_no_fpu:
    movw $error_no_fpu_message, %si
    jmp check_cpu_error
check_cpu_no_msr:
    movw $error_no_msr_message, %si
    jmp check_cpu_error
check_cpu_no_pae:
    movw $error_no_pae_message, %si
    jmp check_cpu_error
check_cpu_no_cx8:
    movw $error_no_cx8_message, %si
    jmp check_cpu_error
check_cpu_no_cmov:
    movw $error_no_cmov_message, %si
    jmp check_cpu_error
check_cpu_no_fxsr:
    movw $error_no_fxsr_message, %si
    jmp check_cpu_error
check_cpu_no_sse:
    movw $error_no_sse_message, %si
    jmp check_cpu_error
check_cpu_no_sse2:
    movw $error_no_sse2_message, %si
    jmp check_cpu_error
check_cpu_no_extended:
    movw $error_no_extended_message, %si
    jmp check_cpu_error
check_cpu_no_long_mode:
    movw $error_no_long_mode_message, %si
    jmp check_cpu_error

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

load_gdt:
    cli
    lgdt gdt_desc
    ret

.section .rodata

success_a20_enabled_message:
    .asciz "a20: enabled\r\n"

error_no_a20_message:
    .asciz "a20: failed to enable a20 line\r\n"

success_cpu_message:
    .asciz "cpu: required features available\r\n"
success_cpu_nx_message:
    .asciz "cpu: nx available\r\n"

error_no_cpuid_message:
    .asciz "cpu: cpuid unavailable\r\n"
error_no_leaf1_message:
    .asciz "cpu: cpuid leaf 1 unavailable\r\n"
error_no_fpu_message:
    .asciz "cpu: fpu unavailable\r\n"
error_no_msr_message:
    .asciz "cpu: msr unavailable\r\n"
error_no_pae_message:
    .asciz "cpu: pae unavailable\r\n"
error_no_cx8_message:
    .asciz "cpu: cmpxchg8b unavailable\r\n"
error_no_cmov_message:
    .asciz "cpu: cmov unavailable\r\n"
error_no_fxsr_message:
    .asciz "cpu: fxsave unavailable\r\n"
error_no_sse_message:
    .asciz "cpu: sse unavailable\r\n"
error_no_sse2_message:
    .asciz "cpu: sse2 unavailable\r\n"
error_no_extended_message:
    .asciz "cpu: extended cpuid unavailable\r\n"
error_no_long_mode_message:
    .asciz "cpu: long mode unavailable\r\n"

.balign 8

gdt:
    .quad 0x0000000000000000
    .quad 0x00AF9A000000FFFF
    .quad 0x00CF92000000FFFF
gdt_end:

gdt_desc:
    .word gdt_end - gdt - 1
    .long gdt

.section .bss

cpu_nx:
    .byte 0
