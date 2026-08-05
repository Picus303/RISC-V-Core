import cocotb
from cocotb.triggers import Timer

from sim.generated.constants import BRANCH_OPERATION, IALIGN_BYTES


async def check(dut, operation, a, b, target, taken, redirected=None,
                expected_target=None, misaligned=0):
    dut.operation.value = BRANCH_OPERATION[operation]
    dut.a.value = a
    dut.b.value = b
    dut.alu_target.value = target
    await Timer(1, units="ns")

    if redirected is None:
        redirected = taken
    if expected_target is None:
        expected_target = target

    assert dut.branch_taken.value.integer == taken
    assert dut.redirect.value.integer == redirected
    assert dut.target_address.value.integer == expected_target
    assert dut.target_misaligned.value.integer == misaligned


@cocotb.test()
async def test_branch_conditions_and_jump_targets(dut):
    await check(dut, "NONE", 1, 1, 0x100, 0, redirected=0)
    await check(dut, "EQ", 7, 7, 0x100, 1)
    await check(dut, "EQ", 7, 8, 0x100, 0)
    await check(dut, "NE", 7, 8, 0x100, 1)

    # 0xffffffff vaut -1 en signé, mais la plus grande valeur en non signé.
    await check(dut, "LT", 0xFFFFFFFF, 1, 0x100, 1)
    await check(dut, "GE", 0xFFFFFFFF, 1, 0x100, 0)
    await check(dut, "LTU", 0xFFFFFFFF, 1, 0x100, 0)
    await check(dut, "GEU", 0xFFFFFFFF, 1, 0x100, 1)

    # Frontiere signee : INT_MIN est inférieur a INT_MAX, mais son motif
    # binaire est supérieur lorsqu'on compare les deux comme non signes.
    await check(dut, "LT", 0x80000000, 0x7FFFFFFF, 0x100, 1)
    await check(dut, "GE", 0x80000000, 0x7FFFFFFF, 0x100, 0)
    await check(dut, "LTU", 0x80000000, 0x7FFFFFFF, 0x100, 0)
    await check(dut, "GEU", 0x80000000, 0x7FFFFFFF, 0x100, 1)

    await check(dut, "ALWAYS", 0, 0, 0x104, 1)

    # JALR efface le bit 0. 0x105 devient donc la cible alignée 0x104.
    await check(dut, "JALR", 0, 0, 0x105, 1, expected_target=0x104)

    # Effacer le bit 0 ne suffit pas quand IALIGN exige un mot entier ; il
    # suffit en revanche dès qu'une parcelle de deux octets est autorisée.
    await check(
        dut, "JALR", 0, 0, 0x103, 1,
        expected_target=0x102,
        misaligned=1 if IALIGN_BYTES > 2 else 0,
    )
