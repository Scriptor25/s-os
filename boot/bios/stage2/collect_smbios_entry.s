.global collect_smbios_entry

.section .text, "ax"
.code32

collect_smbios_entry:
    cld
    pushl %esi
    pushl %edi
    pushl %ebp

    movl $0x000F0000, %esi
    movl $0x00100000, %edi

collect_smbios_entry_smbios3_loop:
    cmpl %edi, %esi
    jae collect_smbios_entry_smbios2_begin

    movl %esi, %eax
    call validate_smbios3_entry

    testl %eax, %eax
    jz collect_smbios_entry_done

    addl $0x00000010, %esi
    jmp collect_smbios_entry_smbios3_loop

collect_smbios_entry_smbios2_begin:
    movl $0x000F0000, %esi

collect_smbios_entry_smbios2_loop:
    cmpl %edi, %esi
    jae collect_smbios_entry_done

    movl %esi, %eax
    call validate_smbios2_entry

    testl %eax, %eax
    jz collect_smbios_entry_done

    addl $0x00000010, %esi
    jmp collect_smbios_entry_smbios2_loop

collect_smbios_entry_done:    
    popl %ebp
    popl %edi
    popl %esi
    ret
