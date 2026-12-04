# x86-64 Boot Handoff Specification

|                      |               |
| -------------------- | ------------- |
| **Status**           | Draft         |
| **Protocol version** | 1.x           |
| **Architecture**     | x86-64        |
| **Byte order**       | Little-endian |

This document defines the x86-64-specific machine state and handoff requirements for bootloaders implementing the S-OS boot protocol.

It supplements the architecture-neutral structures in `protocol/`. It does not redefine their layout.

The contract applies regardless of whether the machine was started through legacy BIOS or UEFI. Firmware-specific setup is the bootloader's responsibility. The kernel receives the same x86-64 environment in either case.

## 1. Scope and terminology

The handoff is a one-way transfer from the bootloader to the kernel.

- **Must** indicates a requirement for a conforming bootloader.
- **Should** indicates a strong recommendation.
- **May** indicates an optional behavior.
- **Physical address** means a system physical address.
- **Virtual address** means an address interpreted through the active paging structures.

Unless a field explicitly says otherwise, an address stored in the protocol is a **physical address**. The kernel entry point and the stack's virtual top are virtual addresses.

The boot protocol does not provide callable BIOS or UEFI services. The bootloader must finish all firmware-dependent work before transferring control.

## 2. Kernel image and loading

### 2.1 Executable format

The x86-64 V1 kernel image is an ELF64 executable with these properties:

| ELF field | Required value |
| --------- | -------------- |
| Class     | ELFCLASS64     |
| Data      | ELFDATA2LSB    |
| Type      | ET_EXEC        |
| Machine   | EM_X86_64      |

The bootloader loads the kernel using its `PT_LOAD` program headers.

For each loaded segment, the corresponding `kernel_segment` describes:

- `physical_address`: physical start address at which the segment is loaded.
- `virtual_address`: virtual start address at which the segment is mapped for execution.
- `size`: the segment's in-memory size, corresponding to ELF `p_memsz`.

The bootloader copies the file-backed bytes and zero-initializes the remainder of the in-memory segment when `p_memsz` exceeds `p_filesz`. The physical range occupied by each segment must be reserved in the memory map as kernel memory.

The `kernel.entry_point` field contains the ELF `e_entry` value. It is a **virtual address**, not a physical load address.

The kernel's load segments must be mapped at their declared virtual addresses before handoff. The entry-point address must be executable and mapped.

### 2.2 Segment flags

The `kernel_segment.flags` field is reserved for protocol-defined segment attributes. Until flag values are assigned in the common protocol specification, a kernel must not rely on any particular bit meaning. The `reserved` field must be zero.

The bootloader must create mappings that permit the kernel entry point to execute. It should respect ELF segment permission flags and avoid writable-and-executable mappings where practical.

## 3. Processor mode and control registers

At handoff, the bootstrap processor (BSP) must be executing in 64-bit mode (IA-32e long mode), in the 64-bit submode.

The following state is required:

| State      | Handoff requirement |
| ---------- | ------------------- |
| `CR0.PE`   | 1                   |
| `CR0.PG`   | 1                   |
| `CR0.EM`   | 0                   |
| `CR0.MP`   | 1                   |
| `CR4.PAE`  | 1                   |
| `CR4.LA57` | 0                   |
| `EFER.LME` | 1                   |
| `EFER.LMA` | 1                   |

Paging must use four-level translation. Five-level paging must be disabled. Virtual addresses must therefore follow the 48-bit canonical-address rules.

The value in `CR3` must reference the active, valid top-level paging structure. The bootloader may use any physical location for the paging structures, provided they remain accessible as required by the mapping contract below.

The bootloader must enable the x87 FPU and SSE state:

- `CR0.EM = 0`
- `CR0.MP = 1`
- `CR4.OSFXSR = 1`
- `CR4.OSXMMEXCPT = 1`

The kernel may read `CR3` to discover the active page-table root. No particular physical address for the root is prescribed.

The bootloader must not require the kernel to preserve or continue using the bootloader's page tables. The kernel may replace them after it has consumed the boot information and established its own mappings.

## 4. Address mapping requirements

### 4.1 Kernel mappings

Every loaded kernel segment must be mapped at the virtual address specified by its `kernel_segment.virtual_address` field. The entry point must be mapped executable.

The physical backing of each segment is described by `kernel_segment.physical_address`.

### 4.2 Boot information mappings

The `RDI` register receives the physical address of the `struct boot` object.

For V1, the bootloader must identity-map the boot information object and every physical-memory object directly referenced by it that the kernel needs to read during initial parsing. This includes, when present:

- Memory-map entries.
- Kernel-segment entries.
- Framebuffer entries.
- Module-entry records.
- The command-line string.
- Module names.

An identity mapping means that a physical address `P` is accessible at virtual address `P` while the handoff mappings are active.

The bootloader must keep these mappings valid until the kernel has had an opportunity to read the corresponding data. The kernel may remove the identity mappings after it has copied or otherwise retained the information it needs.

The kernel must treat protocol address fields as physical addresses, not as C pointers with an implied permanent mapping. In the initial V1 mapping, a physical address can be accessed through its identity-mapped virtual address.

The protocol does not require the entire physical address space to be identity-mapped.

### 4.3 Stack mapping

The stack described by `struct stack` is a contiguous physical allocation
mapped at the supplied virtual address range.

`physical_address` and `virtual_address` both describe the **base** (lowest
address) of the stack allocation. `size` describes its size in bytes.

The stack occupies the following half-open ranges:

- Physical: `[physical_address, physical_address + size)`
- Virtual: `[virtual_address, virtual_address + size)`

The stack grows downward. Its top is the exclusive end of the virtual range:

`stack_top = virtual_address + size`

At handoff, `RSP` must equal `stack_top`.

The bootloader must ensure that the complete virtual range is mapped writable
and backed by the described physical allocation. The physical and virtual
ranges must not overlap any other allocation in a conflicting manner.

The virtual stack top must be 16-byte aligned. Address calculations must not
overflow the 64-bit address space, and the virtual range must be canonical.

The kernel may reclaim the stack allocation after switching to a
kernel-owned stack.

## 5. Segment registers and descriptor tables

The bootloader must leave a valid GDT loaded.

The following selectors are required:

| Register | Selector | Required descriptor |
| -------- | -------- | ------------------- |
| `CS`     | `0x08`   | 64-bit code segment |
| `DS`     | `0x10`   | Flat data segment   |
| `ES`     | `0x10`   | Flat data segment   |
| `SS`     | `0x10`   | Flat data segment   |

The descriptors must have the privilege level and attributes appropriate for kernel execution at ring 0. The code descriptor must have the 64-bit code-segment bit set.

The GDT must remain valid at the instant of handoff. The kernel may replace it after entry.

The FS and GS base MSRs (`IA32_FS_BASE` and `IA32_GS_BASE`) must both be zero. The kernel may establish its own per-CPU or thread-local bases later.

No usable IDT is promised. The kernel must install its own IDT before enabling maskable interrupts or relying on exception handling beyond the processor's unavoidable behavior.

## 6. Flags and interrupt state

At handoff:

- Maskable interrupts must be disabled (`RFLAGS.IF = 0`).
- The direction flag must be clear (`RFLAGS.DF = 0`).
- The bootloader must not leave an interrupt handler or firmware callback that the kernel is expected to use.

The kernel must initialize its interrupt-controller and exception-handling state and install an IDT before enabling interrupts.

The remaining general-purpose flag bits are not an interface and must not be relied upon by the kernel.

## 7. Register-level entry contract

The bootloader transfers control by jumping to `kernel.entry_point`. It must not use a normal `call` instruction to enter the kernel.

| Register    | Value at entry                         |
| ----------- | -------------------------------------- |
| `RIP`       | `kernel.entry_point` (virtual address) |
| `RDI`       | Physical address of `struct boot`      |
| `RSP`       | `stack.virtual_address + stack.size`   |
| `RFLAGS.IF` | 0                                      |
| `RFLAGS.DF` | 0                                      |

All other general-purpose registers are unspecified. The kernel must not depend on their values.

There is no return address on the stack. The kernel entry point is not a normal C function entry point. It should be implemented as an assembly entry stub that establishes any additional kernel invariants before calling C or C++ code.

### 7.1 Calling compiled kernel code

The C/C++ portion of an x86-64 kernel is expected to use the System V AMD64 ABI.

Because the bootloader jumps rather than calls, the initial stack pointer is 16-byte aligned and does not contain a return address. An assembly entry stub can call a C function directly from this state: the `call` instruction pushes an 8-byte return address, giving the called function the System V AMD64 entry alignment (`RSP % 16 == 8`).

The kernel should compile interruptible kernel code with the red zone disabled (for example, GCC's `-mno-red-zone`). The 128-byte user-space red zone is not safe for ordinary kernel code when interrupts or exceptions can use the current stack.

A minimal conceptual entry stub is:

```
    .section .text
    .code64
    .global _start

_start:
    # RDI = physical address of struct boot
    # RSP = 16-byte-aligned virtual stack top
    cld

    # Establish kernel-owned state here.
    # For example: save the boot-info pointer, install an IDT,
    # establish per-CPU state, and prepare the C runtime.

    call kernel_main

1:
    cli
    hlt
    jmp 1b
```

This is illustrative GAS syntax, not a complete entry implementation. In particular, the kernel must preserve the boot-info pointer if later initialization code needs it, and must install its own exception/interrupt infrastructure before enabling interrupts.

## 8. Memory map and allocation ownership

The memory map is a normalized description of physical memory. Firmware-specific memory descriptors must be translated into the common `memory_type` values before handoff.

For x86-64 V1, entries must be sorted by ascending physical base address and must not overlap. The map should describe all physical ranges known to the bootloader. Gaps must not be treated as usable memory.

At minimum, the bootloader must account for:

- Kernel physical segments as `memory_type_kernel`.
- Loaded modules as `memory_type_module`.
- The boot information object, arrays, strings, stack, and page tables as `memory_type_bootloader_reclaimable` while they remain owned by the bootloader.
- Framebuffer storage as `memory_type_framebuffer`.
- Device regions as `memory_type_mmio`, where known.
- Firmware-reserved, ACPI reclaimable, ACPI NVS, and unusable ranges using their corresponding types.

A range must not be marked usable while it is still allocated or required by the bootloader or kernel.

### 8.1 Ownership after handoff

The handoff transfers responsibility for the machine to the kernel. Ownership is interpreted as follows:

| Resource                                | Ownership after handoff                                                   |
| --------------------------------------- | ------------------------------------------------------------------------- |
| Kernel segments                         | Kernel                                                                    |
| Loaded modules                          | Kernel; the kernel may release them when no longer needed                 |
| Boot information and its arrays/strings | Bootloader-reclaimable; kernel may reclaim after consuming them           |
| Boot stack                              | Bootloader-reclaimable; kernel may reclaim after switching stacks         |
| Bootloader-created page tables          | Bootloader-reclaimable; kernel may reclaim after switching address spaces |
| Framebuffer memory                      | Reserved for framebuffer use                                              |
| MMIO                                    | Reserved for the corresponding device                                     |
| ACPI NVS                                | Must remain reserved                                                      |
| ACPI reclaimable data                   | May be reclaimed after the kernel has finished consuming it               |

The kernel must not reclaim a bootloader-reclaimable range until it has stopped using every object stored in that range and no longer depends on the corresponding mappings.

The bootloader must not reclaim or overwrite kernel segments, modules, framebuffer memory, MMIO, ACPI NVS, or any other range that remains reserved by the memory map.

## 9. Firmware tables and framebuffer

The firmware structure contains physical addresses for the ACPI RSDP and SMBIOS entry point. These are physical addresses, not permanent virtual pointers. The kernel is responsible for mapping and validating the tables before use.

The firmware type identifies the firmware path used to boot the machine. The x86-64 handoff itself does not differ between BIOS and UEFI.

Framebuffer entries describe physical framebuffer storage. The framebuffer's `pitch` is measured in bytes. Pixel interpretation follows the format and channel masks in the entry. The kernel must not assume that the framebuffer is present.

The protocol does not grant the kernel access to firmware runtime services. Any future runtime-service interface must be specified separately and must not be inferred from the firmware type field.

## 10. Multiprocessor state

Only the bootstrap processor is guaranteed to enter the kernel through this handoff.

The state of application processors (APs) is unspecified in V1. The kernel must not assume that other processors are initialized, executing a known instruction stream, or available for scheduling. Multiprocessor startup is a separate kernel/platform initialization responsibility unless a future protocol revision defines an AP handoff contract.

## 11. Kernel obligations immediately after entry

A conforming kernel should perform the following before normal operation:

1. Preserve the boot-info pointer from `RDI`.
2. Validate `BOOT_MAGIC`, the protocol version, and `boot.size` before reading optional or version-dependent fields.
3. Validate all counts, entry sizes, address ranges, and arithmetic for overflow before walking arrays.
4. Copy or retain any boot information that must outlive the bootloader-owned memory.
5. Establish kernel-owned page tables and mappings.
6. Switch to a kernel-owned stack.
7. Install a valid GDT/IDT and initialize exception handling.
8. Initialize interrupt controllers and device state before enabling interrupts.
9. Initialize memory management while respecting the memory map and ownership rules.

The bootloader's mappings and descriptor tables are temporary handoff state. The kernel is responsible for establishing its own runtime environment.

## 12. V1 items deliberately not specified

The following are outside this x86-64 V1 contract:

- A callable BIOS or UEFI service interface.
- A required virtual-address layout for the kernel beyond the addresses declared by its ELF image.
- A required physical location for the kernel, stack, boot information, or page tables.
- A required cache policy for every mapping.
- A guaranteed IDT or interrupt-controller configuration.
- AP startup and SMP handoff.
- A kernel segment flag bit assignment until the common protocol defines one.
- A mechanism for returning control to the bootloader.

These items must not be inferred from implementation details of a particular bootloader.
