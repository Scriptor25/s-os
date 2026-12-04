#pragma once

#include <stdint.h>

struct module_entry {
  /**
   * physical address
   */
  uint64_t address;
  /**
   * size, in byte
   */
  uint64_t size;

  /**
   * pointer to null-terminated string
   */
  uint64_t name;
  /**
   * additional flags
   */
  uint64_t flags;
};

struct module {
  /**
   * pointer to first module entry struct
   */
  uint64_t entries;
  /**
   * number of module entry structs
   */
  uint64_t entry_count;
};
