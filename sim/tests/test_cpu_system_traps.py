import cocotb

from sim.tests.common import drive_cycle, register_value, sample_cycle, start_program


@cocotb.test()
async def test_ecall_and_ebreak_enter_machine_traps(dut):
    await start_program(dut)

    # Configure mtvec=0x40 puis arrive sur ECALL a PC=8.
    await sample_cycle(dut)
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x08
    assert dut.instruction.value.integer == 0x00000073
    assert dut.illegal_instruction.value.integer == 0

    # ECALL entre dans le handler. Celui-ci sauvegarde ses CSR dans x2..x4,
    # pose x7=1, puis execute EBREAK a PC=0x54.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x40

    for expected_pc in (0x44, 0x48, 0x4C, 0x50, 0x54):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc

    assert dut.instruction.value.integer == 0x00100073
    assert dut.illegal_instruction.value.integer == 0

    # EBREAK revient au meme handler. x7 fait prendre la branche vers 0x60,
    # ou le second contexte est copie dans x5, x6 et x8.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x40

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x60

    for expected_pc in (0x64, 0x68, 0x6C, 0x70):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc

    await drive_cycle(dut)
    dut.enable.value = 0

    expected_registers = {
        2: 0x08,  # mepc du ECALL
        3: 11,    # ECALL depuis Machine Mode
        4: 0,
        5: 0x54,  # mepc du EBREAK
        6: 3,     # breakpoint
        7: 1,
        8: 0,
        9: 1,
    }
    for address, expected in expected_registers.items():
        assert await register_value(dut, address) == expected, f"x{address}"
