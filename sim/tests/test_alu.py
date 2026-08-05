import cocotb
from cocotb.triggers import Timer

from sim.generated.constants import ALU_OPERATION


@cocotb.test()
async def test_alu(dut):
    vectors = [
        ("ADD", 12, 30, 42),
        ("SUB", 50, 8, 42),
        ("AND", 0b1100, 0b1010, 0b1000),
        ("OR",  0b1100, 0b1010, 0b1110),
        ("XOR", 0b1100, 0b1010, 0b0110),

        # En RV32, seuls les cinq bits faibles de la distance comptent :
        # 35 est donc interprété comme un décalage de 3.
        ("SLL", 3, 35, 24),
        ("SRL", 0x80000000, 1, 0x40000000),
        ("SRA", 0x80000000, 1, 0xC0000000),

        # Même motif binaire, résultats différents selon que la comparaison
        # est signée (SLT) ou non signée (SLTU).
        ("SLT",  0xFFFFFFFF, 0, 1),
        ("SLTU", 0xFFFFFFFF, 0, 0),
        ("SLT",  1, 0xFFFFFFFF, 0),
        ("SLTU", 1, 0xFFFFFFFF, 1),

        # Retours modulo 2^32 aux deux bords de l'espace des entiers.
        ("ADD", 0xFFFFFFFF, 1, 0),
        ("SUB", 0, 1, 0xFFFFFFFF),

        # Distances limites : 32 est masque a zero et 63 a 31 en RV32.
        ("SLL", 1, 0, 1),
        ("SLL", 1, 31, 0x80000000),
        ("SLL", 1, 32, 1),
        ("SRL", 0x80000000, 63, 1),
        ("SRA", 0x80000000, 31, 0xFFFFFFFF),

        # INT_MIN/INT_MAX exposent immédiatement une comparaison signee faite
        # accidentellement comme une comparaison non signee, ou inversement.
        ("SLT", 0x80000000, 0x7FFFFFFF, 1),
        ("SLTU", 0x80000000, 0x7FFFFFFF, 0),
    ]

    for operation, a, b, expected in vectors:
        dut.a.value = a
        dut.b.value = b
        dut.operation.value = ALU_OPERATION[operation]
        await Timer(1, units="ns")
        assert dut.result.value.integer == expected
