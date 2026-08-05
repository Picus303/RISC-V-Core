import cocotb

from sim.generated.constants import XLEN
from sim.tests.common import (
    drive_cycle,
    register_value,
    reset_core_inputs,
    run_until_pc,
    sample_cycle,
    start_clock,
)

DIVISION_PC = 32
NEXT_INSTRUCTION_PC = 36
HANDLER_PC = 0x40

MACHINE_TIMER_INTERRUPT_CAUSE = (1 << (XLEN - 1)) | 7

# Nombre de cycles laissés à la division avant de lever la demande, pour être
# certain qu'elle est déjà engagée.
CYCLES_BEFORE_INTERRUPT = 5


@cocotb.test()
async def test_interrupt_preempts_a_division_in_flight(dut):
    start_clock(dut)
    reset_core_inputs(dut)

    await sample_cycle(dut)
    await drive_cycle(dut)
    dut.reset.value = 0

    await run_until_pc(dut, DIVISION_PC)
    assert dut.stalled.value.integer == 1

    # La division est engagée depuis plusieurs cycles quand la demande arrive.
    for _ in range(CYCLES_BEFORE_INTERRUPT):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == DIVISION_PC
        assert dut.stalled.value.integer == 1

    await drive_cycle(dut)
    dut.machine_timer_interrupt.value = 1

    # La demande ne peut pas interrompre le calcul en cours : le cœur reste
    # gelé jusqu'à ce que l'unité ait fini.
    for _ in range(2 * XLEN):
        await sample_cycle(dut)
        if not dut.stalled.value.integer:
            break
        assert dut.pc_address.value.integer == DIVISION_PC
        await drive_cycle(dut)
    else:
        raise AssertionError("la division ne se termine pas")

    # Le piège est pris à la place du retrait : l'instruction n'a rien écrit.
    assert dut.pc_address.value.integer == DIVISION_PC
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == HANDLER_PC

    await drive_cycle(dut)
    assert await register_value(dut, 8) == 0

    await run_until_pc(dut, DIVISION_PC)
    await drive_cycle(dut)

    # mepc désigne bien la division, qui va donc être rejouée entièrement.
    assert await register_value(dut, 10) == DIVISION_PC
    assert await register_value(dut, 11) == MACHINE_TIMER_INTERRUPT_CAUSE
    assert await register_value(dut, 12) == 1

    await run_until_pc(dut, NEXT_INSTRUCTION_PC)
    await drive_cycle(dut)
    dut.enable.value = 0

    # -20 / 3 tronqué vers zéro, calculé au second passage.
    assert await register_value(dut, 8) == 0xFFFFFFFA
