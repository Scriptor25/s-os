#pragma once

#include <stdint.h>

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
   * mask for red channel
   */
  uint32_t red_mask;
  /**
   * mask for green channel
   */
  uint32_t green_mask;
  /**
   * mask for blue channel
   */
  uint32_t blue_mask;

  /**
   * left shift for red channel
   */
  uint8_t red_shift;
  /**
   * left shift for green channel
   */
  uint8_t green_shift;
  /**
   * left shift for blue channel
   */
  uint8_t blue_shift;

  /**
   * framebuffer format
   */
  uint8_t format;
};

struct framebuffer {
  /**
   * pointer to first framebuffer entry struct
   */
  uint64_t entries;
  /**
   * number of framebuffer entry structs
   */
  uint64_t entry_count;
};
