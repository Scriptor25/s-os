#pragma once

#include <stdint.h>

struct kernel_segment {
  /**
   * physical address
   */
  uint64_t physical_address;
  /**
   * virtual address
   */
  uint64_t virtual_address;

  /**
   * size, in byte
   */
  uint64_t size;

  /**
   * additional flags
   */
  uint32_t flags;
  /**
   * reserved
   */
  uint32_t reserved;
};

struct kernel {
  /**
   * physical entry point address
   */
  uint64_t entry_point;

  /**
   * pointer to first kernel segment struct
   */
  uint64_t segments;
  /**
   * number of kernel segment structs
   */
  uint64_t segment_count;
};
