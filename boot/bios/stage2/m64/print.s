.include "abi.inc"

.global print_string
.global print_hex32
.global print_hex64 

.global serial_putchar_c

.section .text, "ax"
.code64

print_string:
    ABI_CUSTOM_TO_SYSV
    movq %rax, %rdi
    call print_string_c
    ABI_SYSV_TO_CUSTOM
    ret

print_hex32:
    ABI_CUSTOM_TO_SYSV
    movq %rax, %rdi
    call print_hex32_c
    ABI_SYSV_TO_CUSTOM
    ret

print_hex64:
    ABI_CUSTOM_TO_SYSV
    movq %rax, %rdi
    call print_hex64_c
    ABI_SYSV_TO_CUSTOM
    ret
