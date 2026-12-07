OUTPUT_FORMAT(elf32-i386)
OUTPUT_ARCH(i386)
ENTRY(real_mode_entry)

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

    ASSERT(SIZEOF(.stage2) <= __stage2_size, "Stage 2 / m16 exceeds its allocated space")

    /DISCARD/ :
    {
        *(.comment)
        *(.note*)
        *(.eh_frame*)
    }
}
