#pragma once

#include <stdint.h>

enum memory_type {
  memory_type_usable = 0,
  memory_type_reserved = 1,
  memory_type_acpi_reclaimable = 2,
  memory_type_acpi_nvs = 3,
  memory_type_bad = 4,
  memory_type_bootloader_reclaimable = 5,
  memory_type_kernel = 6,
  memory_type_modules = 7,
  memory_type_framebuffer = 8,
  memory_type_mmio = 9,
};

struct memory_entry {
  /**
   * physical address
   */
  uint64_t base;
  /**
   * length in byte
   */
  uint64_t length;

  /**
   * memory type
   */
  uint32_t type;
  /**
   * additional flags
   */
  uint32_t flags;
};

struct memory {
  /**
   * physical address of first memory entry struct
   */
  uint64_t entries;
  /**
   * number of memory entry structs
   */
  uint64_t entry_count;
  /**
   * size of memory entry struct
   */
  uint64_t entry_size;
};
