.global validate_smbios3_entry

.section .text, "ax"
.code32

validate_smbios3_entry:
    cld
    pushl %esi
    pushl %edi
    pushl %ebp

    movl %eax, %edi

    cmpl $0x334D535F, 0(%edi)
    jne validate_smbios3_entry_invalid

    cmpb $0x5F, 4(%edi)
    jne validate_smbios3_entry_invalid

    movzbl 6(%edi), %ecx

    cmpl $0x0000000018, %ecx
    jb validate_smbios3_entry_invalid

    movl %edi, %esi
    xorl %ebx, %ebx

validate_smbios3_entry_checksum:
    movzbl (%esi), %eax
    addb %al, %bl
    incl %esi
    loop validate_smbios3_entry_checksum

    testb %bl, %bl
    jnz validate_smbios3_entry_invalid

    movl %edi, smbios_entry
    movl $0x00000000, smbios_entry + 4

    xorl %eax, %eax
    
validate_smbios3_entry_done:
    popl %ebp
    popl %edi
    popl %esi
    ret

validate_smbios3_entry_invalid:
    movl $0x00000001, %eax
    jmp validate_smbios3_entry_done
