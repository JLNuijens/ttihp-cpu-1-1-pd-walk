# Difference

Jane Street protocol emulator on a 6×4. Same walks as the clocked entry. Two `512×32` macros, 4 KB.

The cycle is the change in `uio[7:0]` minus `ui[7:0]`. The walk, the 32 bases, and a memory write move on that change. A template edge with no new difference does not move them.

Hook count 0 uses the byte as the address. FIRE stores base 0 and base 1 at that address. The low byte comes back on `uo[7:0]` and stays.

Count selects the hold: 1, 4, 5, 8, 16, 33, 125, 434 incoming cycles.
