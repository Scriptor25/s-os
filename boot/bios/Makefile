include $(ROOT_DIR)/make/environment.mk
include $(ROOT_DIR)/make/toolchain.mk

override BUILD_DIR := $(BUILD_DIR)/bios

STAGE1_DIR := stage1

STAGE1_OBJ := $(BUILD_DIR)/stage1.o
STAGE1_ELF := $(BUILD_DIR)/stage1.elf
STAGE1_BIN := $(BUILD_DIR)/stage1.bin

ASFLAGS := --32
LDFLAGS := -m elf_i386

.PHONY: all stage1 clean

all: stage1

stage1: $(STAGE1_BIN)

$(BUILD_DIR):
	mkdir -p $@

$(STAGE1_OBJ): $(STAGE1_DIR)/boot.s | $(BUILD_DIR)
	$(AS) $(ASFLAGS) -o $@ $<

$(STAGE1_ELF): $(STAGE1_OBJ) $(STAGE1_DIR)/linker.ld
	$(LD) $(LDFLAGS) -T $(STAGE1_DIR)/linker.ld -o $@ $(STAGE1_OBJ)

$(STAGE1_BIN): $(STAGE1_ELF)
	$(OBJCOPY) -O binary $< $@
	@test "$$(wc -c < $@)" -eq 512 || \
		(echo "Error: BIOS boot sector must be exactly 512 bytes"; rm -f $@; exit 1)

clean:
	rm -rf $(BUILD_DIR)
