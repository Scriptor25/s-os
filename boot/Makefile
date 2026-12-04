ROOT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/..)

include $(ROOT_DIR)/make/environment.mk
include $(ROOT_DIR)/make/toolchain.mk

override BUILD_DIR := $(BUILD_DIR)/boot

.PHONY: all bios uefi run clean

all: bios uefi

bios:
	$(MAKE) -C bios

uefi:
	$(MAKE) -C uefi

run:
	$(MAKE) -C bios run

clean:
	$(MAKE) -C bios clean
	$(MAKE) -C uefi clean
