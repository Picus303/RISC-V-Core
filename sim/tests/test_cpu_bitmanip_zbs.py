import cocotb

from sim.tests.common import check_registers, run_until_halt


@cocotb.test()
async def test_zbs(dut):
    await run_until_halt(dut)
    await check_registers(dut, {
        3: 0x12345668,   # BCLR  du bit 4, désigné par un registre
        4: 0x12345638,   # BCLRI du bit 6
        5: 1,            # BEXT  du bit 4, qui vaut un
        6: 0,            # BEXTI du bit 0, qui vaut zéro
        7: 0x1234567C,   # BINV  du bit 2
        8: 0x92345678,   # BINVI du bit 31
        9: 0x1234567C,   # BSET  du bit 2
        10: 0x92345678,  # BSETI du bit 31
    })
