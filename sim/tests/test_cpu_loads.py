import cocotb

from sim.generated.constants import DATA_MEMORY_LATENCY
from sim.tests.common import drive_cycle, sample_cycle, start_program


async def complete_load(dut, *, pc, address, destination, expected):
    # La nouvelle instruction est déjà visible après l'avancement précédent du
    # PC. Tant que la RAM n'a pas répondu, le cœur garde PC et request stables.
    assert dut.pc_address.value.integer == pc
    assert dut.data_request.value.integer == 1
    assert dut.data_write_enable.value.integer == 0
    assert dut.data_address.value.integer == address
    assert dut.data_byte_enable.value.integer == 0
    assert dut.data_ready.value.integer == 0
    assert dut.stalled.value.integer == 1

    await drive_cycle(dut)
    dut.debug_register_address.value = destination

    for _ in range(DATA_MEMORY_LATENCY):
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == pc
        assert dut.data_request.value.integer == 1
        assert dut.data_address.value.integer == address
        assert dut.data_ready.value.integer == 0
        assert dut.stalled.value.integer == 1
        await drive_cycle(dut)

    # ready et read_data sont valides pendant un cycle complet. Le registre et
    # le PC seront mis à jour au prochain front montant.
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == pc
    assert dut.data_request.value.integer == 1
    assert dut.data_ready.value.integer == 1
    assert dut.data_error.value.integer == 0
    assert dut.data_address_misaligned.value.integer == 0
    assert dut.stalled.value.integer == 0

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == pc + 4
    assert dut.debug_register_data.value.integer == expected


@cocotb.test()
async def test_all_rv32i_loads_through_data_memory(dut):
    await start_program(dut, debug_address=1)

    # addi x1, x0, 4 : x1 pointe sur le second mot de la RAM de données.
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 4
    assert dut.debug_register_data.value.integer == 4

    # Le mot 0x80ff7f01 placé à l'adresse 4 contient les octets
    # 01, 7f, ff et 80 aux adresses 4, 5, 6 et 7.
    await complete_load(
        dut, pc=4, address=4, destination=2, expected=0x00000001
    )
    await complete_load(
        dut, pc=8, address=6, destination=3, expected=0xFFFFFFFF
    )
    await complete_load(
        dut, pc=12, address=6, destination=4, expected=0x000000FF
    )
    await complete_load(
        dut, pc=16, address=7, destination=5, expected=0xFFFFFF80
    )
    await complete_load(
        dut, pc=20, address=7, destination=6, expected=0x00000080
    )

    # Les demi-mots aux offsets 0 et 2 sont naturellement alignés.
    await complete_load(
        dut, pc=24, address=4, destination=7, expected=0x00007F01
    )
    await complete_load(
        dut, pc=28, address=6, destination=8, expected=0xFFFF80FF
    )
    await complete_load(
        dut, pc=32, address=6, destination=9, expected=0x000080FF
    )
    await complete_load(
        dut, pc=36, address=4, destination=10, expected=0x80FF7F01
    )

    # lh x11, 1(x1) vise l'adresse 5, qui n'est pas paire. L'erreur est
    # détectée avant la RAM : aucune requête ne part et un trap rejoint mtvec.
    assert dut.pc_address.value.integer == 40
    assert dut.illegal_instruction.value.integer == 0
    assert dut.data_address.value.integer == 5
    assert dut.data_address_misaligned.value.integer == 1
    assert dut.data_request.value.integer == 0
    assert dut.stalled.value.integer == 0

    await drive_cycle(dut)
    dut.debug_register_address.value = 11
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0
    assert dut.data_request.value.integer == 0
    assert dut.debug_register_data.value.integer == 0
