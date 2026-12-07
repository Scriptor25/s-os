.include "layout.inc"

.global collect_firmware
.global acpi_rsdp
.global smbios_entry

.section .text, "ax"
.code32

collect_firmware:
    cld
    pushl %esi
    pushl %edi
    pushl %ebp

    xorl %edi, %edi
    movl %edi, acpi_rsdp
    movl %edi, smbios_entry

    call collect_acpi_rsdp
    call collect_smbios_entry

    movl acpi_rsdp, %edi
    movl %edi, STAGE2_HANDOFF_ACPI_RSDP
    movl $0x00000000, STAGE2_HANDOFF_ACPI_RSDP + 4
    movl smbios_entry, %edi
    movl %edi, STAGE2_HANDOFF_SMBIOS_ENTRY
    movl $0x00000000, STAGE2_HANDOFF_SMBIOS_ENTRY + 4

    xorl %eax, %eax

    popl %ebp
    popl %edi
    popl %esi
    ret

.section .data

acpi_rsdp:
    .long 0
smbios_entry:
    .long 0
