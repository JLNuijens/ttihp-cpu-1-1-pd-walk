# Input difference

Jane Street protocol emulator. 6×4 tile. The supply is the tile supply, 1.2 V. Nothing on this design has to be powered on. That rail does not run the cycle.

The signal carries the code. The cycle is one pass of that code.

## The cycle

`ui[7:0]` and `uio[7:0]` are the two sides. Their difference is `uio` minus `ui`. A new difference is one pass, and the outputs update from it. The 50 MHz clock is only the edge. If the difference does not change, that edge does not carry a new pass of the code.

`ui[1]` is one of those input bits. It is not a power pin.

## What the cycle carries

| `ui[4:3]` | Code in the cycle |
| --- | --- |
| `00` | UART, 8 data bits, no parity, 1 stop |
| `01` | SPI, mode 0, 8 bits |
| `10` | I2C, start, one byte, ACK, stop |
| `11` | Manchester, JTAG, SWD, PS/2, USB low-speed, or one CAN bit, chosen by `ui[7:5]` |

`ui[7:5]` is how many passes one bit is held: 1, 4, 5, 8, 16, 33, 125, or 434. `ui[0]` starts it. `ui[2]` is the serial input. `uio[7:0]` is the byte, the code in that pass.

## Memory

This tile does not have SRAM. The other version does. That memory needs consistent power, and the continuous oscillation on that tile is the supply.

This tile does not store a result, does not read a stored word back, and does not use the byte as an address.

If another kind of RAM is available, it can hold the last pass until the next sequence of input code. This tile does not have that RAM.

## Lanes

32 lanes. Lane *k* takes byte + *k* and returns a signature and a weight. A byte from another machine is still that byte. There is no fetch.
