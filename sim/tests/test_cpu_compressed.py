import cocotb

from sim.tests.common import (
    check_registers,
    drive_cycle,
    run_until_illegal_instruction,
    sample_cycle,
    start_program,
)

STRADDLING_INSTRUCTION_PC = 0x02
INSTRUCTION_AFTER_STRADDLE_PC = 0x06


@cocotb.test()
async def test_mixed_widths_execute_and_advance_correctly(dut):
    await start_program(dut)

    # La première instruction fait deux octets : le PC avance d'autant.
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == STRADDLING_INSTRUCTION_PC

    # Celle-ci en fait quatre, à partir d'une adresse impaire en demi-mot.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == INSTRUCTION_AFTER_STRADDLE_PC

    await drive_cycle(dut)
    await run_until_illegal_instruction(dut)

    await drive_cycle(dut)
    dut.enable.value = 0

    await check_registers(dut, {
        2: 64,           # sp, écrit par une instruction à cheval
        8: 2,            # décalages et masque compressés
        9: 2,            # sub, xor, or, and compressés
        10: 14,          # mv, addi et add compressés
        11: 2,           # relu depuis la pile
        12: 72,          # addi4spn
        13: 2,           # relu par un load compressé
        14: 0xFFFFFFFD,  # immédiat compressé négatif
    })
