import cocotb

from sim.tests.common import drive_cycle, reset_core_inputs, sample_cycle, start_clock


@cocotb.test()
async def test_program1(dut):
    start_clock(dut)

    reset_core_inputs(dut)

    # Reset : PC=0, aucune instruction exécutée.
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0
    assert dut.debug_register_data.value.integer == 0
    assert dut.stalled.value.integer == 0
    assert dut.data_request.value.integer == 0

    # L'instruction LUI à PC=0 est présente, mais ne doit avoir aucun effet
    # tant que le cœur est bloqué.
    await drive_cycle(dut)
    dut.reset.value = 0
    dut.stall.value = 1
    dut.debug_register_address.value = 4

    await sample_cycle(dut)
    assert dut.stalled.value.integer == 1
    assert dut.pc_address.value.integer == 0
    assert dut.debug_register_data.value.integer == 0
    assert dut.data_request.value.integer == 0

    # À la levée du stall, la même instruction est exécutée une seule fois :
    # lui x4, 0x12345.
    await drive_cycle(dut)
    dut.stall.value = 0
    dut.machine_software_interrupt.value = 0
    dut.machine_timer_interrupt.value = 0
    dut.machine_external_interrupt.value = 0

    await sample_cycle(dut)
    assert dut.stalled.value.integer == 0
    assert dut.pc_address.value.integer == 4
    assert dut.debug_register_data.value.integer == 0x12345000
    assert dut.illegal_instruction.value.integer == 0

    # Exécute à PC=4 : auipc x5, 0x1. AUIPC utilise l'adresse de sa
    # propre instruction, donc le résultat attendu est 4 + 0x1000.
    await drive_cycle(dut)
    dut.debug_register_address.value = 5

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 8
    assert dut.debug_register_data.value.integer == 0x00001004
    assert dut.illegal_instruction.value.integer == 0

    # Exécute : addi x1, x0, 5
    await drive_cycle(dut)
    dut.debug_register_address.value = 1

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 12
    assert dut.debug_register_data.value.integer == 5

    # Exécute : add x2, x1, x1
    await drive_cycle(dut)
    dut.debug_register_address.value = 2

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 16
    assert dut.debug_register_data.value.integer == 10

    # Exécute : sub x3, x2, x1
    await drive_cycle(dut)
    dut.debug_register_address.value = 3

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 20
    assert dut.debug_register_data.value.integer == 5

    # program1.s ne contient que cinq instructions.
    # À PC=20, la mémoire renvoie zéro, qui est illégal en RV32I.
    assert dut.illegal_instruction.value.integer == 1
