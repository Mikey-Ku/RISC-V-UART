# Project 2

We added a UART to our RISC-V processor from Project 1, so programs running on it can send
and receive characters over a serial line. The UART is a memory-mapped peripheral in
`memory.sv`, and the processor itself is unchanged. We demonstrate it in simulation: the test
bench acts as the serial terminal on the other end of the wire.

## How it works

![Block diagram of the system](images/architecture.svg)

`uart_tx.sv` sends a byte in the 8N1 format (a start bit, 8 data bits least significant bit
first, and a stop bit) at 115,200 baud, which is 104 clock cycles per bit at 12 MHz.
`uart_rx.sv` passes the incoming line through two flip-flops, finds the start bit, samples
each data bit in its middle, and checks the stop bit before marking the byte valid.

`memory.sv` creates one of each and adds two registers next to the LEDs and timers:

| Address | Store | Load |
| --- | --- | --- |
| `0xFFFFFFF0` | Send the lowest byte | Bit 0 = transmitter busy |
| `0xFFFFFFEC` | Clear the valid flag | Bits 7:0 = received byte, bit 8 = valid |

A program reaches them with a negative offset from `x0`, for example `sw a0, -16(x0)` to send
a character. `top.sv` puts the transmitter on pin 11 (`_20a`) and the receiver on pin 10
(`_18a`).

## Programs

`hello.s` prints `Hello, World!!` followed by a carriage return and line feed, toggles the
user LED, waits one second, and repeats. `echo.s` sends back every character it receives.
`make asm p=NAME` assembles a program.

## Testing

`top_tb.sv` runs both programs side by side. It decodes the bytes on each `tx` pin, types
`Hi, RISC-V!` into the echo program's `rx` pin, and checks both strings. `make test` ends
with `ALL TESTS PASSED`, and `make sim` opens the waveform in GTKWave.

![hello.s sending "He", and echo.s receiving and resending "H"](images/wave_uart.svg)

`make build` still fits on the iceBlinkPico (32% of the logic cells) and meets the 12 MHz
clock. `Project2_Report.pdf` is our project report.
