# Stage 2 Bootloader ABI

## General rules

All ordinary functions follow this ABI.

### Arguments

Arguments are passed in registers, in this order:

| Argument | Register |
| -------- | -------- |
| A        | EAX      |
| B        | EBX      |
| C        | ECX      |
| D        | EDX      |

All four registers are caller-saved.

A function may freely modify them.

In 64-bit mode, use the corresponding 64-bit registers:
RAX, RBX, RCX and RDX.

### Return values

Return values use:

- EAX for values up to 32 bits.
- EDX:EAX for 64-bit values.

For functions returning a status code:

- EAX = 0 means success.
- EAX != 0 means failure.

Boolean queries are not status-returning functions.
They return zero or one as documented by the function.

### Register preservation

Every function must preserve every general-purpose register
except the four argument registers.

| Register | Preservation     |
| -------- | ---------------- |
| EAX      | Caller-saved     |
| EBX      | Caller-saved     |
| ECX      | Caller-saved     |
| EDX      | Caller-saved     |
| ESI      | Callee-saved     |
| EDI      | Callee-saved     |
| EBP      | Callee-saved     |
| ESP      | Must be restored |

In 64-bit mode, this also applies to R8-R15:
all must be preserved.

The full available register width must be preserved.

### Segment registers

DS, ES, FS and GS are callee-saved.

CS and SS must not be changed by ordinary functions.

### Flags

Arithmetic flags are caller-saved.

The direction flag must be clear on function entry and return.

Functions must not rely on flags surviving another function call.

### Stack

Every function must restore the stack pointer before returning.

Every temporary stack allocation must be balanced.

The return address must remain untouched.

### BIOS interrupts

BIOS interrupts do not follow this ABI.

Treat BIOS calls as external calls that may clobber registers.
Preserve any state needed after the interrupt.

Restore any callee-saved registers that the BIOS may have modified.

### Non-returning functions

Execution-mode transition functions are not ordinary functions.
They may change machine state and registers and must not return.
