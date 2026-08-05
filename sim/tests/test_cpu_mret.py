import cocotb

from sim.tests.common import drive_cycle, register_value, sample_cycle, start_program


@cocotb.test()
async def test_mret_restores_machine_context(dut):
    await start_program(dut)

    # Configure mtvec, active MIE, puis atteint ECALL a PC=0x10.
    for expected_pc in (0x04, 0x08, 0x0C, 0x10):
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc
        await drive_cycle(dut)

    assert dut.instruction.value.integer == 0x00000073

    # Le trap entre a 0x40. Le handler observe mstatus, avance mepc de quatre,
    # puis execute MRET a 0x50.
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x40

    for expected_pc in (0x44, 0x48, 0x4C, 0x50):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc

    assert dut.instruction.value.integer == 0x30200073
    assert dut.illegal_instruction.value.integer == 0

    # MRET charge mepc=0x14, et non PC+4=0x54.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x14

    # Le programme reprend, lit mstatus restaure, puis poursuit normalement.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x18
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x1C

    await drive_cycle(dut)
    dut.enable.value = 0

    expected_registers = {
        2: 0x14,    # mepc corrige par le handler
        3: 7,       # instruction executee apres le retour
        5: 0x1888,  # apres MRET : MIE et MPIE valent un
        6: 0x1880,  # dans le handler : MIE=0 et MPIE=1
    }
    for address, expected in expected_registers.items():
        assert await register_value(dut, address) == expected, f"x{address}"
