.global collect_vbe

.equ VBE_CONTROLLER_SEGMENT, 0x3000
.equ VBE_MODE_INFO_SEGMENT,  0x3020

.equ VBE_MODE_LIST_LIMIT, 0x0100

.equ VBE_STATUS_OK, 0x004F

.equ VBE_FUNCTION_CONTROLLER, 0x4F00
.equ VBE_FUNCTION_MODE_INFO,  0x4F01
.equ VBE_FUNCTION_SET_MODE,   0x4F02

.equ VBE_MODE_LFB, 0x4000

.section .text, "ax"
.code16

collect_vbe:
    cld

    pushl %esi
    pushl %edi
    pushl %ebp
    pushw %ds
    pushw %es
    pushw %fs
    pushw %gs

    xorw %ax, %ax
    movw %ax, %ds

    movl $0x00000000, vbe_best_pixels
    movl $0x00000000, vbe_mode_count
    movl $0x00000000, vbe_best_mode

    movl $0x00000000, vbe_width
    movl $0x00000000, vbe_height
    movl $0x00000000, vbe_pitch
    movl $0x00000000, vbe_framebuffer_address
    movl $0x00000000, vbe_framebuffer_size

    movw $VBE_CONTROLLER_SEGMENT, %ax
    movw %ax, %es

    movl $0x32454256, %es:0

    pushal
    pushw %ds
    pushw %es
    pushw %fs
    pushw %gs

    movw $VBE_CONTROLLER_SEGMENT, %ax
    movw %ax, %es
    xorw %di, %di

    movw $VBE_FUNCTION_CONTROLLER, %ax
    int $0x10

    pushw %ax
    xorw %ax, %ax
    movw %ax, %ds
    popw %ax
    movw %ax, vbe_bios_status

    popw %gs
    popw %fs
    popw %es
    popw %ds
    popal

    cmpw $VBE_STATUS_OK, vbe_bios_status
    jne collect_vbe_failed_controller

    movw $VBE_CONTROLLER_SEGMENT, %ax
    movw %ax, %ds

    cmpl $0x41534556, 0
    jne collect_vbe_failed_signature

    movw 4, %bp
    movw 14, %si

    movw 16, %ax
    movw %ax, %fs

    xorw %ax, %ax
    movw %ax, %ds

    movw %bp, vbe_version

collect_vbe_next_mode:
    cmpl $VBE_MODE_LIST_LIMIT, vbe_mode_count
    jae collect_vbe_failed_mode_limit

    movw %fs:(%si), %ax
    addw $0x0002, %si

    cmpw $0xFFFF, %ax
    je collect_vbe_modes_finished

    movw %ax, vbe_current_mode
    incl vbe_mode_count

    pushal
    pushw %ds
    pushw %es
    pushw %fs
    pushw %gs

    movw $VBE_MODE_INFO_SEGMENT, %ax
    movw %ax, %es
    xorw %di, %di

    movw vbe_current_mode, %cx
    movw $VBE_FUNCTION_MODE_INFO, %ax
    int $0x10

    pushw %ax
    xorw %ax, %ax
    movw %ax, %ds
    popw %ax
    movw %ax, vbe_bios_status

    popw %gs
    popw %fs
    popw %es
    popw %ds
    popal

    cmpw $VBE_STATUS_OK, vbe_bios_status
    jne collect_vbe_next_mode

    movw $VBE_MODE_INFO_SEGMENT, %ax
    movw %ax, %es

    movw %es:0, %ax
    andw $0x0091, %ax
    cmpw $0x0091, %ax
    jne collect_vbe_next_mode

    cmpb $0x06, %es:27
    jne collect_vbe_next_mode

    cmpb $0x20, %es:25
    jne collect_vbe_next_mode

    movzwl %es:18, %eax
    testl %eax, %eax
    jz collect_vbe_next_mode
    movl %eax, vbe_candidate_width

    movzwl %es:20, %eax
    testl %eax, %eax
    jz collect_vbe_next_mode
    movl %eax, vbe_candidate_height

    cmpw $0x0300, vbe_version
    jb collect_vbe_legacy_pitch

    movzwl %es:50, %eax
    testl %eax, %eax
    jnz collect_vbe_pitch_ready

collect_vbe_legacy_pitch:
    movzwl %es:16, %eax

collect_vbe_pitch_ready:
    testl %eax, %eax
    jz collect_vbe_next_mode

    movl %eax, vbe_candidate_pitch

    movl %es:40, %eax
    testl %eax, %eax
    jz collect_vbe_next_mode

    movl %eax, vbe_candidate_address

    movl vbe_candidate_width, %eax
    imull vbe_candidate_height, %eax

    cmpl vbe_best_pixels, %eax
    jbe collect_vbe_next_mode

    movl %eax, vbe_best_pixels

    movw vbe_current_mode, %ax
    movw %ax, vbe_best_mode

    movl vbe_candidate_width, %eax
    movl %eax, vbe_width
    
    movl vbe_candidate_height, %eax
    movl %eax, vbe_height
    
    movl vbe_candidate_pitch, %eax
    movl %eax, vbe_pitch
    
    movl vbe_candidate_address, %eax
    movl %eax, vbe_framebuffer_address

    movl vbe_pitch, %eax
    mull vbe_height
    movl %eax, vbe_framebuffer_size

    jmp collect_vbe_next_mode

collect_vbe_modes_finished:
    cmpl $0x00000000, vbe_best_pixels
    je collect_vbe_failed_no_mode

    movw vbe_best_mode, %ax
    movw %ax, vbe_mode

    pushal
    pushw %ds
    pushw %es
    pushw %fs
    pushw %gs

    movw vbe_best_mode, %bx
    orw $VBE_MODE_LFB, %bx

    movw $VBE_FUNCTION_SET_MODE, %ax
    int $0x10

    pushw %ax
    xorw %ax, %ax
    movw %ax, %ds
    popw %ax
    movw %ax, vbe_bios_status

    popw %gs
    popw %fs
    popw %es
    popw %ds
    popal

    cmpw $VBE_STATUS_OK, vbe_bios_status
    jne collect_vbe_failed_set_mode

    xorl %eax, %eax

collect_vbe_done:
    popw %gs
    popw %fs
    popw %es
    popw %ds
    popl %ebp
    popl %edi
    popl %esi
    ret

collect_vbe_failed_controller:
    movl $0x00000001, %eax
    jmp collect_vbe_done

collect_vbe_failed_signature:
    movl $0x00000002, %eax
    jmp collect_vbe_done

collect_vbe_failed_mode_limit:
    movl $0x00000003, %eax
    jmp collect_vbe_done

collect_vbe_failed_no_mode:
    movl $0x00000004, %eax
    jmp collect_vbe_done

collect_vbe_failed_set_mode:
    movl $0x00000005, %eax
    jmp collect_vbe_done

.section .data
.balign 4

vbe_mode:
    .word 0

vbe_best_mode:
    .word 0

vbe_current_mode:
    .word 0

vbe_version:
    .word 0

vbe_bios_status:
    .word 0

vbe_mode_count:
    .long 0

vbe_best_pixels:
    .long 0

vbe_candidate_width:
    .long 0

vbe_candidate_height:
    .long 0

vbe_candidate_pitch:
    .long 0

vbe_candidate_address:
    .long 0

vbe_width:
    .long 0

vbe_height:
    .long 0

vbe_pitch:
    .long 0

vbe_framebuffer_address:
    .long 0

vbe_framebuffer_size:
    .long 0
