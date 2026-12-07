.global collect_acpi_rsdp

.section .text, "ax"
.code32

collect_acpi_rsdp:
    cld
    pushl %esi
    pushl %edi
    pushl %ebp

    movzwl 0x040E, %eax
    shll $4, %eax

    cmpl $0x00080000, %eax
    jb collect_acpi_rsdp_bios_scan
    
    cmpl $0x000A0000, %eax
    jae collect_acpi_rsdp_bios_scan

    movl %eax, %esi
    leal 1024(%esi), %edi

collect_acpi_rsdp_ebda_loop:
    cmpl %edi, %esi
    jae collect_acpi_rsdp_bios_scan

    movl %esi, %eax
    call validate_acpi_rsdp

    testl %eax, %eax
    jz collect_acpi_rsdp_done

    addl $0x00000010, %esi
    jmp collect_acpi_rsdp_ebda_loop

collect_acpi_rsdp_bios_scan:
    movl $0x000E0000, %esi
    movl $0x00100000, %edi

collect_acpi_rsdp_bios_loop:
    cmpl %edi, %esi
    jae collect_acpi_rsdp_done

    movl %esi, %eax
    call validate_acpi_rsdp

    testl %eax, %eax
    jz collect_acpi_rsdp_done

    addl $0x00000010, %esi
    jmp collect_acpi_rsdp_bios_loop

collect_acpi_rsdp_done:
    popl %ebp
    popl %edi
    popl %esi
    ret
