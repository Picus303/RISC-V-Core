import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge

from sim.generated.constants import (
    DATA_BYTES,
    DATA_MEMORY_LATENCY,
    DATA_MEMORY_WORDS,
    DATA_WIDTH,
)


async def reset_dut(dut):
    dut.request.value = 0
    dut.write_enable.value = 0
    dut.address.value = 0
    dut.write_data.value = 0
    dut.byte_enable.value = 0
    dut.reset.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await FallingEdge(dut.clk)


async def transact(dut, *, address, write=False, data=0, lanes=0):
    dut.request.value = 1
    dut.write_enable.value = int(write)
    dut.address.value = address
    dut.write_data.value = data
    dut.byte_enable.value = lanes

    waiting_cycles = 0
    while True:
        await RisingEdge(dut.clk)
        await ReadOnly()
        if dut.ready.value.integer:
            break
        waiting_cycles += 1
        assert dut.request.value.integer == 1

    result = dut.read_data.value.integer
    error = dut.error.value.integer
    assert waiting_cycles == DATA_MEMORY_LATENCY

    await FallingEdge(dut.clk)
    dut.request.value = 0
    dut.write_enable.value = 0
    dut.byte_enable.value = 0
    await RisingEdge(dut.clk)
    await ReadOnly()
    assert dut.ready.value.integer == 0
    await FallingEdge(dut.clk)
    return result, error


@cocotb.test()
async def test_latency_and_byte_enabled_writes(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    read_data, error = await transact(dut, address=DATA_BYTES)
    assert error == 0
    assert read_data == 0

    bus_mask = (1 << DATA_WIDTH) - 1
    initial_value = 0xAABBCCDD & bus_mask
    await transact(
        dut,
        address=DATA_BYTES,
        write=True,
        data=initial_value,
        lanes=(1 << DATA_BYTES) - 1,
    )

    # La RAM choisit le mot avec les bits hauts de l'adresse. Les bits faibles
    # sont déjà traduits en write_data/byte_enable par load_store_unit.
    await transact(
        dut,
        address=DATA_BYTES + 1,
        write=True,
        data=0x00001100,
        lanes=0b10,
    )
    read_data, error = await transact(dut, address=DATA_BYTES)
    assert error == 0
    assert read_data == 0xAABB11DD


@cocotb.test()
async def test_out_of_range_access_reports_error(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    first_invalid_address = DATA_MEMORY_WORDS * DATA_BYTES
    read_data, error = await transact(dut, address=first_invalid_address)
    assert error == 1
    assert read_data == 0
