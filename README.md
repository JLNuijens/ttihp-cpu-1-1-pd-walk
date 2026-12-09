![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg)

# ONE CPU 1.1 — input difference

Jane Street protocol-emulator ASIC. Tiny Tapeout, IHP CMOS5L, 6×4. Joshua Luke Nuijens, Axiom 1 Technology.

This is the same entry as the clocked tile, timed a different way. The tile supply is already there. There is nothing to power on. The computation starts when the two input bytes are not the same as they were, and the outputs change from that.

Tile: [gds-viewer](https://gds-viewer.tinytapeout.com/?pdk=ihp-sg13cmos5l&model=https://jlnuijens.github.io/ttihp-cpu-1-1-pd-walk/tinytapeout.oas)

## What moves it

`ui[7:0]` is one side. `uio[7:0]` is the other. The difference is `uio` minus `ui`.

One new difference is one step. The selected protocol and the 32 lanes move on that step. If the inputs stay where they are, more clock edges do not move them. The clock is only the edge the flip-flops need. It is not the input, and it is not a power switch.

`ui[1]` is not power. The shuttle already powers the tile, and the tile select is already on.

## What you set

| Pins | Standard name | What you do |
| --- | --- | --- |
| `ui[4:3]` | protocol | `00` UART 8N1, `01` SPI mode 0, `10` I2C, `11` the other line types |
| `ui[7:5]` | bit time | how many input steps one bit is held. See the table. |
| `uio[7:0]` | data | the byte to send |
| `ui[2]` | serial in | UART RX, SPI MISO, JTAG TDO. Leave it high when nothing is coming in. |
| `ui[0]` | start | raise it for one step. That starts the transfer. |
| `ui[1]` | input | part of the difference. Changing it is a step. It does not turn the chip on. |

| Bit time `ui[7:5]` | Steps one bit is held | Rate, if each step is one 50 MHz edge |
| --- | --- | --- |
| `000` | 1, both halves | 100 Mbit/s |
| `001` | 4 | 12.5 Mbit/s |
| `010` | 5 | 10 Mbit/s |
| `011` | 8 | 6.25 Mbit/s |
| `100` | 16 | 3.125 Mbit/s |
| `101` | 33 | about 1.5 Mbit/s |
| `110` | 125 | 400 kbit/s |
| `111` | 434 | 115200 bit/s |

On protocol `11`, the same three pins pick the line type instead of only the bit time: Manchester, JTAG, SWD, PS/2, USB low-speed, or one CAN bit.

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

This design does not have SRAM.

The foundry SRAM needs a supply that stays up the whole time it holds a word. That supply is the continuous oscillation on the preloaded tile, [ttihp-cpu-1-1-uart](https://github.com/JLNuijens/ttihp-cpu-1-1-uart). The memory is on that tile. This tile does not provide that supply, so the memory is not here.

If a memory were available that could be written from the input, it would store the last cycle of the potential difference. The two input bytes change, that difference is the cycle, and the memory would keep that last difference. This tile does not have that memory either.

## How a transfer runs

1. Set the protocol and the bit time.
2. Put the byte on `uio`.
3. Raise `ui[0]` for one change of the inputs.
4. Change any input to take the next step. Leave them still and the outputs hold.

Joshua Luke Nuijens, Axiom 1 Technology, LLC.

## License

Apache-2.0
