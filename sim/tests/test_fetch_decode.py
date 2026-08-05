import cocotb
from cocotb.clock import Clock

from sim.generated.constants import (
    ALU_OPERATION,
    INSTRUCTION_WORDS,
    INSTRUCTION_ID,
    OPERAND_A_SELECT,
    OPERAND_B_SELECT,
    WRITEBACK_SELECT,
)
from sim.tests.common import drive_cycle, sample_cycle


@cocotb.test()
async def test_fetch_and_decoder(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())

    dut.reset.value = 1
    dut.enable.value = 1
    dut.load_target.value = 0
    dut.target_address.value = 0

    # PC=0: ADDI x1, x0, 5
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0
    assert dut.instruction.value.integer == 0x00500093
    assert dut.instruction_id.value.integer == INSTRUCTION_ID["ADDI"]
    assert dut.opcode.value.integer == 0x13
    assert dut.rd.value.integer == 1
    assert dut.rs1.value.integer == 0
    assert dut.immediate.value.integer == 5
    assert dut.alu_operation.value.integer == ALU_OPERATION["ADD"]
    assert dut.operand_a_select.value.integer == OPERAND_A_SELECT["RS1"]
    assert dut.operand_b_select.value.integer == OPERAND_B_SELECT["IMMEDIATE"]
    assert dut.writeback_select.value.integer == WRITEBACK_SELECT["ALU"]
    assert dut.register_write.value.integer == 1
    assert dut.use_immediate.value.integer == 1
    assert dut.illegal_instruction.value.integer == 0

    # PC=4: ADDI x2, x1, 3
    await drive_cycle(dut)
    dut.reset.value = 0
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 4
    assert dut.instruction.value.integer == 0x00308113
    assert dut.instruction_id.value.integer == INSTRUCTION_ID["ADDI"]
    assert dut.rd.value.integer == 2
    assert dut.rs1.value.integer == 1
    assert dut.immediate.value.integer == 3

    # PC=8: ADD x3, x1, x2
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 8
    assert dut.instruction_id.value.integer == INSTRUCTION_ID["ADD"]
    assert dut.rs1.value.integer == 1
    assert dut.rs2.value.integer == 2
    assert dut.rd.value.integer == 3
    assert dut.use_immediate.value.integer == 0
    assert dut.operand_b_select.value.integer == OPERAND_B_SELECT["RS2"]

    # Chargement direct de PC=12: SUB x4, x3, x1
    await drive_cycle(dut)
    dut.load_target.value = 1
    dut.target_address.value = 12
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 12
    assert dut.instruction_id.value.integer == INSTRUCTION_ID["SUB"]
    assert dut.alu_operation.value.integer == ALU_OPERATION["SUB"]

    # PC=16: ADDI x5, x0, -1, pour vérifier l'extension de signe.
    await drive_cycle(dut)
    dut.target_address.value = 16
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 16
    assert dut.instruction_id.value.integer == INSTRUCTION_ID["ADDI"]
    assert dut.immediate.value.integer == 0xFFFFFFFF

    # Valeurs minimales des cinq formats d'immediat. Ce sont les champs
    # morceles B/J et leur extension de signe qui sont les plus faciles a
    # casser lors d'une modification du generateur.
    boundary_immediates = [
        (20, "ADDI", 0xFFFFF800),       # I : -2048
        (24, "SW", 0xFFFFF800),         # S : -2048
        (28, "BEQ", 0xFFFFF000),        # B : -4096
        (32, "LUI", 0xFFFFF000),        # U : bits hauts tous a un
        (36, "JAL", 0xFFF00000),        # J : -1048576
    ]
    for address, instruction_name, expected_immediate in boundary_immediates:
        await drive_cycle(dut)
        dut.target_address.value = address
        await sample_cycle(dut)
        assert dut.instruction_id.value.integer == INSTRUCTION_ID[instruction_name]
        assert dut.immediate.value.integer == expected_immediate
        assert dut.illegal_instruction.value.integer == 0

    # Les bits hauts de l'immediat de shift sont contraints en RV32I. Ces deux
    # motifs ressemblent a SLLI/SRLI mais utilisent des encodages reserves.
    for address in (40, 44):
        await drive_cycle(dut)
        dut.target_address.value = address
        await sample_cycle(dut)
        assert dut.illegal_instruction.value.integer == 1

    # Une adresse hors de la mémoire n'est pas une instruction zéro valide :
    # le port mémoire la distingue explicitement avec instruction_error.
    await drive_cycle(dut)
    dut.target_address.value = INSTRUCTION_WORDS * 4
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == INSTRUCTION_WORDS * 4
    assert dut.instruction.value.integer == 0
    assert dut.instruction_error.value.integer == 1
