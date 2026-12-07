ROOT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../..)

include $(ROOT_DIR)/make/environment.mk
include $(ROOT_DIR)/make/toolchain.mk

override BUILD_DIR := $(BUILD_DIR)/boot/bios

# STAGE 1

STAGE1_DIR := stage1

STAGE1_SRC := $(wildcard $(STAGE1_DIR)/*.s)
STAGE1_OBJ := $(patsubst $(STAGE1_DIR)/%.s,$(BUILD_DIR)/stage1/%.o,$(STAGE1_SRC))

STAGE1_ELF := $(BUILD_DIR)/stage1.elf
STAGE1_BIN := $(BUILD_DIR)/stage1.bin

# STAGE 2

STAGE2_M16_BASE := 0x8000
STAGE2_M32_BASE := 0x9000
STAGE2_M64_BASE := 0xA000

STAGE2_M16_OFFSET := 0
STAGE2_M32_OFFSET := 4096
STAGE2_M64_OFFSET := 8192

STAGE2_M16_SIZE := 4096
STAGE2_M32_SIZE := 4096
STAGE2_M64_SIZE := 8192

STAGE2_SIZE := 16384

STAGE2_DIR := stage2

STAGE2_M16_S := $(wildcard $(STAGE2_DIR)/m16/*.s)
STAGE2_M16_C := $(wildcard $(STAGE2_DIR)/m16/*.c)

STAGE2_M32_S := $(wildcard $(STAGE2_DIR)/m32/*.s)
STAGE2_M32_C := $(wildcard $(STAGE2_DIR)/m32/*.c)

STAGE2_M64_S := $(wildcard $(STAGE2_DIR)/m64/*.s)
STAGE2_M64_C := $(wildcard $(STAGE2_DIR)/m64/*.c)

STAGE2_M16_OBJ := \
	$(patsubst $(STAGE2_DIR)/m16/%,$(BUILD_DIR)/stage2/m16/%.o,$(STAGE2_M16_S)) \
	$(patsubst $(STAGE2_DIR)/m16/%,$(BUILD_DIR)/stage2/m16/%.o,$(STAGE2_M16_C))

STAGE2_M32_OBJ := \
	$(patsubst $(STAGE2_DIR)/m32/%,$(BUILD_DIR)/stage2/m32/%.o,$(STAGE2_M32_S)) \
	$(patsubst $(STAGE2_DIR)/m32/%,$(BUILD_DIR)/stage2/m32/%.o,$(STAGE2_M32_C))

STAGE2_M64_OBJ := \
	$(patsubst $(STAGE2_DIR)/m64/%,$(BUILD_DIR)/stage2/m64/%.o,$(STAGE2_M64_S)) \
	$(patsubst $(STAGE2_DIR)/m64/%,$(BUILD_DIR)/stage2/m64/%.o,$(STAGE2_M64_C))

STAGE2_M16_ELF := $(BUILD_DIR)/stage2/m16.elf
STAGE2_M32_ELF := $(BUILD_DIR)/stage2/m32.elf
STAGE2_M64_ELF := $(BUILD_DIR)/stage2/m64.elf

STAGE2_M16_BIN := $(BUILD_DIR)/stage2/m16.bin
STAGE2_M32_BIN := $(BUILD_DIR)/stage2/m32.bin
STAGE2_M64_BIN := $(BUILD_DIR)/stage2/m64.bin

STAGE2_BIN := $(BUILD_DIR)/stage2.bin

# IMAGE

DISK_IMAGE := $(BUILD_DIR)/bios.img

STAGE2_SECTORS := 32
SECTOR_SIZE := 512

# FLAGS

ASFLAGS_16 := --32
ASFLAGS_32 := --32
ASFLAGS_64 := --64

CFLAGS := \
	-ffreestanding \
	-fno-builtin \
	-fno-stack-protector \
	-fno-pic \
	-fno-pie \
	-fno-asynchronous-unwind-tables \
	-fno-unwind-tables \
	-fno-ident \
	-Wall \
	-Wextra \
	-O2

CFLAGS_16 := $(CFLAGS) -m16
CFLAGS_32 := $(CFLAGS) -m32
CFLAGS_64 := $(CFLAGS) -m64

LDFLAGS_16 := -m elf_i386
LDFLAGS_32 := -m elf_i386
LDFLAGS_64 := -m elf_x86_64

.PHONY: all stage1 stage2 image run clean

all: image

stage1: $(STAGE1_BIN)
stage2: $(STAGE2_BIN)
image: $(DISK_IMAGE)

$(BUILD_DIR):
	mkdir -p $@

$(BUILD_DIR)/stage1:
	mkdir -p $@

$(BUILD_DIR)/stage2/m16:
	mkdir -p $@

$(BUILD_DIR)/stage2/m32:
	mkdir -p $@

$(BUILD_DIR)/stage2/m64:
	mkdir -p $@

# STAGE 1

$(BUILD_DIR)/stage1/%.o: $(STAGE1_DIR)/%.s | $(BUILD_DIR)/stage1
	$(AS) $(ASFLAGS_16) -o $@ $<

$(STAGE1_ELF): $(STAGE1_OBJ) $(STAGE1_DIR)/linker.ld
	$(LD) $(LDFLAGS_16) -T $(STAGE1_DIR)/linker.ld -o $@ $(STAGE1_OBJ)

$(STAGE1_BIN): $(STAGE1_ELF)
	$(OBJCOPY) -O binary $< $@
	@test "$$(wc -c < $@)" -eq $(SECTOR_SIZE) || \
		(echo "Error: BIOS boot sector must be exactly $(SECTOR_SIZE) bytes"; rm -f $@; exit 1)

# STAGE 2 - M16

$(BUILD_DIR)/stage2/m16/%.s.o: $(STAGE2_DIR)/m16/%.s | $(BUILD_DIR)/stage2/m16
	$(AS) $(ASFLAGS_16) -o $@ $<

$(BUILD_DIR)/stage2/m16/%.c.o: $(STAGE2_DIR)/m16/%.c | $(BUILD_DIR)/stage2/m16
	$(CC) $(CFLAGS_16) -I$(STAGE2_DIR)/include -c -o $@ $<

$(STAGE2_M16_ELF): $(STAGE2_M16_OBJ) $(STAGE2_M32_ELF) $(STAGE2_DIR)/m16/linker.ld
	@PROTECTED_MODE_ENTRY=$$($(NM) -n $(STAGE2_M32_ELF) | \
		awk '$$3 == "protected_mode_entry" { print "0x" $$1; found=1 } END { if (!found) exit 1 }'); \
	test -n "$$PROTECTED_MODE_ENTRY" || \
		(echo "Error: Could not find protected_mode_entry"; exit 1); \
	echo "Linking m16 with protected_mode_entry=$$PROTECTED_MODE_ENTRY"; \
	$(LD) $(LDFLAGS_16) \
		-T $(STAGE2_DIR)/m16/linker.ld \
		--defsym=__stage2_base=$(STAGE2_M16_BASE) \
		--defsym=__stage2_size=$(STAGE2_M16_SIZE) \
		--defsym=protected_mode_entry=$$PROTECTED_MODE_ENTRY \
		-o $@ $(STAGE2_M16_OBJ)

$(STAGE2_M16_BIN): $(STAGE2_M16_ELF)
	$(OBJCOPY) -O binary $< $@
	@test "$$(wc -c < $@)" -le $(STAGE2_M16_SIZE) || \
		(echo "Error: Stage 2 / m16 exceeds its allocated space"; rm -f $@; exit 1)

# STAGE 2 - M32

$(BUILD_DIR)/stage2/m32/%.s.o: $(STAGE2_DIR)/m32/%.s | $(BUILD_DIR)/stage2/m32
	$(AS) $(ASFLAGS_32) -o $@ $<

$(BUILD_DIR)/stage2/m32/%.c.o: $(STAGE2_DIR)/m32/%.c | $(BUILD_DIR)/stage2/m32
	$(CC) $(CFLAGS_32) -I$(STAGE2_DIR)/include -c -o $@ $<

$(STAGE2_M32_ELF): $(STAGE2_M32_OBJ) $(STAGE2_M64_ELF) $(STAGE2_DIR)/m32/linker.ld
	@LONG_MODE_ENTRY=$$($(NM) -n $(STAGE2_M64_ELF) | \
		awk '$$3 == "long_mode_entry" { print "0x" $$1; found=1 } END { if (!found) exit 1 }'); \
	test -n "$$LONG_MODE_ENTRY" || \
		(echo "Error: Could not find long_mode_entry"; exit 1); \
	echo "Linking m32 with long_mode_entry=$$LONG_MODE_ENTRY"; \
	$(LD) $(LDFLAGS_32) \
		-T $(STAGE2_DIR)/m32/linker.ld \
		--defsym=__stage2_base=$(STAGE2_M32_BASE) \
		--defsym=__stage2_size=$(STAGE2_M32_SIZE) \
		--defsym=long_mode_entry=$$LONG_MODE_ENTRY \
		-o $@ $(STAGE2_M32_OBJ)

$(STAGE2_M32_BIN): $(STAGE2_M32_ELF)
	$(OBJCOPY) -O binary $< $@
	@test "$$(wc -c < $@)" -le $(STAGE2_M32_SIZE) || \
		(echo "Error: Stage 2 / m32 exceeds its allocated space"; rm -f $@; exit 1)

# STAGE 2 - M64

$(BUILD_DIR)/stage2/m64/%.s.o: $(STAGE2_DIR)/m64/%.s | $(BUILD_DIR)/stage2/m64
	$(AS) $(ASFLAGS_64) -o $@ $<

$(BUILD_DIR)/stage2/m64/%.c.o: $(STAGE2_DIR)/m64/%.c | $(BUILD_DIR)/stage2/m64
	$(CC) $(CFLAGS_64) -I$(STAGE2_DIR)/include -c -o $@ $<

$(STAGE2_M64_ELF): $(STAGE2_M64_OBJ) $(STAGE2_DIR)/m64/linker.ld
	$(LD) $(LDFLAGS_64) \
		-T $(STAGE2_DIR)/m64/linker.ld \
		--defsym=__stage2_base=$(STAGE2_M64_BASE) \
		--defsym=__stage2_size=$(STAGE2_M64_SIZE) \
		-o $@ $(STAGE2_M64_OBJ)

$(STAGE2_M64_BIN): $(STAGE2_M64_ELF)
	$(OBJCOPY) -O binary $< $@
	@test "$$(wc -c < $@)" -le $(STAGE2_M64_SIZE) || \
		(echo "Error: Stage 2 / m64 exceeds its allocated space"; rm -f $@; exit 1)

# STAGE 2

$(STAGE2_BIN): $(STAGE2_M16_BIN) $(STAGE2_M32_BIN) $(STAGE2_M64_BIN) | $(BUILD_DIR)
	dd if=/dev/zero of=$@ bs=1 count=$(STAGE2_SIZE) status=none
	dd if=$(STAGE2_M16_BIN) of=$@ bs=1 seek=$(STAGE2_M16_OFFSET) conv=notrunc status=none
	dd if=$(STAGE2_M32_BIN) of=$@ bs=1 seek=$(STAGE2_M32_OFFSET) conv=notrunc status=none
	dd if=$(STAGE2_M64_BIN) of=$@ bs=1 seek=$(STAGE2_M64_OFFSET) conv=notrunc status=none

# IMAGE

$(DISK_IMAGE): $(STAGE1_BIN) $(STAGE2_BIN)
	dd if=/dev/zero of=$@ bs=$(SECTOR_SIZE) count=$$((1 + $(STAGE2_SECTORS))) status=none
	dd if=$(STAGE1_BIN) of=$@ conv=notrunc status=none
	dd if=$(STAGE2_BIN) of=$@ bs=$(SECTOR_SIZE) seek=1 conv=notrunc status=none

run: $(DISK_IMAGE)
	$(QEMU) -display sdl -serial stdio -drive format=raw,file=$(DISK_IMAGE)

clean:
	rm -rf $(BUILD_DIR)
