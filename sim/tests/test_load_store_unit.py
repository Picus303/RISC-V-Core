import cocotb
from cocotb.triggers import Timer

from sim.generated.constants import DATA_BYTES, MEMORY_OPERATION, MEMORY_SIZE


async def drive(dut, operation, size, address, *, store_data=0,
                read_data=0, unsigned=0):
    dut.memory_operation.value = MEMORY_OPERATION[operation]
    dut.memory_size.value = MEMORY_SIZE[size]
    dut.effective_address.value = address
    dut.store_data.value = store_data
    dut.memory_read_data.value = read_data
    dut.load_unsigned.value = unsigned
    await Timer(1, units="ns")


@cocotb.test()
async def test_load_extraction_and_extension(dut):
    # En little-endian, le mot 0x80ff7f01 contient successivement les octets
    # 01, 7f, ff et 80 aux offsets 0, 1, 2 et 3.
    word = 0x80FF7F01

    await drive(dut, "LOAD", "BYTE", 0x100, read_data=word)
    assert dut.load_data.value.integer == 0x00000001

    await drive(dut, "LOAD", "BYTE", 0x102, read_data=word)
    assert dut.load_data.value.integer == 0xFFFFFFFF

    await drive(dut, "LOAD", "BYTE", 0x103, read_data=word, unsigned=1)
    assert dut.load_data.value.integer == 0x00000080

    await drive(dut, "LOAD", "HALF", 0x100, read_data=word, unsigned=1)
    assert dut.load_data.value.integer == 0x00007F01
    assert dut.address_misaligned.value.integer == 0

    await drive(dut, "LOAD", "HALF", 0x102, read_data=word)
    assert dut.load_data.value.integer == 0xFFFF80FF
    assert dut.address_misaligned.value.integer == 0

    await drive(dut, "LOAD", "WORD", 0x100, read_data=word)
    assert dut.load_data.value.integer == word
    assert dut.address_misaligned.value.integer == 0


@cocotb.test()
async def test_store_lanes_and_alignment(dut):
    value = 0xAABBCCDD

    await drive(dut, "STORE", "BYTE", 0x101, store_data=value)
    assert dut.memory_byte_enable.value.integer == 1 << 1
    assert dut.memory_write_data.value.integer == 0x0000DD00
    assert dut.address_misaligned.value.integer == 0

    await drive(dut, "STORE", "HALF", 0x102, store_data=value)
    assert dut.memory_byte_enable.value.integer == 0b11 << 2
    assert dut.memory_write_data.value.integer == 0xCCDD0000
    assert dut.address_misaligned.value.integer == 0

    await drive(dut, "STORE", "WORD", 0x100, store_data=value)
    assert dut.memory_byte_enable.value.integer == (1 << 4) - 1
    assert dut.memory_write_data.value.integer == value
    assert dut.address_misaligned.value.integer == 0

    last_lane = DATA_BYTES - 1
    await drive(dut, "STORE", "BYTE", 0x100 + last_lane, store_data=value)
    assert dut.memory_byte_enable.value.integer == 1 << last_lane
    assert dut.memory_write_data.value.integer == 0xDD << (8 * last_lane)
    assert dut.address_misaligned.value.integer == 0

    await drive(dut, "STORE", "HALF", 0x101, store_data=value)
    assert dut.address_misaligned.value.integer == 1

    await drive(dut, "STORE", "WORD", 0x102, store_data=value)
    assert dut.address_misaligned.value.integer == 1
