#pragma once

#include <stdint.h>

enum memory_type {
  memory_type_usable,
  memory_type_reserved,
  memory_type_acpi_reclaimable,
  memory_type_acpi_nvs,
  memory_type_bad,
  memory_type_bootloader_reclaimable,
  memory_type_kernel,
  memory_type_modules,
  memory_type_framebuffer,
  memory_type_mmio,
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
   * pointer to first memory entry struct
   */
  uint64_t entries;
  /**
   * number of memory entry structs
   */
  uint64_t entry_count;
};
