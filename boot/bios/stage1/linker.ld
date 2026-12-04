OUTPUT_FORMAT(elf32-i386)
OUTPUT_ARCH(i386)
ENTRY(_start)

SECTIONS
{
    . = 0x7C00;

    .boot :
    {
        KEEP(*(.boot))
        *(.text*)
        *(.rodata*)
        *(.data*)

        . = 510;
        SHORT(0xAA55)
    }

    ASSERT(SIZEOF(.boot) == 512, "BIOS boot sector must be exactly 512 bytes")

    /DISCARD/ :
    {
        *(.comment)
        *(.note*)
        *(.eh_frame*)
    }
}
