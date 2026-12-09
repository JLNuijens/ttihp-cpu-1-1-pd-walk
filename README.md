# ONE CPU 1.1 — difference walks

Separate from the collapse-only 1×1 and from the clocked UART tile.

The incoming difference is the cycle. UART, SPI, I2C, and the hook are already the hardware. The map picks which one is pushed. One change of the difference moves the held frame one place. More template edges, with no new difference, leave it there.

No SRAM macro. The frame is the hold. The foundry memory does not fit on this tile, and these walks do not need it.

Tile is 1×1. IHP CMOS5L.

Joshua Luke Nuijens, Axiom 1 Technology, LLC.

## License

Apache-2.0
