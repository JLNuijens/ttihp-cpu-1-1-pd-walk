# Input difference

Jane Street protocol emulator. 6×4 tile. The supply is the tile supply. Nothing on this design has to be powered on.

## The step

`ui[7:0]` and `uio[7:0]` are the two sides of the input. Their difference is `uio` minus `ui`. A new difference is one computation step, and the outputs update from it. The tile clock only gives the flip-flops an edge. If the difference does not change, that edge does not produce a new result.

`ui[1]` is one of those input bits. It is not a power pin.

## Protocols

| `ui[4:3]` | What runs |
| --- | --- |
| `00` | UART, 8 data bits, no parity, 1 stop |
| `01` | SPI, mode 0, 8 bits |
| `10` | I2C, start, one byte, ACK, stop |
| `11` | Manchester, JTAG, SWD, PS/2, USB low-speed, or one CAN bit, chosen by `ui[7:5]` |

`ui[7:5]` is the bit time for UART, SPI, and I2C: 1, 4, 5, 8, 16, 33, 125, or 434 input steps. `ui[0]` starts the transfer. `ui[2]` is the serial input. `uio[7:0]` is the byte.

## Memory

This design does not have SRAM.

The foundry SRAM needs a supply that stays up while it holds a word. That supply is the continuous oscillation on the preloaded tile. The memory is there. This tile does not provide that supply.

If another memory could take the input as its write, it would store the last cycle of the potential difference: `uio` minus `ui`, from the step that just changed. This tile does not have that memory.

## Lanes

32 lanes. Lane *k* takes byte + *k* and returns a signature and a weight. A byte from another machine is still that byte. There is no fetch.
