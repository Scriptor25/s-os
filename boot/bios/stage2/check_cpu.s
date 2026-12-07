.global check_cpu
.global cpu_nx

.section .text, "ax"
.code16

check_cpu:
    cld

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

    testl $0x20000000, %edx
    jz check_cpu_no_long_mode

    xorl %eax, %eax
    testl $0x00100000, %edx
    setnz %al
    movb %al, cpu_nx

    xorl %eax, %eax

check_cpu_done:
    ret

check_cpu_error:
    pushl %edx
    call print_string
    popl %eax
    jmp check_cpu_done

check_cpu_no_cpuid:
    movl $0x00000001, %edx
    movl $error_no_cpuid_message, %eax
    jmp check_cpu_error

check_cpu_no_leaf1:
    movl $0x00000002, %edx
    movl $error_no_leaf1_message, %eax
    jmp check_cpu_error

check_cpu_no_fpu:
    movl $0x00000003, %edx
    movl $error_no_fpu_message, %eax
    jmp check_cpu_error

check_cpu_no_msr:
    movl $0x00000004, %edx
    movl $error_no_msr_message, %eax
    jmp check_cpu_error

check_cpu_no_pae:
    movl $0x00000005, %edx
    movl $error_no_pae_message, %eax
    jmp check_cpu_error

check_cpu_no_cx8:
    movl $0x00000006, %edx
    movl $error_no_cx8_message, %eax
    jmp check_cpu_error

check_cpu_no_cmov:
    movl $0x00000007, %edx
    movl $error_no_cmov_message, %eax
    jmp check_cpu_error

check_cpu_no_fxsr:
    movl $0x00000008, %edx
    movl $error_no_fxsr_message, %eax
    jmp check_cpu_error

check_cpu_no_sse:
    movl $0x00000009, %edx
    movl $error_no_sse_message, %eax
    jmp check_cpu_error

check_cpu_no_sse2:
    movl $0x0000000A, %edx
    movl $error_no_sse2_message, %eax
    jmp check_cpu_error

check_cpu_no_extended:
    movl $0x0000000B, %edx
    movl $error_no_extended_message, %eax
    jmp check_cpu_error

check_cpu_no_long_mode:
    movl $0x0000000C, %edx
    movl $error_no_long_mode_message, %eax
    jmp check_cpu_error

.section .rodata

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

.section .data

cpu_nx:
    .byte 0
