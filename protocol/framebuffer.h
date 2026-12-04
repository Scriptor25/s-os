#pragma once

#include <stdint.h>

enum framebuffer_format {
  framebuffer_format_rgb = 0,
  framebuffer_format_bgr = 1,
  framebuffer_format_bitmask = 2,
};

struct framebuffer_entry {
  /**
   * physical address
   */
  uint64_t address;
  /**
   * size, in byte
   */
  uint64_t size;

  /**
   * width, in pixel
   */
  uint32_t width;
  /**
   * height, in pixel
   */
  uint32_t height;
  /**
   * pitch, in byte
   */
  uint32_t pitch;

  /**
   * bitmask for red channel
   */
  uint32_t red_mask;
  /**
   * bitmask for green channel
   */
  uint32_t green_mask;
  /**
   * bitmask for blue channel
   */
  uint32_t blue_mask;

  /**
   * framebuffer format
   */
  uint32_t format;
};

struct framebuffer {
  /**
   * physical address of first framebuffer entry struct
   */
  uint64_t entries;
  /**
   * number of framebuffer entry structs
   */
  uint64_t entry_count;
  /**
   * size of framebuffer entry struct
   */
  uint64_t entry_size;
};
