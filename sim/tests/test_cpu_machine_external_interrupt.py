import cocotb

from sim.generated.constants import DATA_MEMORY_LATENCY, XLEN
from sim.tests.common import (
    drive_cycle,
    register_value,
    reset_core_inputs,
    sample_cycle,
    start_clock,
)


MACHINE_EXTERNAL_INTERRUPT_CAUSE = (1 << (XLEN - 1)) | 11


async def reset_core(dut, *, interrupt):
    reset_core_inputs(dut, external=interrupt)

    await sample_cycle(dut)
    await drive_cycle(dut)
    dut.reset.value = 0


async def reach_first_interruptible_instruction(dut):
    # MEIP peut déjà être levé, mais MEIE puis mstatus.MIE doivent tous deux
    # être activés avant que l'interruption soit prise.
    for expected_pc in (
        0x04, 0x08, 0x0C, 0x10, 0x14, 0x18, 0x1C, 0x20, 0x24
    ):
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc
        if expected_pc != 0x24:
            await drive_cycle(dut)


async def handle_external_interrupt(dut, *, mepc):
    assert dut.pc_address.value.integer == 0x40

    for expected_pc in (0x44, 0x48, 0x4C, 0x50, 0x54, 0x58):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc

    # À ce point le handler a lu mip alors que MEIP était encore levé.
    await drive_cycle(dut)
    dut.machine_external_interrupt.value = 0
    dut.enable.value = 0

    expected_registers = {
        10: mepc,
        11: MACHINE_EXTERNAL_INTERRUPT_CAUSE,
        12: 0,
        13: 0x1880,  # MIE=0 et MPIE=1 dans le handler
        14: 1 << 11,  # mie.MEIE
        15: 1 << 11,  # mip.MEIP observé avant l'acquittement externe
    }
    for address, expected in expected_registers.items():
        assert await register_value(dut, address) == expected, f"x{address}"

    # Les lectures de debug ont traversé un front avec enable=0. Réactive le
    # cœur au front descendant suivant, puis exécute MRET.
    await drive_cycle(dut)
    dut.enable.value = 1
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == mepc


@cocotb.test()
async def test_machine_external_interrupt_masking_and_mret(dut):
    start_clock(dut)
    await reset_core(dut, interrupt=1)
    await reach_first_interruptible_instruction(dut)

    # L'interruption préempte ADDI à 0x24 : elle ne doit pas modifier x4.
    await drive_cycle(dut)
    dut.enable.value = 0
    assert await register_value(dut, 4) == 0
    dut.enable.value = 1
    await sample_cycle(dut)
    await handle_external_interrupt(dut, mepc=0x24)

    # Après acquittement et MRET, l'instruction interrompue s'exécute une fois.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x28
    await drive_cycle(dut)
    dut.enable.value = 0
    assert await register_value(dut, 4) == 1


@cocotb.test()
async def test_interrupt_waits_for_in_flight_store(dut):
    start_clock(dut)
    await reset_core(dut, interrupt=0)
    await reach_first_interruptible_instruction(dut)

    # Exécute ADDI à 0x24, puis laisse la RAM accepter SW à 0x28.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x28
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x28
    assert dut.data_ready.value.integer == 0

    # L'interruption arrive une fois la transaction en vol. request doit rester
    # levé jusqu'à ready et le store doit atteindre sa frontière de fin.
    await drive_cycle(dut)
    dut.machine_external_interrupt.value = 1
    for _ in range(DATA_MEMORY_LATENCY - 1):
        await sample_cycle(dut)
        assert dut.data_request.value.integer == 1
        assert dut.data_ready.value.integer == 0
        await drive_cycle(dut)

    await sample_cycle(dut)
    assert dut.data_request.value.integer == 1
    assert dut.data_ready.value.integer == 1
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x2C

    # L'instruction suivante est alors préemptée ; mepc pointe donc sur 0x2c,
    # et non sur le store déjà terminé à 0x28.
    await drive_cycle(dut)
    await sample_cycle(dut)
    await handle_external_interrupt(dut, mepc=0x2C)

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x30
    await drive_cycle(dut)
    dut.enable.value = 0
    x4 = await register_value(dut, 4)
    x5 = await register_value(dut, 5)
    assert x4 == 1, f"x4={x4:#x}"
    assert x5 == 1, f"x5={x5:#x}"
