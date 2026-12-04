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
    jnz _start_enabled

    movw $0x2401, %ax
    int $0x15

    call check_a20
    testb %al, %al
    jnz _start_enabled

    inb $0x92, %al
    orb $0x02, %al
    andb $0xFE, %al
    outb %al, $0x92

    call check_a20
    testb %al, %al
    jz _start_error

_start_enabled:
    xorw %ax, %ax
    movw %ax, %ds

    movw $message, %si
    call print_string

_start_halt:
    cli
1:
    hlt
    jmp 1b

_start_error:
    xorw %ax, %ax
    movw %ax, %ds

    movw $error_message, %si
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

.section .rodata

message:
    .asciz "stage 2: A20 enabled"

error_message:
    .asciz "stage 2: failed to enable A20"
