import cocotb

from sim.generated.constants import MULDIV_OPERATION, XLEN
from sim.tests.common import drive_cycle, sample_cycle, start_clock

MASK = (1 << XLEN) - 1
MOST_NEGATIVE = 1 << (XLEN - 1)

# La division consomme une itération par bit de dividende. Le comptage
# commence après le front qui la lance, celui-ci n'apparaît donc pas ici.
DIVISION_STEPS = XLEN


def as_unsigned(value):
    return value & MASK


async def compute(dut, operation, a, b):
    """Présente une opération et rend son résultat et son coût en cycles."""
    dut.operand_a.value = as_unsigned(a)
    dut.operand_b.value = as_unsigned(b)
    dut.operation.value = MULDIV_OPERATION[operation]
    dut.start.value = 1
    dut.retire.value = 0

    cycles = 0
    await sample_cycle(dut)

    while dut.busy.value.integer:
        cycles += 1
        assert cycles <= 2 * XLEN, f"{operation} ne se termine pas"
        await drive_cycle(dut)
        await sample_cycle(dut)

    result = dut.result.value.integer

    # Le cœur retire l'instruction : l'unité redevient disponible.
    await drive_cycle(dut)
    dut.retire.value = 1
    dut.start.value = 0
    await sample_cycle(dut)
    await drive_cycle(dut)
    dut.retire.value = 0

    return result, cycles


async def initialise(dut):
    start_clock(dut)

    dut.reset.value = 1
    dut.start.value = 0
    dut.retire.value = 0
    dut.operand_a.value = 0
    dut.operand_b.value = 0
    dut.operation.value = MULDIV_OPERATION["NONE"]

    await sample_cycle(dut)
    await drive_cycle(dut)
    dut.reset.value = 0


@cocotb.test()
async def test_multiplications(dut):
    await initialise(dut)

    cases = [
        ("MUL", 3, 5, 15),
        ("MUL", -3, 5, as_unsigned(-15)),
        ("MUL", -3, -5, 15),
        # Le demi-mot bas ne dépend pas de l'interprétation des signes.
        ("MUL", MASK, MASK, 1),
        ("MULH", 1 << 16, 1 << 16, 1),
        ("MULH", -1, -1, 0),
        ("MULH", MOST_NEGATIVE, MOST_NEGATIVE, 1 << (XLEN - 2)),
        ("MULH", -1, 1, MASK),
        # -1 vu comme signé, 2^32-1 vu comme non signé.
        ("MULHSU", -1, MASK, MASK),
        ("MULHU", MASK, MASK, MASK - 1),
        ("MULHU", -1, 1, 0),
    ]

    for operation, a, b, expected in cases:
        result, cycles = await compute(dut, operation, a, b)
        assert result == expected, f"{operation}({a}, {b}) = {result:#x}"
        assert cycles == 0, f"{operation} doit rester combinatoire"


@cocotb.test()
async def test_divisions(dut):
    await initialise(dut)

    cases = [
        ("DIV", 20, 3, 6),
        ("DIV", -20, 3, as_unsigned(-6)),
        ("DIV", 20, -3, as_unsigned(-6)),
        ("DIV", -20, -3, 6),
        ("REM", 20, 3, 2),
        # Le reste porte le signe du dividende.
        ("REM", -20, 3, as_unsigned(-2)),
        ("REM", 20, -3, 2),
        ("REM", -20, -3, as_unsigned(-2)),
        ("DIVU", 20, 3, 6),
        ("DIVU", MASK, 2, MASK >> 1),
        ("REMU", 20, 3, 2),
        ("REMU", MASK, 2, 1),
        ("DIV", 7, 7, 1),
        ("REM", 7, 7, 0),
    ]

    for operation, a, b, expected in cases:
        result, cycles = await compute(dut, operation, a, b)
        assert result == expected, f"{operation}({a}, {b}) = {result:#x}"
        assert cycles == DIVISION_STEPS, f"{operation} a pris {cycles} cycles"


@cocotb.test()
async def test_division_by_zero(dut):
    """La division par zéro ne piège pas : la spécification tabule le résultat."""
    await initialise(dut)

    for operation, dividend, expected in [
        ("DIV", 17, MASK),
        ("DIV", -17, MASK),
        ("DIVU", 17, MASK),
        ("REM", 17, 17),
        ("REM", -17, as_unsigned(-17)),
        ("REMU", 17, 17),
    ]:
        result, _ = await compute(dut, operation, dividend, 0)
        assert result == expected, f"{operation}({dividend}, 0) = {result:#x}"


@cocotb.test()
async def test_signed_division_overflow(dut):
    """Le quotient de -2^31 par -1 n'est pas représentable : il boucle."""
    await initialise(dut)

    result, _ = await compute(dut, "DIV", MOST_NEGATIVE, -1)
    assert result == MOST_NEGATIVE

    result, _ = await compute(dut, "REM", MOST_NEGATIVE, -1)
    assert result == 0

    # Le débordement ne concerne que la forme signée.
    result, _ = await compute(dut, "DIVU", MOST_NEGATIVE, MASK)
    assert result == 0

    result, _ = await compute(dut, "REMU", MOST_NEGATIVE, MASK)
    assert result == MOST_NEGATIVE


@cocotb.test()
async def test_division_result_is_held_until_retired(dut):
    """Tant que le cœur ne retire pas l'instruction, le résultat reste présenté."""
    await initialise(dut)

    dut.operand_a.value = 100
    dut.operand_b.value = 7
    dut.operation.value = MULDIV_OPERATION["DIV"]
    dut.start.value = 1

    await sample_cycle(dut)
    while dut.busy.value.integer:
        await drive_cycle(dut)
        await sample_cycle(dut)

    for _ in range(3):
        assert dut.busy.value.integer == 0
        assert dut.result.value.integer == 14
        await drive_cycle(dut)
        await sample_cycle(dut)
