CROSS   := riscv64-unknown-elf-
CC      := $(CROSS)gcc
OBJCOPY := $(CROSS)objcopy

LD_SCRIPT := liker_script.ld
SRC_DIR   := src
BUILD     := build

ARCH   := -march=rv32i -mabi=ilp32
CFLAGS := $(ARCH) -nostdlib -nostartfiles -T $(LD_SCRIPT)

SRCS := $(wildcard $(SRC_DIR)/*.S)
ELFS := $(SRCS:$(SRC_DIR)/%.S=$(BUILD)/%.elf)
BINS := $(SRCS:$(SRC_DIR)/%.S=$(BUILD)/%.bin)

.PHONY: all clean

all: $(ELFS) $(BINS)

$(BUILD)/%.elf: $(SRC_DIR)/%.S $(LD_SCRIPT) | $(BUILD)
	$(CC) $(CFLAGS) $< -o $@

$(BUILD)/%.bin: $(BUILD)/%.elf
	$(OBJCOPY) -O binary $< $@

$(BUILD):
	mkdir -p $@

clean:
	rm -rf $(BUILD)
