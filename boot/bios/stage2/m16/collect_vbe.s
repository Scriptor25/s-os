.include "layout.inc"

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
    movw %ax, vbe_candidate_attributes
    
    movzwl %es:18, %eax
    movl %eax, vbe_candidate_width
    
    movzwl %es:20, %eax
    movl %eax, vbe_candidate_height
    
    movzbl %es:25, %eax
    movl %eax, vbe_candidate_bpp
    
    movzbl %es:27, %eax
    movl %eax, vbe_candidate_memory_model

    cmpw $0x0300, vbe_version
    jb collect_vbe_legacy_pitch

    movzwl %es:50, %eax
    testl %eax, %eax
    jnz collect_vbe_pitch_ready

collect_vbe_legacy_pitch:
    movzwl %es:16, %eax

collect_vbe_pitch_ready:
    movl %eax, vbe_candidate_pitch

    movl %es:40, %eax
    movl %eax, vbe_candidate_framebuffer_address

    xorl %edx, %edx

    movw vbe_candidate_attributes, %ax
    andw $0x0091, %ax
    cmpw $0x0091, %ax
    jne collect_vbe_skip_candidate

    cmpl $0x00000020, vbe_candidate_bpp
    jne collect_vbe_skip_candidate
    cmpl $0x00000006, vbe_candidate_memory_model
    jne collect_vbe_skip_candidate
    cmpl $0x00000000, vbe_candidate_width
    je collect_vbe_skip_candidate
    cmpl $0x00000000, vbe_candidate_height
    je collect_vbe_skip_candidate
    cmpl $0x00000000, vbe_candidate_pitch
    je collect_vbe_skip_candidate
    cmpl $0x00000000, vbe_candidate_framebuffer_address
    je collect_vbe_skip_candidate

    movl vbe_candidate_width, %eax
    imull vbe_candidate_height, %eax

    cmpl vbe_best_pixels, %eax
    jbe collect_vbe_skip_candidate

    movl %eax, vbe_best_pixels

    movw vbe_current_mode, %ax
    movw %ax, vbe_best_mode

    movl vbe_candidate_width, %eax
    movl %eax, vbe_width
    
    movl vbe_candidate_height, %eax
    movl %eax, vbe_height
    
    movl vbe_candidate_pitch, %eax
    movl %eax, vbe_pitch
    
    movl vbe_candidate_framebuffer_address, %eax
    movl %eax, vbe_framebuffer_address

    movl vbe_pitch, %eax
    mull vbe_height
    movl %eax, vbe_framebuffer_size

    movl $0x00000001, %edx

collect_vbe_skip_candidate:
    movl %edx, %eax
    call vbe_print_candidate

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

    movw vbe_mode, %ax
    movw %ax, SCRATCHPAD_VBE_MODE

    movb $0x20, SCRATCHPAD_FRAMEBUFFER_BPP

    movl vbe_width, %eax
    movl %eax, SCRATCHPAD_FRAMEBUFFER_WIDTH
    
    movl vbe_height, %eax
    movl %eax, SCRATCHPAD_FRAMEBUFFER_HEIGHT
    
    movl vbe_pitch, %eax
    movl %eax, SCRATCHPAD_FRAMEBUFFER_PITCH
    
    movl vbe_framebuffer_address, %eax
    movl %eax, SCRATCHPAD_FRAMEBUFFER_ADDRESS
    movl $0, SCRATCHPAD_FRAMEBUFFER_ADDRESS + 4
    
    movl vbe_framebuffer_size, %eax
    movl %eax, SCRATCHPAD_FRAMEBUFFER_SIZE
    movl $0, SCRATCHPAD_FRAMEBUFFER_SIZE + 4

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

vbe_print_candidate:
    cld
    pushl %edi

    movl %eax, %edi

    movl $vbe_print_mode, %eax
    call print_string_16

    movzwl vbe_current_mode, %eax
    call print_hex32_16

    movl $vbe_print_attributes, %eax
    call print_string_16

    movzwl vbe_candidate_attributes, %eax
    call print_hex32_16
    
    movl $vbe_print_width, %eax
    call print_string_16

    movl vbe_candidate_width, %eax
    call print_hex32_16
    
    movl $vbe_print_height, %eax
    call print_string_16

    movl vbe_candidate_height, %eax
    call print_hex32_16
    
    movl $vbe_print_bpp, %eax
    call print_string_16

    movl vbe_candidate_bpp, %eax
    call print_hex32_16
    
    movl $vbe_print_memory_model, %eax
    call print_string_16

    movl vbe_candidate_memory_model, %eax
    call print_hex32_16
    
    movl $vbe_print_pitch, %eax
    call print_string_16

    movl vbe_candidate_pitch, %eax
    call print_hex32_16
    
    movl $vbe_print_framebuffer_address, %eax
    call print_string_16

    movl vbe_candidate_framebuffer_address, %eax
    call print_hex32_16

    testl %edi, %edi
    jnz vbe_print_candidate_usable

    movl $vbe_print_rejected, %eax
    call print_string_16

    jmp vbe_print_candidate_done

vbe_print_candidate_usable:
    movl $vbe_print_usable, %eax
    call print_string_16

vbe_print_candidate_done:
    popl %edi
    ret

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

vbe_candidate_attributes:
    .word 0

vbe_candidate_width:
    .long 0

vbe_candidate_height:
    .long 0

vbe_candidate_bpp:
    .long 0

vbe_candidate_memory_model:
    .long 0

vbe_candidate_pitch:
    .long 0

vbe_candidate_framebuffer_address:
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

.section .rodata

vbe_print_mode:
    .asciz "vbe: mode=0x"

vbe_print_attributes:
    .asciz " attr=0x"

vbe_print_width:
    .asciz " width=0x"

vbe_print_height:
    .asciz " height=0x"

vbe_print_bpp:
    .asciz " bpp=0x"

vbe_print_memory_model:
    .asciz " model=0x"

vbe_print_pitch:
    .asciz " pitch=0x"

vbe_print_framebuffer_address:
    .asciz " fb=0x"

vbe_print_usable:
    .asciz " usable\r\n"

vbe_print_rejected:
    .asciz " rejected\r\n"
