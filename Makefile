ROOT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))

include $(ROOT_DIR)/make/environment.mk
include $(ROOT_DIR)/make/toolchain.mk

.PHONY: all boot kernel run clean

all: boot kernel

boot:
	$(MAKE) -C boot

kernel:
	$(MAKE) -C kernel

run:
	$(MAKE) -C boot run

clean:
	$(MAKE) -C boot clean
	$(MAKE) -C kernel clean
