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
async def test_competition(dut):
    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await tick(dut, 4)
    dut.rst_n.value = 1
    await tick(dut, 2)

    # UART, count 1 (4 incoming cycles per place). Byte 0x55.
    dut.uio_in.value = 0x55
    dut.ui_in.value = 0b00100000
    await tick(dut, 1)
    held = int(dut.uo_out.value)
    await tick(dut, 8)
    assert int(dut.uo_out.value) == held

    dut.ui_in.value = 0b00100001
    await tick(dut, 1)
    assert (int(dut.uo_out.value) & 1) == 0
    assert ((int(dut.uo_out.value) >> 1) & 1) == 1
    assert ((int(dut.uo_out.value) >> 2) & 1) == 1
    frozen = int(dut.uo_out.value)
    await tick(dut, 8)
    assert int(dut.uo_out.value) == frozen

    ui = 0b00100001
    for _ in range(4):
        ui ^= 0b00000010
        dut.ui_in.value = ui
        await tick(dut, 1)
    assert (int(dut.uo_out.value) & 1) == 1

    # Memory. Map 11, count 0. Byte 0x01 has signature low byte 0x01.
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    await tick(dut, 2)
    dut.uio_in.value = 0x01
    dut.ui_in.value = 0b00011000
    await tick(dut, 1)
    dut.ui_in.value = 0b00011001
    await tick(dut, 1)
    ui = 0b00011001
    for _ in range(3):
        ui ^= 0b00000010
        dut.ui_in.value = ui
        await tick(dut, 1)
    # Empty word folds to 020A0000. The low byte on the pins is 0, and it stays.
    assert int(dut.uo_out.value) == 0x00
    frozen = int(dut.uo_out.value)
    await tick(dut, 8)
    assert int(dut.uo_out.value) == frozen
    sram = getattr(dut.user_project, "u_sram0", None)
    if sram is not None and hasattr(sram, "mem"):
        assert int(sram.mem[1].value) == 0x020A0000
