#pragma once

#include <stdint.h>

struct firmware {
  /**
   * firmware type
   */
  uint32_t type;
  /**
   * additional flags
   */
  uint32_t flags;

  /**
   * acpi rsdp pointer
   */
  uint64_t acpi_rsdp;
  /**
   * smbios entry pointer
   */
  uint64_t smbios_entry;
};
