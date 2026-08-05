import cocotb

from sim.generated.constants import INSTRUCTION_BYTES
from sim.tests.common import drive_cycle, sample_cycle, start_clock


@cocotb.test()
async def test_pc(dut):
    start_clock(dut)

    dut.reset.value = 1
    dut.enable.value = 1
    dut.load_target.value = 0
    dut.target_address.value = 64
    dut.instruction_length.value = INSTRUCTION_BYTES

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0

    await drive_cycle(dut)
    dut.reset.value = 0

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == INSTRUCTION_BYTES

    await drive_cycle(dut)
    dut.load_target.value = 1

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 64

    await drive_cycle(dut)
    dut.load_target.value = 0
    dut.enable.value = 0

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 64


@cocotb.test()
async def test_pc_follows_the_announced_instruction_length(dut):
    """Le pas séquentiel vient de l'instruction, il n'est pas constant.

    Le contrat du module est d'avancer d'exactement ce qu'on lui annonce, que
    la configuration autorise ou non les instructions courtes : les longueurs
    sont donc données explicitement plutôt que reprises de la configuration.
    """
    start_clock(dut)

    dut.reset.value = 1
    dut.enable.value = 1
    dut.load_target.value = 0
    dut.target_address.value = 0
    dut.instruction_length.value = INSTRUCTION_BYTES

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0

    await drive_cycle(dut)
    dut.reset.value = 0

    address = 0
    for length in (2, 4, 2, 2, 4):
        # La longueur est présentée avant le front qui fait avancer le PC.
        dut.instruction_length.value = length
        await sample_cycle(dut)

        address += length
        assert dut.pc_address.value.integer == address, f"pas de {length}"

        await drive_cycle(dut)
