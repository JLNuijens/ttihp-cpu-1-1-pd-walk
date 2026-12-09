# ONE CPU 1.1 — difference

Jane Street protocol-emulator ASIC. Tiny Tapeout, IHP CMOS5L, 6×4. This is the difference-timed version of the same entry. The clocked tile is a separate design.

Thirty-two bases. Same FIRE. Same pads. UART, SPI, I2C, and the hook: JTAG, SWD, PS/2, Manchester, USB low-speed, and a CAN bit. Two `512×32` SRAM macros. 4 KB. The address is the byte on the bidirectional pins. FIRE stores the result. It stays until that address is written again.

The incoming difference is the cycle. `uio[7:0]` minus `ui[7:0]`. One change pushes every held place one step. Further template edges, with the same difference, leave the walk, the bases, and the stored word where they are. The template clock is still on the tile, because the foundry memory and the flip-flops take an edge. It does not push by itself.

Count is how many incoming cycles a place is held. Count 0 is both halves of one cycle, 100 Mbit/s on the wire when the difference is changing that fast. Count 7 is 434 incoming cycles, 115200.

| Pad | What it is |
| --- | --- |
| `ui[0]` | FIRE |
| `ui[1]` | HOT |
| `ui[2]` | the line in |
| `ui[4:3]` | UART, SPI, I2C, hook |
| `ui[7:5]` | the count |
| `uio[7:0]` | the byte, or the address on hook count 0 |
| `uo[0]` | TX |
| `uo[1]` | busy |
| `uo[2]` | ONES |
| `uo[3]` | got |
| `uo[7:4]` | SPI, I2C, the hook, or the face |

Joshua Luke Nuijens, Axiom 1 Technology, LLC.

## License

Apache-2.0
