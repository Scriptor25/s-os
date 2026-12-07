.include "layout.inc"

.global collect_memory_map
.global e820_entry_count

.equ E820_BUFFER_SEGMENT,  0x00002000
.equ E820_MAX_ENTRY_COUNT, 0x00000080
.equ E820_ENTRY_SIZE,      0x00000018
.equ E820_SIGNATURE,       0x534D4150

.section .text, "ax"
.code16

collect_memory_map:
    cld

    pushl %esi
    pushl %edi
    pushl %ebp
    pushw %ds
    pushw %es

    xorw %ax, %ax
    movw %ax, %ds

    movl $0x00000000, e820_entry_count
    movl $0x00000000, e820_continuation

    movw $E820_BUFFER_SEGMENT, %ax
    movw %ax, %es
    xorw %di, %di

collect_memory_map_next:
    cmpl $E820_MAX_ENTRY_COUNT, e820_entry_count
    jae collect_memory_map_failed_max

    movl $0x00000001, %es:20(%di)

    movl $0x0000E820, %eax
    movl $E820_SIGNATURE, %edx
    movl $E820_ENTRY_SIZE, %ecx
    movl e820_continuation, %ebx

    pushw %es
    pushw %di

    int $0x15

    popw %di
    popw %es

    xorw %dx, %dx
    movw %dx, %ds
    cld

    jc collect_memory_map_failed_bios

    cmpl $E820_SIGNATURE, %eax
    jne collect_memory_map_failed_signature

    cmpl $0x00000014, %ecx
    je collect_memory_map_valid_size

    cmpl $0x00000018, %ecx
    jne collect_memory_map_failed_size

collect_memory_map_valid_size:
    movl %ebx, e820_continuation

    incl e820_entry_count

    addw $E820_ENTRY_SIZE, %di

    testl %ebx, %ebx
    jnz collect_memory_map_next

    movl $0x00020000, SCRATCHPAD_E820_ADDRESS
    movl e820_entry_count, %eax
    movl %eax, SCRATCHPAD_E820_COUNT

    xorl %eax, %eax

collect_memory_map_done:
    popw %es
    popw %ds
    popl %ebp
    popl %edi
    popl %esi
    ret

collect_memory_map_failed_max:
    movl $0x00000001, %eax
    jmp collect_memory_map_done
collect_memory_map_failed_bios:
    movl $0x00000002, %eax
    jmp collect_memory_map_done
collect_memory_map_failed_signature:
    movl $0x00000003, %eax
    jmp collect_memory_map_done
collect_memory_map_failed_size:
    movl $0x00000004, %eax
    jmp collect_memory_map_done

.section .data

.balign 4
e820_entry_count:
    .long 0

.balign 4
e820_continuation:
    .long 0
