import cocotb
from cocotb.clock import Clock

from sim.tests.common import drive_cycle, sample_cycle


@cocotb.test()
async def test_register_file(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())

    dut.write_enable.value = 0
    dut.rs1_address.value = 0
    dut.rs2_address.value = 0
    dut.rd_address.value = 0
    dut.rd_data.value = 0

    # x0 doit toujours renvoyer zero.
    await sample_cycle(dut)
    assert dut.rs1_data.value.integer == 0
    assert dut.rs2_data.value.integer == 0

    # Ecriture dans x1 puis lecture sur les deux ports.
    await drive_cycle(dut)
    dut.write_enable.value = 1
    dut.rd_address.value = 1
    dut.rd_data.value = 0x12345678
    dut.rs1_address.value = 1
    dut.rs2_address.value = 1

    await sample_cycle(dut)
    assert dut.rs1_data.value.integer == 0x12345678
    assert dut.rs2_data.value.integer == 0x12345678

    # Une ecriture vers x0 doit etre ignoree.
    await drive_cycle(dut)
    dut.rd_address.value = 0
    dut.rd_data.value = 0xFFFFFFFF
    dut.rs1_address.value = 0
    dut.rs2_address.value = 1

    await sample_cycle(dut)
    assert dut.rs1_data.value.integer == 0
    assert dut.rs2_data.value.integer == 0x12345678
