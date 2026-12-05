ROOT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../..)

include $(ROOT_DIR)/make/environment.mk
include $(ROOT_DIR)/make/toolchain.mk

override BUILD_DIR := $(BUILD_DIR)/boot/bios

STAGE1_DIR := stage1
STAGE2_DIR := stage2

STAGE1_SRC := $(wildcard $(STAGE1_DIR)/*.s)
STAGE1_OBJ := $(patsubst $(STAGE1_DIR)/%.s,$(BUILD_DIR)/stage1/%.o,$(STAGE1_SRC))
STAGE1_ELF := $(BUILD_DIR)/stage1.elf
STAGE1_BIN := $(BUILD_DIR)/stage1.bin

STAGE2_SRC := $(wildcard $(STAGE2_DIR)/*.s)
STAGE2_OBJ := $(patsubst $(STAGE2_DIR)/%.s,$(BUILD_DIR)/stage2/%.o,$(STAGE2_SRC))
STAGE2_ELF := $(BUILD_DIR)/stage2.elf
STAGE2_BIN := $(BUILD_DIR)/stage2.bin

DISK_IMAGE := $(BUILD_DIR)/bios.img

STAGE2_SECTORS := 32

SECTOR_SIZE := 512

ASFLAGS := --32
LDFLAGS := -m elf_i386

.PHONY: all stage1 stage2 image run clean

all: image

stage1: $(STAGE1_BIN)
stage2: $(STAGE2_BIN)
image: $(DISK_IMAGE)

$(BUILD_DIR):
	mkdir -p $@

$(BUILD_DIR)/stage1:
	mkdir -p $@

$(BUILD_DIR)/stage2:
	mkdir -p $@

$(BUILD_DIR)/stage1/%.o: $(STAGE1_DIR)/%.s | $(BUILD_DIR)/stage1
	$(AS) $(ASFLAGS) -o $@ $<

$(STAGE1_ELF): $(STAGE1_OBJ) $(STAGE1_DIR)/linker.ld
	$(LD) $(LDFLAGS) -T $(STAGE1_DIR)/linker.ld -o $@ $(STAGE1_OBJ)

$(STAGE1_BIN): $(STAGE1_ELF)
	$(OBJCOPY) -O binary $< $@
	@test "$$(wc -c < $@)" -eq $(SECTOR_SIZE) || \
		(echo "Error: BIOS boot sector must be exactly $(SECTOR_SIZE) bytes"; rm -f $@; exit 1)

$(BUILD_DIR)/stage2/%.o: $(STAGE2_DIR)/%.s | $(BUILD_DIR)/stage2
	$(AS) $(ASFLAGS) -o $@ $<

$(STAGE2_ELF): $(STAGE2_OBJ) $(STAGE2_DIR)/linker.ld
	$(LD) $(LDFLAGS) -T $(STAGE2_DIR)/linker.ld -o $@ $(STAGE2_OBJ)

$(STAGE2_BIN): $(STAGE2_ELF)
	$(OBJCOPY) -O binary $< $@
	@test "$$(wc -c < $@)" -le $$(( $(STAGE2_SECTORS) * $(SECTOR_SIZE) )) || \
		(echo "Error: Stage 2 exceeds its disk allocation"; rm -f $@; exit 1)

$(DISK_IMAGE): $(STAGE1_BIN) $(STAGE2_BIN)
	dd if=/dev/zero of=$@ bs=$(SECTOR_SIZE) count=$$((1 + $(STAGE2_SECTORS))) status=none
	dd if=$(STAGE1_BIN) of=$@ conv=notrunc status=none
	dd if=$(STAGE2_BIN) of=$@ bs=$(SECTOR_SIZE) seek=1 conv=notrunc status=none

run: $(DISK_IMAGE)
	$(QEMU) -display sdl -monitor stdio -drive format=raw,file=$(DISK_IMAGE)

clean:
	rm -rf $(BUILD_DIR)
