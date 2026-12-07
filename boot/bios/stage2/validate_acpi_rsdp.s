.global validate_acpi_rsdp

.section .text, "ax"
.code32

validate_acpi_rsdp:
    cld
    pushl %esi
    pushl %edi
    pushl %ebp
    
    movl %eax, %edi

    cmpl $0x20445352, 0(%edi)
    jne validate_acpi_rsdp_invalid

    cmpl $0x20525450, 4(%edi)
    jne validate_acpi_rsdp_invalid

    movl %edi, %esi
    movl $0x00000014, %ecx
    xorl %ebx, %ebx

validate_acpi_rsdp_checksum20:
    movzbl (%esi), %eax
    addb %al, %bl
    incl %esi
    loop validate_acpi_rsdp_checksum20

    testb %bl, %bl
    jnz validate_acpi_rsdp_invalid

    cmpb $0x02, 15(%edi)
    jb validate_acpi_rsdp_valid

    movl 20(%edi), %ecx

    cmpl $0x00000024, %ecx
    jb validate_acpi_rsdp_invalid

    cmpl $0x00001000, %ecx
    ja validate_acpi_rsdp_invalid

    movl %edi, %esi
    xorl %ebx, %ebx

validate_acpi_rsdp_extended_checksum:
    movzbl (%esi), %eax
    addb %al, %bl
    incl %esi
    loop validate_acpi_rsdp_extended_checksum

    testb %bl, %bl
    jnz validate_acpi_rsdp_invalid

validate_acpi_rsdp_valid:
    movl %edi, acpi_rsdp
    movl $0x00000000, acpi_rsdp + 4

    xorl %eax, %eax

validate_acpi_rsdp_done:
    popl %ebp
    popl %edi
    popl %esi
    ret

validate_acpi_rsdp_invalid:
    movl $0x00000001, %eax
    jmp validate_acpi_rsdp_done
