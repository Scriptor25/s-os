#pragma once

#include <stdint.h>

enum firmware_type {
  firmware_type_bios = 0,
  firmware_type_uefi = 1,
  firmware_type_other = 2,
};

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
   * physical address of acpi rsdp
   */
  uint64_t acpi_rsdp;
  /**
   * physical address of smbios entry
   */
  uint64_t smbios_entry;
};
