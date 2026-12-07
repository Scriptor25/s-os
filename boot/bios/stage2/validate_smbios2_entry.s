.global validate_smbios2_entry

.section .text, "ax"
.code32

validate_smbios2_entry:
    cld
    pushl %esi
    pushl %edi
    pushl %ebp

    movl %eax, %edi

    cmpl $0x5F4D535F, 0(%edi)
    jne validate_smbios2_entry_invalid

    movzbl 5(%edi), %ecx

    cmpl $0x0000001F, %ecx
    jb validate_smbios2_entry_invalid

    movl %edi, %esi
    xorl %ebx, %ebx

validate_smbios2_entry_checksum:
    movzbl (%esi), %eax
    addb %al, %bl
    incl %esi
    loop validate_smbios2_entry_checksum

    testb %bl, %bl
    jnz validate_smbios2_entry_invalid

    cmpl $0x494D445F, 16(%edi)
    jne validate_smbios2_entry_invalid

    cmpb $0x5F, 20(%edi)
    jne validate_smbios2_entry_invalid

    leal 16(%edi), %esi
    movl $0x0000000F, %ecx
    xorl %ebx, %ebx

validate_smbios2_entry_dmi_checksum:
    movzbl (%esi), %eax
    addb %al, %bl
    incl %esi
    loop validate_smbios2_entry_dmi_checksum

    testb %bl, %bl
    jnz validate_smbios2_entry_invalid

    movl %edi, smbios_entry
    movl $0x00000000, smbios_entry + 4

    xorl %eax, %eax

validate_smbios2_entry_done:    
    popl %ebp
    popl %edi
    popl %esi
    ret

validate_smbios2_entry_invalid:
    movl $0x00000001, %eax
    jmp validate_smbios2_entry_done
