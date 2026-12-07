#include <stdint.h>

extern void serial_putchar_c(uint32_t value);

void print_string_c(const char *string) {
    while (*string)
        serial_putchar_c((uint8_t)*string++);
}

void print_hex32_c(uint32_t value) {
    for (int shift = 28; shift >= 0; shift -= 4) {
        const uint8_t digit = (uint8_t)((value >> shift) & 0x0F);

        serial_putchar_c(
            digit < 10
                ? (uint32_t)('0' + digit)
                : (uint32_t)('A' + digit - 10)
        );
    }
}

void print_hex64_c(uint64_t value) {
    for (int shift = 60; shift >= 0; shift -= 4) {
        const uint8_t digit = (uint8_t)((value >> shift) & 0x0F);

        serial_putchar_c(
            digit < 10
                ? (uint32_t)('0' + digit)
                : (uint32_t)('A' + digit - 10)
        );
    }
}
