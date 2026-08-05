import cocotb
from cocotb.triggers import Timer

from sim.generated.constants import BITMANIP_OPERATION, XLEN
from sim.tests.common import SETTLE_DELAY_NS

MASK = (1 << XLEN) - 1
BYTE_COUNT = XLEN // 8
SHIFT_MASK = XLEN - 1


def signed(value):
    return value - (1 << XLEN) if value & (1 << (XLEN - 1)) else value


def leading_zeros(value):
    return XLEN - value.bit_length()


def trailing_zeros(value):
    return XLEN if value == 0 else (value & -value).bit_length() - 1


def saturate_bytes(value):
    result = 0
    for index in range(BYTE_COUNT):
        if (value >> (8 * index)) & 0xFF:
            result |= 0xFF << (8 * index)
    return result


def reverse_bytes(value):
    result = 0
    for index in range(BYTE_COUNT):
        byte = (value >> (8 * (BYTE_COUNT - 1 - index))) & 0xFF
        result |= byte << (8 * index)
    return result


# Modèle de référence indépendant du RTL, écrit directement d'après la
# définition de chaque opération dans la spécification.
REFERENCE = {
    "SH1ADD": lambda a, b: (a << 1) + b,
    "SH2ADD": lambda a, b: (a << 2) + b,
    "SH3ADD": lambda a, b: (a << 3) + b,
    "ANDN": lambda a, b: a & ~b,
    "ORN": lambda a, b: a | ~b,
    "XNOR": lambda a, b: ~(a ^ b),
    "CLZ": lambda a, b: leading_zeros(a),
    "CTZ": lambda a, b: trailing_zeros(a),
    "CPOP": lambda a, b: bin(a).count("1"),
    "MAX": lambda a, b: a if signed(a) > signed(b) else b,
    "MAXU": lambda a, b: max(a, b),
    "MIN": lambda a, b: a if signed(a) < signed(b) else b,
    "MINU": lambda a, b: min(a, b),
    "SEXT_B": lambda a, b: a & 0x7F | (-(a & 0x80)),
    "SEXT_H": lambda a, b: a & 0x7FFF | (-(a & 0x8000)),
    "ZEXT_H": lambda a, b: a & 0xFFFF,
    "ROL": lambda a, b: (a << (b & SHIFT_MASK)) | (a >> (XLEN - (b & SHIFT_MASK))),
    "ROR": lambda a, b: (a >> (b & SHIFT_MASK)) | (a << (XLEN - (b & SHIFT_MASK))),
    "ORC_B": lambda a, b: saturate_bytes(a),
    "REV8": lambda a, b: reverse_bytes(a),
    "BCLR": lambda a, b: a & ~(1 << (b & SHIFT_MASK)),
    "BEXT": lambda a, b: (a >> (b & SHIFT_MASK)) & 1,
    "BINV": lambda a, b: a ^ (1 << (b & SHIFT_MASK)),
    "BSET": lambda a, b: a | (1 << (b & SHIFT_MASK)),
}

# Valeurs choisies pour couvrir les bords : zéro, extrêmes signés, motifs
# d'octets nuls et non nuls, décalages de 0 à 31.
OPERANDS = [
    0x00000000,
    0x00000001,
    0xFFFFFFFF,
    0x80000000,
    0x7FFFFFFF,
    0x12345678,
    0x00FF0000,
    0xFF00FF00,
    0x0000FFFF,
    0x0000001F,
]


@cocotb.test()
async def test_every_operation_against_a_reference_model(dut):
    checked = 0

    for name, reference in REFERENCE.items():
        dut.operation.value = BITMANIP_OPERATION[name]

        for a in OPERANDS:
            for b in OPERANDS:
                dut.a.value = a
                dut.b.value = b
                await Timer(SETTLE_DELAY_NS, units="ns")

                expected = reference(a, b) & MASK
                assert dut.result.value.integer == expected, (
                    f"{name}({a:#010x}, {b:#010x}) = "
                    f"{dut.result.value.integer:#010x}, attendu {expected:#010x}"
                )
                checked += 1

    assert checked == len(REFERENCE) * len(OPERANDS) ** 2


@cocotb.test()
async def test_rotations_cover_every_shift_amount(dut):
    """Le décalage nul est le cas limite : son complément vaut XLEN."""
    value = 0x12345678

    for name in ("ROL", "ROR"):
        dut.operation.value = BITMANIP_OPERATION[name]
        dut.a.value = value

        for amount in range(XLEN):
            dut.b.value = amount
            await Timer(SETTLE_DELAY_NS, units="ns")

            expected = REFERENCE[name](value, amount) & MASK
            assert dut.result.value.integer == expected, f"{name} de {amount}"
