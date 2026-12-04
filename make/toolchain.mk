export PREFIX ?= x86_64-elf-

export AS		?= $(PREFIX)as
export LD		?= $(PREFIX)ld
export CC		?= $(PREFIX)gcc
export CXX		?= $(PREFIX)g++
export OBJCOPY	?= $(PREFIX)objcopy
export OBJDUMP	?= $(PREFIX)objdump

export QEMU ?= qemu-system-x86_64
