CROSS   := riscv64-unknown-elf-
CC      := $(CROSS)gcc
OBJCOPY := $(CROSS)objcopy

LD_SCRIPT := liker_script.ld
ENV_DIR   := env
RVTESTS   := ../../riscv-tests
SRC_DIR   := $(RVTESTS)/isa/rv32ui
MACRO_DIR := $(RVTESTS)/isa/macros/scalar
BUILD     := build

SKIP     := fence_i ma_data
RV_TESTS := $(filter-out $(SKIP),$(basename $(notdir $(wildcard $(SRC_DIR)/*.S))))

ARCH   := -march=rv32i -mabi=ilp32
CFLAGS := $(ARCH) -nostdlib -nostartfiles -T $(LD_SCRIPT) -I$(ENV_DIR) -I$(MACRO_DIR)

ELFS := $(RV_TESTS:%=$(BUILD)/%.elf)
HEXS := $(RV_TESTS:%=$(BUILD)/%.hex)

.PHONY: all clean

all: $(ELFS) $(HEXS)

$(BUILD)/%.elf: $(SRC_DIR)/%.S $(ENV_DIR)/riscv_test.h $(LD_SCRIPT) | $(BUILD)
	$(CC) $(CFLAGS) $< -o $@

$(BUILD)/%.hex: $(BUILD)/%.elf
	$(OBJCOPY) -O binary $< $(@:.hex=.bin)
	hexdump -v -e '1/4 "%08x\n"' $(@:.hex=.bin) > $@
	rm $(@:.hex=.bin)

$(BUILD):
	mkdir -p $@

clean:
	rm -rf $(BUILD)
