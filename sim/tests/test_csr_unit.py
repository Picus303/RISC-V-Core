import cocotb
from cocotb.triggers import Timer

from sim.generated.constants import CSR_OPERATION


async def check(
    dut, operation, old_value, operand, source_is_zero, expected, write_requested
):
    dut.operation.value = CSR_OPERATION[operation]
    dut.old_value.value = old_value
    dut.operand.value = operand
    dut.source_is_zero.value = source_is_zero
    await Timer(1, units="ns")
    assert dut.new_value.value.integer == expected
    assert dut.write_requested.value.integer == write_requested


@cocotb.test()
async def test_csr_read_modify_write_operations(dut):
    await check(dut, "NONE", 0xAA00, 0x0055, 0, 0xAA00, 0)

    # WRITE demande toujours une ecriture, meme si la source vaut zero.
    await check(dut, "WRITE", 0xAA00, 0, 1, 0, 1)
    await check(dut, "WRITE", 0xAA00, 0x0055, 0, 0x0055, 1)

    await check(dut, "SET", 0xAA00, 0x0055, 0, 0xAA55, 1)
    await check(dut, "SET", 0xAA00, 0, 1, 0xAA00, 0)

    await check(dut, "CLEAR", 0xAA55, 0x0055, 0, 0xAA00, 1)
    await check(dut, "CLEAR", 0xAA55, 0, 1, 0xAA55, 0)

    # Cas subtil de Zicsr : x1 peut contenir zero sans etre x0. Dans ce cas,
    # SET/CLEAR ne changent aucun bit, mais demandent tout de meme une ecriture.
    await check(dut, "SET", 0xAA00, 0, 0, 0xAA00, 1)
    await check(dut, "CLEAR", 0xAA55, 0, 0, 0xAA55, 1)
