# rv32i_sim - builds the simulator from src/ (.c and .cpp) and inc/ (headers)
#   make           build build/release/rv32i_sim
#   make DEBUG=1   build build/debug/rv32i_sim
#   make TESTS=1   also build isa_tests/ (riscv-tests rv32ui)
#   make clean     delete build/

SRC_DIR := src
INC_DIR := inc

DEBUG ?= 0
TESTS ?= 0

ifeq ($(DEBUG),1)
MODE     := debug
OPTFLAGS := -O0 -g3
else
MODE     := release
OPTFLAGS := -O2
endif

BUILD  := build/$(MODE)
TARGET := $(BUILD)/rv32i_sim

CC       := gcc
CXX      := g++
# -MMD -MP: also write a .d file listing the headers each source includes,
#           so a source is rebuilt when one of its headers changes
CPPFLAGS := -I$(INC_DIR) -MMD -MP
CFLAGS   := -std=c11   -Wall -Wextra $(OPTFLAGS)
CXXFLAGS := -std=c++17 -Wall -Wextra $(OPTFLAGS)

# src/foo.c -> build/foo.o
C_SRCS   := $(wildcard $(SRC_DIR)/*.c)
CXX_SRCS := $(wildcard $(SRC_DIR)/*.cpp)
OBJS     := $(C_SRCS:$(SRC_DIR)/%.c=$(BUILD)/%.o) \
            $(CXX_SRCS:$(SRC_DIR)/%.cpp=$(BUILD)/%.o)

# link with g++ if there is any C++ file, otherwise gcc
LD := $(if $(CXX_SRCS),$(CXX),$(CC))

.PHONY: all clean tests

all: $(TARGET)

ifeq ($(TESTS),1)
all: tests
endif

tests:
	$(MAKE) -C isa_tests

$(TARGET): $(OBJS)
	$(LD) $^ -o $@

$(BUILD)/%.o: $(SRC_DIR)/%.c | $(BUILD)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(BUILD)/%.o: $(SRC_DIR)/%.cpp | $(BUILD)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

$(BUILD):
	mkdir -p $@

clean:
	rm -rf build
	cd isa_tests && rm -rf build

-include $(OBJS:.o=.d)
