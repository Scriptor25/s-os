#pragma once

#include <stdint.h>

struct stack {
  /**
   * physical address of stack base
   */
  uint64_t physical_address;
  /**
   * virtual address of stack base
   */
  uint64_t virtual_address;

  /**
   * size, in byte
   */
  uint64_t size;
};
