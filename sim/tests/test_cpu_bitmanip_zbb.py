import cocotb

from sim.tests.common import check_registers, run_until_halt


@cocotb.test()
async def test_zbb(dut):
    await run_until_halt(dut)
    await check_registers(dut, {
        3: 0x10305070,   # ANDN
        4: 0xF2F4F6F8,   # ORN
        5: 0xE2C4A688,   # XNOR
        6: 3,            # CLZ de 0x12345678
        7: 3,            # CTZ de 0x12345678
        8: 13,           # CPOP de 0x12345678
        9: 0x12345678,   # MAX  : signé, donc x1 l'emporte sur -1
        10: 0xFFFFFFFF,  # MAXU : non signé, donc -1 l'emporte
        11: 0xFFFFFFFF,  # MIN  : signé
        12: 0x12345678,  # MINU : non signé
        13: 0x00000078,  # SEXT.B d'un octet positif
        14: 0xFFFFFFFF,  # SEXT.H d'un demi-mot négatif
        15: 0x0000FFFF,  # ZEXT.H du même demi-mot
        17: 0x2B3C091A,  # ROL de 15 positions
        18: 0xACF02468,  # ROR de 15 positions
        19: 0x78123456,  # RORI de 8 positions
        20: 0x00FF0000,  # ORC.B : seul l'octet non nul sature
        21: 0x78563412,  # REV8
    })
