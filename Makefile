CXX_COMPILER ?= clang++
C_COMPILER ?= clang

C_FLAGS_NOL ?= -Wall -Wextra -Werror -O3 -c

AS_COMPILER ?= fasm

LINKER ?= mold

LINK_FLAGS ?= -fuse-ld=mold -nostdlib -O3

DCMAKE_EXPORT_COMPILE_COMMANDS ?= ON

UNAME_S := $(shell uname -s)
UNAME_M := $(shell uname -m)

ifeq ($(UNAME_S),Linux)
OS := linux
else ifeq ($(UNAME_S),Darwin)
OS := macos
else
OS := $(shell printf '%s' "$(UNAME_S)" | tr '[:upper:]' '[:lower:]')
endif

ifeq ($(UNAME_M),x86_64)
ARCH := x86_64
else ifeq ($(UNAME_M),amd64)
ARCH := x86_64
else ifeq ($(UNAME_M),aarch64)
ARCH := arm64
else
ARCH := $(shell printf '%s' "$(UNAME_M)" | tr '[:upper:]' '[:lower:]')
endif

BUILD_ROOT := build/$(OS)/$(ARCH)/$(OPTIMIZATION)
OUTPUT_ROOT := bin/$(OS)/$(ARCH)/$(OPTIMIZATION)

setup:
	mkdir -p $(BUILD_ROOT) $(OUTPUT_ROOT)

build_asm :
	$(AS_COMPILER) ./src/sfsqrt_asm_linux.asm
	$(AS_COMPILER) ./src/sfsqrt_asm_windows.asm
	mv ./src/sfsqrt_asm_linux.o $(OUTPUT_ROOT)sfsqrt_asm_linux.o
	mv ./src/sfsqrt_asm_windows.obj $(OUTPUT_ROOT)sfsqrt_asm_windows.obj

build_c :
	$(C_COMPILER) $(C_FLAGS_NOL) ./src/sfsqrt.h -o $(OUTPUT_ROOT)sfsqrt.o
	ln -sfn $(abspath $(BUILD_ROOT))/compile_commands.json ./compile_commands.json

link : setup build_asm
ifeq ($(OS),linux)
	$(C_COMPILER) $(LINK_FLAGS) -shared $(OUTPUT_ROOT)sfsqrt_asm_linux.o -o $(OUTPUT_ROOT)sfsqrt.so
else ifeq ($(OS),windows)
	$(C_COMPILER) $(LINK_FLAGS) -shared $(OUTPUT_ROOT)sfsqrt_asm_windows.obj -o $(OUTPUT_ROOT)sfsqrt.dll
endif

clean:
	rm -rf build bin compile_commands.json
