OUTPUT_FORMAT(elf32-i386)
OUTPUT_ARCH(i386)
ENTRY(_start)

SECTIONS
{
    . = 0x8000;

    .stage2 :
    {
        KEEP(*(.text.entry))
        *(.text*)
        *(.rodata*)
        *(.data*)
    }

    ASSERT(SIZEOF(.stage2) <= 16384, "Stage 2 exceeds its 32-sector allocation")

    /DISCARD/ :
    {
        *(.comment)
        *(.note*)
        *(.eh_frame*)
    }
}
