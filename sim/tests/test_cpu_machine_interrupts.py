import cocotb

from sim.generated.constants import XLEN
from sim.tests.common import (
    drive_cycle,
    register_value,
    reset_core_inputs,
    sample_cycle,
    start_clock,
)


def interrupt_cause(code):
    return (1 << (XLEN - 1)) | code


async def exercise_interrupt(
    dut, *, software, timer, external, expected_code, expected_pending
):
    reset_core_inputs(dut, software=software, timer=timer, external=external)

    await sample_cycle(dut)
    await drive_cycle(dut)
    dut.reset.value = 0

    # Les demandes restent masquées jusqu'aux écritures de mie puis mstatus.
    for expected_pc in (
        0x04, 0x08, 0x0C, 0x10, 0x14, 0x18, 0x1C, 0x20, 0x24, 0x28
    ):
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc
        if expected_pc != 0x28:
            await drive_cycle(dut)

    # ADDI à 0x28 est préempté et sera repris après MRET.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x40

    for expected_pc in (0x44, 0x48, 0x4C, 0x50, 0x54, 0x58):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc

    await drive_cycle(dut)
    dut.machine_software_interrupt.value = 0
    dut.machine_timer_interrupt.value = 0
    dut.machine_external_interrupt.value = 0
    dut.enable.value = 0

    expected_registers = {
        4: 0,
        5: 0,
        10: 0x28,
        11: interrupt_cause(expected_code),
        12: 0,
        13: 0x1880,
        14: 0x888,
        15: expected_pending,
    }
    for address, expected in expected_registers.items():
        assert await register_value(dut, address) == expected, f"x{address}"

    await drive_cycle(dut)
    dut.enable.value = 1
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x28

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x2C
    await drive_cycle(dut)
    dut.enable.value = 0
    assert await register_value(dut, 4) == 1
    assert await register_value(dut, 5) == 0


@cocotb.test()
async def test_machine_software_interrupt(dut):
    start_clock(dut)
    await exercise_interrupt(
        dut,
        software=1,
        timer=0,
        external=0,
        expected_code=3,
        expected_pending=1 << 3,
    )


@cocotb.test()
async def test_machine_timer_interrupt(dut):
    start_clock(dut)
    await exercise_interrupt(
        dut,
        software=0,
        timer=1,
        external=0,
        expected_code=7,
        expected_pending=1 << 7,
    )


@cocotb.test()
async def test_machine_interrupt_priority(dut):
    start_clock(dut)
    await exercise_interrupt(
        dut,
        software=1,
        timer=1,
        external=1,
        expected_code=11,
        expected_pending=0x888,
    )
