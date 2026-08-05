import cocotb

from sim.generated.constants import MISA_VALUE
from sim.tests.common import (
    drive_cycle,
    register_value,
    reset_core_inputs,
    sample_cycle,
    start_clock,
)


@cocotb.test()
async def test_all_zicsr_instructions_through_core(dut):
    start_clock(dut)

    reset_core_inputs(dut)

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0

    await drive_cycle(dut)
    dut.reset.value = 0

    # Execute douze instructions valides. CSRRSI et CSRRCI avec zimm=0 lisent
    # misa sans demander d'ecriture. x12 est ensuite initialise a zero.
    for _ in range(11):
        await sample_cycle(dut)
        await drive_cycle(dut)

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 48

    # CSRRS x10, misa, x12 doit demander une ecriture car la source est x12,
    # meme si x12 contient zero. misa etant en lecture seule, c'est illegal.
    assert dut.instruction.value.integer == 0x30162573
    assert dut.illegal_instruction.value.integer == 1

    # Immobilise le PC pendant les lectures successives du port de debug.
    await drive_cycle(dut)
    dut.enable.value = 0

    expected_registers = {
        1: 0x80,
        2: 0,
        3: 0x80,
        4: 0x80,
        5: 0,
        6: 3,
        7: 7,
        8: 6,
        9: MISA_VALUE,
        10: 0x55,
        11: MISA_VALUE,
        12: 0,
    }
    for address, expected in expected_registers.items():
        assert await register_value(dut, address) == expected, f"x{address}"

    # L'instruction illegale n'ecrit ni misa, ni x10. mtvec vaut encore zero,
    # donc le nouveau chemin de trap redirige vers l'adresse de reset.
    await drive_cycle(dut)
    dut.enable.value = 1
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0

    await drive_cycle(dut)
    dut.enable.value = 0
    assert await register_value(dut, 10) == 0x55
