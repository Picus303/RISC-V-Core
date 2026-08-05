import cocotb

from sim.tests.common import (
    check_registers,
    drive_cycle,
    run_until_pc,
    start_program,
)

ILLEGAL_PARCEL = 0x8000
ILLEGAL_PARCEL_PC = 0x08
PROGRAM_END_PC = 0x0C
EXCEPTION_ILLEGAL_INSTRUCTION = 2


@cocotb.test()
async def test_illegal_parcel_reports_only_its_own_encoding(dut):
    await start_program(dut)

    # Le programme traverse le gestionnaire de piège avant de s'arrêter.
    await run_until_pc(dut, PROGRAM_END_PC)
    assert dut.illegal_instruction.value.integer == 1

    await drive_cycle(dut)
    dut.enable.value = 0

    await check_registers(dut, {
        10: 7,                              # repris après le gestionnaire
        11: EXCEPTION_ILLEGAL_INSTRUCTION,
        # mtval ne contient que la parcelle fautive : la parcelle suivante,
        # pourtant lue par la fenêtre de fetch, ne lui appartient pas.
        12: ILLEGAL_PARCEL,
        13: ILLEGAL_PARCEL_PC + 2,
    })
