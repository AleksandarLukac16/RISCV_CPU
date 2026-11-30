# rv32i_sim - builds the simulator from src/ (.c and .cpp) and inc/ (headers)
#   make         build ./rv32i_sim
#   make clean   delete build/ and ./rv32i_sim

TARGET  := rv32i_sim
SRC_DIR := src
INC_DIR := inc
BUILD   := build

CC       := gcc
CXX      := g++
# -MMD -MP: also write a .d file listing the headers each source includes,
#           so a source is rebuilt when one of its headers changes
CPPFLAGS := -I$(INC_DIR) -MMD -MP
CFLAGS   := -std=c11   -Wall -Wextra -g
CXXFLAGS := -std=c++17 -Wall -Wextra -g

# src/foo.c -> build/foo.o
C_SRCS   := $(wildcard $(SRC_DIR)/*.c)
CXX_SRCS := $(wildcard $(SRC_DIR)/*.cpp)
OBJS     := $(C_SRCS:$(SRC_DIR)/%.c=$(BUILD)/%.o) \
            $(CXX_SRCS:$(SRC_DIR)/%.cpp=$(BUILD)/%.o)

# link with g++ if there is any C++ file, otherwise gcc
LD := $(if $(CXX_SRCS),$(CXX),$(CC))

.PHONY: all clean

all: $(TARGET)

$(TARGET): $(OBJS)
	$(LD) $^ -o $@

$(BUILD)/%.o: $(SRC_DIR)/%.c | $(BUILD)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(BUILD)/%.o: $(SRC_DIR)/%.cpp | $(BUILD)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

$(BUILD):
	mkdir -p $@

clean:
	rm -rf $(BUILD) $(TARGET)

-include $(OBJS:.o=.d)
