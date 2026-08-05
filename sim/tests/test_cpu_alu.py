import cocotb

from sim.tests.common import (
    drive_cycle,
    register_value,
    reset_core_inputs,
    sample_cycle,
    start_clock,
)


@cocotb.test()
async def test_all_rv32i_alu_instructions(dut):
    start_clock(dut)

    reset_core_inputs(dut)

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0

    await drive_cycle(dut)
    dut.reset.value = 0

    # Le programme contient vingt instructions : deux initialisations, puis
    # les formes registre et immédiate des opérations ALU RV32I.
    for _ in range(20):
        await sample_cycle(dut)
        await drive_cycle(dut)

    assert dut.pc_address.value.integer == 80
    assert dut.illegal_instruction.value.integer == 1
    assert dut.data_request.value.integer == 0

    expected_registers = {
        1: 0xFFFFFFF8,  # -8
        2: 3,
        3: 0xFFFFFFFB,  # ADD
        4: 11,          # SUB
        5: 24,          # SLL
        6: 1,           # SLT
        7: 0,           # SLTU
        8: 0xFFFFFFFB,  # XOR
        9: 0x1FFFFFFF,  # SRL
        10: 0xFFFFFFFF, # SRA
        11: 0xFFFFFFFB, # OR
        12: 0,          # AND
        13: 1,          # SLTI
        14: 1,          # SLTIU
        15: 0xFFFFFFFC, # XORI
        16: 11,         # ORI
        17: 8,          # ANDI
        18: 48,         # SLLI
        19: 0x3FFFFFFE, # SRLI
        20: 0xFFFFFFFE, # SRAI
    }

    for address, expected in expected_registers.items():
        assert await register_value(dut, address) == expected, f"x{address}"
