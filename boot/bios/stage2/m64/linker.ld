OUTPUT_FORMAT(elf64-x86-64)
OUTPUT_ARCH(i386:x86-64)
ENTRY(long_mode_entry)

SECTIONS
{
    . = __stage2_base;

    .stage2 :
    {
        KEEP(*(.entry))
        *(.text*)
        *(.rodata*)
        *(.data*)
    }

    ASSERT(SIZEOF(.stage2) <= __stage2_size, "Stage 2 / m64 exceeds its allocated space")

    /DISCARD/ :
    {
        *(.comment)
        *(.note*)
        *(.eh_frame*)
    }
}
