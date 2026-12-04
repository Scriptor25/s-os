#pragma once

#include <stdint.h>

#include "firmware.h"
#include "framebuffer.h"
#include "kernel.h"
#include "memory.h"
#include "module.h"
#include "stack.h"

#define BOOT_MAGIC 0xFE216005C88E1BE4

struct boot {
  /**
   * magic
   */
  uint64_t magic;

  /**
   * version major
   */
  uint16_t version_major;
  /**
   * version minor
   */
  uint16_t version_minor;

  /**
   * size, in byte
   */
  uint32_t size;
  /**
   * additional flags
   */
  uint64_t flags;

  struct firmware firmware;
  struct framebuffer framebuffer;
  struct kernel kernel;
  struct memory memory;
  struct module module;
  struct stack stack;

  /**
   * physical pointer to null-terminated command line string
   */
  uint64_t command_line;
};
