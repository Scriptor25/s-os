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

check_cpu_no_cpuid:
    movl $0x00000001, %eax
    jmp check_cpu_done

check_cpu_no_leaf1:
    movl $0x00000002, %eax
    jmp check_cpu_done

check_cpu_no_fpu:
    movl $0x00000003, %eax
    jmp check_cpu_done

check_cpu_no_msr:
    movl $0x00000004, %eax
    jmp check_cpu_done

check_cpu_no_pae:
    movl $0x00000005, %eax
    jmp check_cpu_done

check_cpu_no_cx8:
    movl $0x00000006, %eax
    jmp check_cpu_done

check_cpu_no_cmov:
    movl $0x00000007, %eax
    jmp check_cpu_done

check_cpu_no_fxsr:
    movl $0x00000008, %eax
    jmp check_cpu_done

check_cpu_no_sse:
    movl $0x00000009, %eax
    jmp check_cpu_done

check_cpu_no_sse2:
    movl $0x0000000A, %eax
    jmp check_cpu_done

check_cpu_no_extended:
    movl $0x0000000B, %eax
    jmp check_cpu_done

check_cpu_no_long_mode:
    movl $0x0000000C, %eax
    jmp check_cpu_done

.section .data

cpu_nx:
    .byte 0
