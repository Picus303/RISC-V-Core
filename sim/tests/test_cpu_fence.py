import cocotb

from sim.tests.common import (
    drive_cycle,
    register_value,
    reset_core_inputs,
    sample_cycle,
    start_clock,
)


@cocotb.test()
async def test_fence_is_legal_ordering_point(dut):
    start_clock(dut)

    reset_core_inputs(dut)

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0

    await drive_cycle(dut)
    dut.reset.value = 0

    # ADDI est execute ; FENCE est maintenant presente a PC=4.
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 4
    assert dut.instruction.value.integer == 0x0330000F
    assert dut.illegal_instruction.value.integer == 0
    assert dut.data_request.value.integer == 0

    # Dans ce cœur sans cache ni reordonnancement, FENCE ne demande aucun
    # cycle supplémentaire et avance simplement jusqu'a PC=8.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 8
    assert dut.stalled.value.integer == 0
    assert dut.data_request.value.integer == 0

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 12
    assert dut.illegal_instruction.value.integer == 1

    await drive_cycle(dut)
    dut.enable.value = 0
    assert await register_value(dut, 1) == 5
    assert await register_value(dut, 2) == 8
