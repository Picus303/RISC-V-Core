import cocotb

from sim.tests.common import (
    drive_cycle,
    register_value,
    reset_core_inputs,
    sample_cycle,
    start_clock,
)

FENCE_I = 0x0000100F

# Le meme encodage avec les champs reserves rd, rs1 et imm renseignes.
FENCE_I_WITH_RESERVED_FIELDS = 0x1233928F


@cocotb.test()
async def test_fence_i_is_legal_and_has_no_architectural_effect(dut):
    start_clock(dut)

    reset_core_inputs(dut)

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0

    await drive_cycle(dut)
    dut.reset.value = 0

    # ADDI est execute ; FENCE.I est maintenant presente a PC=4.
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 4
    assert dut.instruction.value.integer == FENCE_I
    assert dut.illegal_instruction.value.integer == 0
    assert dut.data_request.value.integer == 0

    # La mémoire d'instructions est distincte de la mémoire de données et le
    # fetch ne tamponne rien : la barriere est deja satisfaite, elle avance
    # simplement d'une instruction sans reclamer de cycle supplementaire.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 8
    assert dut.stalled.value.integer == 0
    assert dut.data_request.value.integer == 0

    # Les champs reserves doivent etre ignores, pas piegees.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 12
    assert dut.instruction.value.integer == FENCE_I_WITH_RESERVED_FIELDS
    assert dut.illegal_instruction.value.integer == 0
    assert dut.data_request.value.integer == 0

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 16
    assert dut.stalled.value.integer == 0

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 20
    assert dut.illegal_instruction.value.integer == 1

    await drive_cycle(dut)
    dut.enable.value = 0

    assert await register_value(dut, 1) == 5
    assert await register_value(dut, 2) == 8
    assert await register_value(dut, 3) == 9

    # Le champ rd de la seconde FENCE.I designait x5 : il doit rester intact.
    assert await register_value(dut, 5) == 0
