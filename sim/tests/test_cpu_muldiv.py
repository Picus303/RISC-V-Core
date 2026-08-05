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

FIRST_MULTIPLICATION_PC = 16
FIRST_DIVISION_PC = 32
ILLEGAL_INSTRUCTION_PC = 68

# Une division gèle le cœur le temps de son lancement, puis d'une itération
# par bit de dividende. Elle est retirée au cycle suivant.
DIVISION_STALL_CYCLES = XLEN + 1


async def start_program(dut):
    start_clock(dut)
    reset_core_inputs(dut)

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0

    await drive_cycle(dut)
    dut.reset.value = 0


@cocotb.test()
async def test_all_m_instructions_through_core(dut):
    await start_program(dut)
    await run_until_pc(dut, ILLEGAL_INSTRUCTION_PC)

    assert dut.illegal_instruction.value.integer == 1
    assert dut.data_request.value.integer == 0

    await drive_cycle(dut)
    dut.enable.value = 0

    expected_registers = {
        5: 0xFFFFFFEB,   # MUL    : -7 * 3 = -21
        6: 0xFFFFFFFF,   # MULH   : moitié haute signée de -21
        7: 0xFFFFFFFF,   # MULHSU : -7 signé, 3 non signé
        8: 0x00000002,   # MULHU  : 2^32-7 fois 3
        9: 0xFFFFFFFE,   # DIV    : -7 / 3 tronqué vers zéro
        10: 0x55555553,  # DIVU   : (2^32-7) / 3
        11: 0xFFFFFFFF,  # REM    : reste du signe du dividende
        12: 0x00000000,  # REMU   : (2^32-7) divisible par 3
        13: 0xFFFFFFFF,  # DIV par zéro
        14: 0xFFFFFFF9,  # REM par zéro : le dividende
        15: 0x80000000,  # DIV : débordement -2^31 / -1
        16: 0x00000000,  # REM : débordement
        17: 0xFFFFFFEE,  # le produit sert d'opérande à une ADD ordinaire
    }

    for address, expected in expected_registers.items():
        assert await register_value(dut, address) == expected, f"x{address}"


@cocotb.test()
async def test_multiplication_costs_a_single_cycle(dut):
    await start_program(dut)
    await run_until_pc(dut, FIRST_MULTIPLICATION_PC)

    assert dut.stalled.value.integer == 0

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == FIRST_MULTIPLICATION_PC + 4


@cocotb.test()
async def test_division_freezes_the_core_until_it_completes(dut):
    await start_program(dut)
    await run_until_pc(dut, FIRST_DIVISION_PC)

    stalled_cycles = 0
    while dut.stalled.value.integer:
        stalled_cycles += 1

        # Le cœur reste sur la même instruction et n'écrit rien entre-temps.
        assert dut.pc_address.value.integer == FIRST_DIVISION_PC
        assert dut.data_request.value.integer == 0
        assert stalled_cycles <= 2 * XLEN, "la division ne se termine pas"

        await drive_cycle(dut)
        await sample_cycle(dut)

    assert stalled_cycles == DIVISION_STALL_CYCLES
    assert dut.pc_address.value.integer == FIRST_DIVISION_PC

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == FIRST_DIVISION_PC + 4
