.section .text, "ax"
.code16

.global serial_init
.global serial_putchar

# COM1 = 0x3F8

serial_init:
    # Disable UART interrupts
    movb $0x00, %al
    outb %al, $0x3F9

    # Enable divisor latch
    movb $0x80, %al
    outb %al, $0x3FB

    # Divisor = 1 (115200 baud)
    movb $0x01, %al
    outb %al, $0x3F8

    movb $0x00, %al
    outb %al, $0x3F9

    # 8 bits, no parity, 1 stop bit
    movb $0x03, %al
    outb %al, $0x3FB

    # Enable FIFO
    movb $0xC7, %al
    outb %al, $0x3FA

    # Enable DTR, RTS, OUT2
    movb $0x0B, %al
    outb %al, $0x3FC

    ret


# Input: AL = character
serial_putchar:
    pushw %bx
    pushw %dx

    movb %al, %bl

1:
    # Wait until transmitter holding register is empty
    movw $0x3FD, %dx
    inb %dx, %al
    testb $0x20, %al
    jz 1b

    # Transmit character
    movw $0x3F8, %dx
    movb %bl, %al
    outb %al, %dx

    popw %dx
    popw %bx
    ret
