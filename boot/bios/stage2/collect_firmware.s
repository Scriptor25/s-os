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

    movl $0x00000000, acpi_rsdp
    movl $0x00000000, acpi_rsdp + 4
    movl $0x00000000, smbios_entry
    movl $0x00000000, smbios_entry + 4

    call collect_acpi_rsdp
    call collect_smbios_entry

    xorl %eax, %eax

    popl %ebp
    popl %edi
    popl %esi
    ret

.section .data

.balign 8
acpi_rsdp:
    .quad 0

.balign 8
smbios_entry:
    .quad 0
