import cocotb

from sim.tests.common import drive_cycle, register_value, sample_cycle, start_program


@cocotb.test()
async def test_branches_jal_and_jalr(dut):
    await start_program(dut)

    # Le chemin dynamique compte 21 instructions. Les instructions placées
    # juste après les branches prises et les sauts écriraient 99 dans x3 ;
    # x3 permet donc de vérifier qu'elles ont réellement été sautées.
    for _ in range(21):
        await sample_cycle(dut)
        assert dut.instruction_address_misaligned.value.integer == 0
        await drive_cycle(dut)

    # Le programme s'arrête sur un encodage invalide ; mtvec valant zéro, le
    # piège renvoie à l'adresse de reset.
    assert dut.pc_address.value.integer == 104
    assert dut.illegal_instruction.value.integer == 1
    assert dut.stalled.value.integer == 0

    dut.debug_register_address.value = 3
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0
    assert dut.debug_register_data.value.integer == 3

    await drive_cycle(dut)
    dut.enable.value = 0

    expected_registers = {
        1: 1,
        2: 2,
        3: 3,           # aucune instruction marquée « skipped » n'a tourné
        6: 0xFFFFFFFF,
        9: 68,          # lien de JAL à PC=64
        11: 73,         # AUIPC à 72, puis +1
        12: 84,         # lien de JALR à PC=80
        14: 14,         # cible de JALR atteinte
        15: 2,          # boucle arrière exécutée deux fois
    }

    for address, expected in expected_registers.items():
        assert await register_value(dut, address) == expected, f"x{address}"
