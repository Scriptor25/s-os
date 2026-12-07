.include "layout.inc"

.global long_mode_entry

.section .entry, "ax"
.code64

long_mode_entry:
    call setup_idt
    call load_idt

    movw $0x0010, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl $STAGE2_STACK_TOP, %esp

    call init_cpu

    call collect_firmware

    movl $firmware_acpi_message, %eax
    call print_string_64

    movl $STAGE2_HANDOFF_ACPI_RSDP, %esi
    movq (%rsi), %rax
    call print_hex64_64

    movl $0x0000000D, %eax
    call serial_putchar_64
    movl $0x0000000A, %eax
    call serial_putchar_64

    movl $firmware_smbios_message, %eax
    call print_string_64

    movl $STAGE2_HANDOFF_SMBIOS_ENTRY, %esi
    movq (%rsi), %rax
    call print_hex64_64

    movl $0x0000000D, %eax
    call serial_putchar_64
    movl $0x0000000A, %eax
    call serial_putchar_64

    // TODO: load kernel image
    // TODO: load kernel modules
    // TODO: build boot structure from collected data
    // TODO: handoff execution to kernel

    jmp long_mode_halt

long_mode_halt:
    cli

1:
    hlt
    jmp 1b

.section .rodata

firmware_acpi_message:
    .asciz "firmware: acpi rsdp=0x"

firmware_smbios_message:
    .asciz "firmware: smbios entry=0x"
