import cocotb

from sim.generated.constants import DATA_MEMORY_LATENCY
from sim.tests.common import drive_cycle, sample_cycle, start_program


async def wait_for_memory_response(dut, *, pc, address):
    assert dut.pc_address.value.integer == pc
    assert dut.data_request.value.integer == 1
    assert dut.data_address.value.integer == address
    assert dut.data_ready.value.integer == 0
    assert dut.stalled.value.integer == 1

    for _ in range(DATA_MEMORY_LATENCY):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == pc
        assert dut.data_request.value.integer == 1
        assert dut.data_address.value.integer == address
        assert dut.data_ready.value.integer == 0
        assert dut.stalled.value.integer == 1

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == pc
    assert dut.data_request.value.integer == 1
    assert dut.data_ready.value.integer == 1
    assert dut.data_error.value.integer == 0
    assert dut.stalled.value.integer == 0

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == pc + 4


async def complete_store(dut, *, pc, address, write_data, byte_enable):
    assert dut.data_write_enable.value.integer == 1
    assert dut.data_write_data.value.integer == write_data
    assert dut.data_byte_enable.value.integer == byte_enable
    await wait_for_memory_response(dut, pc=pc, address=address)


async def complete_load(dut, *, pc, address, destination, expected):
    assert dut.data_write_enable.value.integer == 0
    assert dut.data_byte_enable.value.integer == 0
    await drive_cycle(dut)
    dut.debug_register_address.value = destination
    # wait_for_memory_response commence sur un front descendant ; nous sommes
    # déjà sur ce front après avoir choisi le registre de debug.
    assert dut.pc_address.value.integer == pc
    assert dut.data_request.value.integer == 1
    assert dut.data_address.value.integer == address

    for _ in range(DATA_MEMORY_LATENCY):
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == pc
        assert dut.data_ready.value.integer == 0
        await drive_cycle(dut)

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == pc
    assert dut.data_ready.value.integer == 1
    assert dut.data_error.value.integer == 0
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == pc + 4
    assert dut.debug_register_data.value.integer == expected


@cocotb.test()
async def test_rv32i_stores_and_byte_enables(dut):
    await start_program(dut, debug_address=2)

    # Construit x1=4 et x2=0xaabbccdd avec ADDI/LUI/ADDI.
    await sample_cycle(dut)
    await drive_cycle(dut)
    await sample_cycle(dut)
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 12
    assert dut.debug_register_data.value.integer == 0xAABBCCDD

    # SB écrit seulement DD dans la lane 1 du mot à l'adresse 4.
    await complete_store(
        dut, pc=12, address=5, write_data=0x0000DD00, byte_enable=0b0010
    )
    # SH écrit CCDD dans les lanes 2 et 3 du mot à l'adresse 8.
    await complete_store(
        dut, pc=16, address=10, write_data=0xCCDD0000, byte_enable=0b1100
    )
    # SW remplace entièrement le mot à l'adresse 12.
    await complete_store(
        dut, pc=20, address=12, write_data=0xAABBCCDD, byte_enable=0b1111
    )

    # Les trois LW suivants relisent la RAM sans accès hiérarchique au modèle.
    await complete_load(
        dut, pc=24, address=4, destination=3, expected=0x1122DD44
    )
    await complete_load(
        dut, pc=28, address=8, destination=4, expected=0xCCDD7788
    )
    await complete_load(
        dut, pc=32, address=12, destination=5, expected=0xAABBCCDD
    )

    # SH vers l'adresse 5 est rejeté avant la RAM et ne peut rien modifier.
    assert dut.pc_address.value.integer == 36
    assert dut.data_address.value.integer == 5
    assert dut.data_address_misaligned.value.integer == 1
    assert dut.data_request.value.integer == 0
    assert dut.data_write_enable.value.integer == 0
    assert dut.stalled.value.integer == 0

    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0
