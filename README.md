![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg)

# ONE CPU 1.1 — input difference

Jane Street protocol-emulator ASIC. Tiny Tapeout, IHP CMOS5L, 6×4. Joshua Luke Nuijens, Axiom 1 Technology.

This is the same entry as the clocked tile, timed by the input difference. The tile supply is already there. There is nothing to power on.

A walk is one cycle of the input code. The oscillation, in hertz, is what carries that code. `ui[7:0]` is one side. `uio[7:0]` is the other. The difference is `uio` minus `ui`. One new difference is one walk. If the inputs stay where they are, the walk does not move. The 50 MHz clock is the edge the flip-flops use. It is not the code, and it is not a power switch. `ui[1]` is one of the input bits. Changing it is a walk. It does not turn the chip on.

Tile: [gds-viewer](https://gds-viewer.tinytapeout.com/?pdk=ihp-sg13cmos5l&model=https://jlnuijens.github.io/ttihp-cpu-1-1-pd-walk/tinytapeout.oas)

## What moves it

The walk is the cycle. The pins pick which code that cycle carries.

| Pins | What you set |
| --- | --- |
| `ui[4:3]` | `00` UART 8N1, `01` SPI mode 0, `10` I2C, `11` the other line types |
| `ui[7:5]` | how many walks one bit is held. See the table. |
| `uio[7:0]` | the byte. This is the code in the walk. |
| `ui[2]` | serial in. UART RX, SPI MISO, JTAG TDO. Leave it high when nothing is coming in. |
| `ui[0]` | start. Raise it for one walk. |
| `ui[1]` | part of the difference. A change of this pin is a walk. |

| Bit time `ui[7:5]` | Walks one bit is held | Rate, if each walk is one 50 MHz edge |
| --- | --- | --- |
| `000` | 1, both halves | 100 Mbit/s |
| `001` | 4 | 12.5 Mbit/s |
| `010` | 5 | 10 Mbit/s |
| `011` | 8 | 6.25 Mbit/s |
| `100` | 16 | 3.125 Mbit/s |
| `101` | 33 | about 1.5 Mbit/s |
| `110` | 125 | 400 kbit/s |
| `111` | 434 | 115200 bit/s |

On `11`, those three pins pick the line the walk carries: Manchester, JTAG, SWD, PS/2, USB low-speed, or one CAN bit.

## What comes out

| Pin | What it is |
| --- | --- |
| `uo[0]` | UART TX, or the line output when that protocol is selected |
| `uo[1]` | high while a transfer is running |
| `uo[2]` | high when the fixed word is `0x4F4E4553` |
| `uo[3]` | high when a byte has been received |
| `uo[4]` | SPI MOSI, I2C SCL, or JTAG TDI |
| `uo[5]` | SPI clock, or JTAG TCK |
| `uo[6]` | SPI chip-select, or JTAG TMS |
| `uo[7]` | the second line pin, or part of the result mix |
| `uio[0]` | I2C data or SWD, when that protocol is driving it |

Thirty-two lanes take the same byte. Lane *k* uses byte + *k*. The result is a signature and a weight. Any byte is accepted. The lane does not care which machine the byte came from.

## Memory

This tile does not have SRAM. The other version does: [ttihp-cpu-1-1-uart](https://github.com/JLNuijens/ttihp-cpu-1-1-uart).

That memory needs consistent power. The continuous oscillation on that tile is the supply that keeps a word. This tile does not provide that supply, so the memory is not here.

Because of that, this tile does not do three things the first one does. It does not store a result. It does not read a stored word back onto the pins. It does not use the byte as an address.

If another kind of RAM is available, one that does not need that continuous supply, it can hold the last walk until the next sequence of input code. This tile does not have that RAM either.

The walks they asked for are on this tile: UART 8N1, SPI mode 0, I2C, and on `11` Manchester, JTAG, SWD, PS/2, a USB low-speed bit, and one CAN bit.

## How a transfer runs

1. Set `ui[4:3]` and `ui[7:5]`.
2. Put the byte on `uio`.
3. Raise `ui[0]` for one walk.
4. Change an input to take the next walk. Leave the inputs still and the outputs hold.

Joshua Luke Nuijens, Axiom 1 Technology, LLC.

## License

Apache-2.0
