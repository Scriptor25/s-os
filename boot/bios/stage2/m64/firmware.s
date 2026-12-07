.include "abi.inc"

.global collect_firmware

.section .text, "ax"
.code64

collect_firmware:
    ABI_CUSTOM_TO_SYSV
    call collect_firmware_c
    ABI_SYSV_TO_CUSTOM
    ret
