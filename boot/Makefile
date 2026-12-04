include $(ROOT_DIR)/make/environment.mk
include $(ROOT_DIR)/make/toolchain.mk

override BUILD_DIR := $(BUILD_DIR)/boot

.PHONY: all bios uefi clean

all: bios uefi

bios:
	$(MAKE) -C bios

uefi:
	$(MAKE) -C uefi

clean:
	$(MAKE) -C bios clean
	$(MAKE) -C uefi clean
