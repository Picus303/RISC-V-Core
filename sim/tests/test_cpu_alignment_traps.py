import cocotb

from sim.tests.common import drive_cycle, register_value, sample_cycle, start_program


async def handle_trap(
    dut, *, fault_pc, return_pc, cause, value, instruction_fault=False
):
    assert dut.pc_address.value.integer == fault_pc
    assert dut.stalled.value.integer == 0
    assert dut.instruction_address_misaligned.value.integer == instruction_fault
    assert dut.data_address_misaligned.value.integer == (not instruction_fault)
    assert dut.data_request.value.integer == 0

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x40

    for expected_pc in (0x44, 0x48, 0x4C, 0x50, 0x54):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc

    # Le handler a lu mcause/mtval et a avancé mepc de quatre avant MRET.
    await drive_cycle(dut)
    assert await register_value(dut, 10) == cause
    assert await register_value(dut, 11) == value
    assert await register_value(dut, 12) == return_pc

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == return_pc


@cocotb.test()
async def test_instruction_load_and_store_alignment_traps(dut):
    await start_program(dut)

    # Configure mtvec=0x40, puis arrive sur LH x2, 1(x0).
    await sample_cycle(dut)
    await drive_cycle(dut)
    await sample_cycle(dut)
    await handle_trap(dut, fault_pc=0x08, return_pc=0x0C, cause=4, value=1)

    # SH x2, 1(x0) ne doit émettre aucune écriture mémoire.
    await handle_trap(dut, fault_pc=0x0C, return_pc=0x10, cause=6, value=1)

    # L'instruction suivante s'exécute normalement : les deux pièges n'ont
    # laissé aucune trace dans les registres.
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x14

    await drive_cycle(dut)
    dut.enable.value = 0
    assert await register_value(dut, 2) == 0
    assert await register_value(dut, 4) == 7
