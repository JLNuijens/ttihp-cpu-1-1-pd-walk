# SPDX-FileCopyrightText: © 2026 Axiom 1 Technology, LLC
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


async def tick(dut, n=1):
    for _ in range(n):
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")


@cocotb.test()
async def test_walks(dut):
    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await tick(dut, 4)
    dut.rst_n.value = 1
    await tick(dut, 2)

    # Clock alone does not push.
    held = int(dut.uo_out.value)
    await tick(dut, 8)
    assert int(dut.uo_out.value) == held

    # UART 0x55. Start, then the byte, low place first, then stop.
    dut.uio_in.value = 0x55
    await tick(dut, 1)
    dut.ui_in.value = 0b00000001
    await tick(dut, 1)
    bits = [int(dut.uo_out.value) & 1]
    ui = 0b00000001
    for _ in range(9):
        ui ^= 0b00000010
        dut.ui_in.value = ui
        await tick(dut, 1)
        bits.append(int(dut.uo_out.value) & 1)
    assert bits == [0, 1, 0, 1, 0, 1, 0, 1, 0, 1], bits
    frozen = int(dut.uo_out.value)
    await tick(dut, 6)
    assert int(dut.uo_out.value) == frozen

    # Release, then SPI 0xA5, high place first.
    dut.ui_in.value = 0
    await tick(dut, 1)
    dut.uio_in.value = 0xA5
    await tick(dut, 1)
    dut.ui_in.value = 0b00001001
    await tick(dut, 1)
    spi = [(int(dut.uo_out.value) & 1)]
    ui = 0b00001001
    for _ in range(7):
        ui ^= 0b00000010
        dut.ui_in.value = ui
        await tick(dut, 1)
        spi.append(int(dut.uo_out.value) & 1)
    got = 0
    for b in spi:
        got = (got << 1) | b
    assert got == 0xA5, hex(got)

    # I2C 0x50. Start, then the byte.
    dut.ui_in.value = 0
    await tick(dut, 1)
    dut.uio_in.value = 0x50
    await tick(dut, 1)
    dut.ui_in.value = 0b00010001
    await tick(dut, 1)
    assert (int(dut.uo_out.value) >> 7) & 1 == 0
    i2c = []
    ui = 0b00010001
    for i in range(8):
        ui ^= 0b00000010
        dut.ui_in.value = ui
        await tick(dut, 1)
        i2c.append((int(dut.uo_out.value) >> 7) & 1)
    word = 0
    for b in i2c:
        word = (word << 1) | b
    assert word == 0x50, hex(word)

    # Hook. Count 1, map 11. First two places of 0x81.
    dut.ui_in.value = 0
    await tick(dut, 1)
    dut.uio_in.value = 0x81
    await tick(dut, 1)
    dut.ui_in.value = 0b00111001
    await tick(dut, 1)
    assert ((int(dut.uo_out.value) >> 4) & 1) == 1
    dut.ui_in.value = 0b00111011
    await tick(dut, 1)
    assert ((int(dut.uo_out.value) >> 4) & 1) == 0
    frozen = int(dut.uo_out.value)
    await tick(dut, 5)
    assert int(dut.uo_out.value) == frozen

    dut.ena.value = 0
    await tick(dut, 1)
    assert int(dut.uo_out.value) == 0
