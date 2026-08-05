import cocotb

from sim.tests.common import check_registers, run_until_halt

# C.JAL lie l'adresse qui suit une instruction de deux octets.
EXPECTED_LINK = 0x12


@cocotb.test()
async def test_compressed_jumps_and_branches(dut):
    await run_until_halt(dut)

    await check_registers(dut, {
        1: EXPECTED_LINK,
        8: 1,
        10: 3,   # seules les deux additions non sautées ont compté
        11: 7,
        12: 9,   # la fonction appelée par C.JAL a bien tourné
    })
