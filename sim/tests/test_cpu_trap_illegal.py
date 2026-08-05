import cocotb

from sim.tests.common import drive_cycle, register_value, sample_cycle, start_program


@cocotb.test()
async def test_illegal_instruction_enters_machine_trap(dut):
    await start_program(dut)

    # ADDI prepare l'adresse du handler, puis CSRRW configure mtvec=0x40.
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 4
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 8
    assert dut.instruction.value.integer == 0xFFFFFFFF
    assert dut.illegal_instruction.value.integer == 1

    # Au front suivant, le PC ne va pas a 12 : il charge directement mtvec.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x40
    assert dut.illegal_instruction.value.integer == 0

    # Le handler lit les quatre CSR modifies automatiquement par le trap.
    for expected_pc in (0x44, 0x48, 0x4C, 0x50, 0x54):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc

    await drive_cycle(dut)
    dut.enable.value = 0

    expected_registers = {
        1: 0x40,
        2: 0x08,        # mepc : adresse de l'instruction fautive
        3: 2,           # mcause : illegal instruction
        4: 0xFFFFFFFF,  # mtval : bits de l'instruction fautive
        5: 0x1800,      # mstatus : retour futur vers Machine, IRQ desactivees
        6: 1,           # preuve que le handler a continue a s'executer
    }
    for address, expected in expected_registers.items():
        assert await register_value(dut, address) == expected, f"x{address}"
