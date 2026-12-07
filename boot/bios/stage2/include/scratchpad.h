#pragma once

#include <stdint.h>

#define SCRATCHPAD_ADDRESS 0x7E00

struct scratchpad {
    uint32_t acpi_rsdp;
    uint32_t smbios_entry;

    uint32_t e820_address;
    uint32_t e820_count;

    uint16_t vbe_mode;

    uint8_t framebuffer_bpp;
    uint8_t reserved;

    uint32_t framebuffer_width;
    uint32_t framebuffer_height;
    uint32_t framebuffer_pitch;

    uint64_t framebuffer_address;
    uint64_t framebuffer_size;
} __attribute__((packed));

_Static_assert(sizeof(struct scratchpad) == 48, "invalid scratchpad size");

#define SCRATCHPAD ((volatile struct scratchpad *)SCRATCHPAD_ADDRESS)
