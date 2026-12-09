# Difference walks

The two incoming bytes are the positive weights and the negative weights. A change in that difference is one cycle. The held frame moves one place. A template edge with the same difference does not move it.

There is no memory macro on this tile. The frame is the hold. UART, SPI, I2C, and the hook are the configurations. The map picks which one. The count picks the hook.

| Map | What one cycle pushes |
| --- | --- |
| 00 | UART. Start, then the byte low place first, then stop. |
| 01 | SPI. The byte, high place first. |
| 10 | I2C. Start, then the byte. |
| 11 | Hook. Count 1 shifts a JTAG place. |

`uio[7:0]` is the byte. `ui[0]` rising is FIRE. `ui[1]` is a change that pushes the next place without a new FIRE. `ui[4:3]` is the map. `ui[7:5]` is the count.

Tile is 1×1. The clocked chip and the collapse-only tile are not this one.
