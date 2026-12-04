export ROOT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/..)

export BUILD_DIR := $(ROOT_DIR)/build

export COMMON_CFLAGS :=
export COMMON_ASFLAGS :=
export COMMON_LDFLAGS :=

export BUILD_TYPE ?= debug
