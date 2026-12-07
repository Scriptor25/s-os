#include <stddef.h>
#include <stdint.h>

#define HANDOFF_ACPI_RSDP       UINT64_C(0x00007E08)
#define HANDOFF_SMBIOS_ENTRY    UINT64_C(0x00007E10)

#define EBDA_POINTER_ADDRESS    UINT32_C(0x0000040E)
#define EBDA_MIN_ADDRESS        UINT32_C(0x00080000)
#define EBDA_MAX_ADDRESS        UINT32_C(0x000A0000)
#define EBDA_SCAN_SIZE          UINT32_C(1024)

#define BIOS_SCAN_BEGIN         UINT32_C(0x000E0000)
#define BIOS_SCAN_END           UINT32_C(0x00100000)

#define SMBIOS_SCAN_BEGIN       UINT32_C(0x000F0000)
#define SMBIOS_SCAN_END         UINT32_C(0x00100000)

#define ACPI_RSDP_V1_SIZE       UINT32_C(20)
#define ACPI_RSDP_MIN_SIZE      UINT32_C(36)
#define ACPI_RSDP_MAX_SIZE      UINT32_C(4096)

static __attribute__((noinline)) volatile const uint8_t *physical_bytes(uint32_t address) {
  return (volatile const uint8_t *)(uintptr_t)address;
}

static uint8_t read_u8(uint32_t address) {
    return *physical_bytes(address);
}

static uint16_t read_u16(uint32_t address) {
  const volatile uint8_t *p = physical_bytes(address);

  return (uint16_t)p[0] | ((uint16_t)p[1] << 8);
}

static uint32_t read_u32(uint32_t address) {
  const volatile uint8_t *p = physical_bytes(address);

  return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static int signature_matches(uint32_t address, const char *signature, size_t length) {
  const volatile uint8_t *p = physical_bytes(address);

  for (size_t i = 0; i < length; ++i)
    if (p[i] != (uint8_t)signature[i])
      return 0;

  return 1;
}

static int checksum_is_zero(uint32_t address, uint32_t length) {
  const volatile uint8_t *p = physical_bytes(address);

  uint8_t sum = 0;
  for (uint32_t i = 0; i < length; ++i)
    sum = (uint8_t)(sum + p[i]);

  return sum == 0;
}

static int validate_acpi_rsdp(uint32_t address) {
  if (!signature_matches(address, "RSD PTR ", 8))
    return 0;

  if (!checksum_is_zero(address, ACPI_RSDP_V1_SIZE))
    return 0;

  if (read_u8(address + 15) < 2)
    return 1;

  const uint32_t length = read_u32(address + 20);
  if (length < ACPI_RSDP_MIN_SIZE || length > ACPI_RSDP_MAX_SIZE)
    return 0;

  return checksum_is_zero(address, length);
}

static uint32_t scan_acpi_rsdp(uint32_t begin, uint32_t end) {
  for (uint32_t address = begin; address <= end - ACPI_RSDP_V1_SIZE; address += 16)
    if (validate_acpi_rsdp(address))
      return address;

  return 0;
}

static uint32_t find_acpi_rsdp(void) {
  const uint32_t ebda = (uint32_t)read_u16(EBDA_POINTER_ADDRESS) << 4;

  if (ebda >= EBDA_MIN_ADDRESS && ebda < EBDA_MAX_ADDRESS) {
    uint32_t end = ebda + EBDA_SCAN_SIZE;
    if (end > EBDA_MAX_ADDRESS)
      end = EBDA_MAX_ADDRESS;

    const uint32_t address = scan_acpi_rsdp(ebda, end);
    if (address != 0)
      return address;
  }

  return scan_acpi_rsdp(BIOS_SCAN_BEGIN, BIOS_SCAN_END);
}

static int validate_smbios3_entry(uint32_t address) {
  if (!signature_matches(address, "_SM3_", 5))
    return 0;

  const uint32_t length = read_u8(address + 6);
  if (length < 0x18)
    return 0;

  return checksum_is_zero(address, length);
}

static int validate_smbios2_entry(uint32_t address) {
  if (!signature_matches(address, "_SM_", 4))
    return 0;

  const uint32_t length = read_u8(address + 5);
  if (length < 0x1F)
    return 0;

  if (!checksum_is_zero(address, length))
    return 0;

  if (!signature_matches(address + 16, "_DMI_", 5))
    return 0;

  return checksum_is_zero(address + 16, 0x0F);
}

static uint32_t find_smbios_entry(void) {
  for (uint32_t address = SMBIOS_SCAN_BEGIN; address <= SMBIOS_SCAN_END - 16; address += 16)
    if (validate_smbios3_entry(address))
      return address;

  for (uint32_t address = SMBIOS_SCAN_BEGIN; address <= SMBIOS_SCAN_END - 16; address += 16)
    if (validate_smbios2_entry(address))
      return address;

  return 0;
}

uint32_t collect_firmware_c(void) {
  const uint64_t acpi_rsdp = (uint64_t)find_acpi_rsdp();
  const uint64_t smbios_entry = (uint64_t)find_smbios_entry();

  *(volatile uint64_t *)(uintptr_t)HANDOFF_ACPI_RSDP = acpi_rsdp;
  *(volatile uint64_t *)(uintptr_t)HANDOFF_SMBIOS_ENTRY = smbios_entry;

  return 0;
}
