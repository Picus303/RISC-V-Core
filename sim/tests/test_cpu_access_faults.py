import cocotb

from sim.generated.constants import DATA_MEMORY_LATENCY, XLEN
from sim.tests.common import drive_cycle, register_value, sample_cycle, start_program


INVALID_ADDRESS = (1 << XLEN) - 4


async def run_handler(dut, *, cause, value, mepc, return_pc=None):
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == 0x40

    for expected_pc in (0x44, 0x48, 0x4C, 0x50, 0x54, 0x58):
        await drive_cycle(dut)
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc

    await drive_cycle(dut)
    if return_pc is None:
        dut.enable.value = 0

    assert await register_value(dut, 10) == cause
    assert await register_value(dut, 11) == value
    assert await register_value(dut, 13) == mepc
    expected_next_pc = (mepc + 4) & ((1 << XLEN) - 1)
    assert await register_value(dut, 12) == expected_next_pc

    if return_pc is not None:
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == return_pc


async def complete_failing_data_access(dut, *, pc, store, cause, return_pc):
    assert dut.pc_address.value.integer == pc
    assert dut.instruction_error.value.integer == 0
    assert dut.data_address.value.integer == INVALID_ADDRESS
    assert dut.data_request.value.integer == 1
    assert dut.data_write_enable.value.integer == store
    assert dut.data_ready.value.integer == 0
    assert dut.stalled.value.integer == 1

    await drive_cycle(dut)
    for _ in range(DATA_MEMORY_LATENCY):
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == pc
        assert dut.data_request.value.integer == 1
        assert dut.data_ready.value.integer == 0
        assert dut.stalled.value.integer == 1
        await drive_cycle(dut)

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == pc
    assert dut.data_ready.value.integer == 1
    assert dut.data_error.value.integer == 1
    assert dut.stalled.value.integer == 0

    await drive_cycle(dut)
    await run_handler(
        dut,
        cause=cause,
        value=INVALID_ADDRESS,
        mepc=pc,
        return_pc=return_pc,
    )


@cocotb.test()
async def test_instruction_load_and_store_access_faults(dut):
    await start_program(dut)

    # Configure mtvec, construit l'adresse -4 et initialise x3 à 7.
    for expected_pc in (0x04, 0x08, 0x0C, 0x10):
        await sample_cycle(dut)
        assert dut.pc_address.value.integer == expected_pc
        if expected_pc != 0x10:
            await drive_cycle(dut)

    # LW hors plage : la réponse error devient une exception 5 et x3 reste 7.
    await complete_failing_data_access(
        dut, pc=0x10, store=False, cause=5, return_pc=0x14
    )

    # SW hors plage : la RAM répond en erreur sans effectuer l'écriture.
    await complete_failing_data_access(
        dut, pc=0x14, store=True, cause=7, return_pc=0x18
    )

    # JALR rejoint une adresse alignée mais hors de la mémoire d'instructions.
    assert dut.pc_address.value.integer == 0x18
    await drive_cycle(dut)
    await sample_cycle(dut)
    assert dut.pc_address.value.integer == INVALID_ADDRESS
    assert dut.instruction_error.value.integer == 1
    assert dut.illegal_instruction.value.integer == 0
    assert dut.data_request.value.integer == 0
    assert dut.stalled.value.integer == 0

    await drive_cycle(dut)
    await run_handler(
        dut,
        cause=1,
        value=INVALID_ADDRESS,
        mepc=INVALID_ADDRESS,
    )

    assert await register_value(dut, 3) == 7
