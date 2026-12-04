ROOT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../..)

include $(ROOT_DIR)/make/environment.mk
include $(ROOT_DIR)/make/toolchain.mk

override BUILD_DIR := $(BUILD_DIR)/boot/uefi

.PHONY: all clean

all:

clean:
	rm -rf $(BUILD_DIR)
