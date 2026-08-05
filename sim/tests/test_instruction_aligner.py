"""Aligneur de fetch, dans ses deux configurations.

La configuration à parcelles courtes n'est pas celle du cœur aujourd'hui : ce
banc l'éprouve malgré tout, pour que le comportement à cheval soit acquis avant
d'être activé.
"""

import cocotb
from cocotb.triggers import Timer

from sim.generated.constants import INSTRUCTION_BYTES
from sim.tests.common import SETTLE_DELAY_NS

HALF_MASK = 0xFFFF
FULL_WIDTH_SELECTOR = 0b11


async def align(dut, *, address, word, next_word=0, word_error=0, next_word_error=0):
    dut.address.value = address
    dut.word.value = word
    dut.next_word.value = next_word
    dut.word_error.value = word_error
    dut.next_word_error.value = next_word_error
    await Timer(SETTLE_DELAY_NS, units="ns")


@cocotb.test()
async def test_whole_word_configuration_passes_through(dut):
    """Sans parcelle courte, l'aligneur ne doit rien faire du tout."""
    for address in (0, 2, 4, 0x1000, 0x1002):
        await align(dut, address=address, word=0x12345678, next_word=0xDEADBEEF)
        assert dut.whole_word_instruction.value.integer == 0x12345678
        assert dut.whole_word_error.value.integer == 0

    # La faute du mot suivant ne le concerne jamais.
    await align(dut, address=2, word=0x12345678, next_word_error=1)
    assert dut.whole_word_error.value.integer == 0

    await align(dut, address=0, word=0x12345678, word_error=1)
    assert dut.whole_word_error.value.integer == 1


@cocotb.test()
async def test_split_word_reads_the_addressed_parcel(dut):
    word = 0xBBBBAAAA
    next_word = 0xDDDDCCCC

    # Une instruction pleine largeur qui commence au début du mot.
    await align(dut, address=0, word=word, next_word=next_word)
    assert dut.split_word_instruction.value.integer == word

    # La même, décalée d'une parcelle : elle emprunte au mot suivant.
    await align(dut, address=2, word=word, next_word=next_word)
    assert dut.split_word_instruction.value.integer == 0xCCCCBBBB


@cocotb.test()
async def test_split_word_covers_every_parcel_position(dut):
    """Balayage complet des positions et des tailles d'instruction."""
    word = 0x8FE3_47A9
    next_word = 0x1234_5677

    for address in range(0, 16, 2):
        await align(dut, address=address, word=word, next_word=next_word)

        in_second_parcel = bool((address >> 1) & 1)
        first = (word >> 16) if in_second_parcel else (word & HALF_MASK)
        second = (next_word & HALF_MASK) if in_second_parcel else (word >> 16)
        expected = ((second & HALF_MASK) << 16) | (first & HALF_MASK)

        assert dut.split_word_instruction.value.integer == expected, hex(address)


# À l'adresse 2, c'est la parcelle haute du mot qui commence l'instruction :
# ce sont ses deux bits de poids faible qui en annoncent la taille.
FULL_WIDTH_HIGH_PARCEL = 0x0003_AAAA
SHORT_HIGH_PARCEL = 0x0001_AAAA


@cocotb.test()
async def test_split_word_faults_only_when_the_second_word_is_read(dut):
    """Une parcelle courte ne doit pas hériter de la faute du mot suivant."""
    # Instruction pleine largeur à cheval : la faute du mot suivant compte.
    await align(dut, address=2, word=FULL_WIDTH_HIGH_PARCEL, next_word_error=1)
    instruction = dut.split_word_instruction.value.integer
    assert (instruction & FULL_WIDTH_SELECTOR) == FULL_WIDTH_SELECTOR
    assert dut.split_word_error.value.integer == 1

    # Instruction courte à la même place : le mot suivant n'est pas lu.
    await align(dut, address=2, word=SHORT_HIGH_PARCEL, next_word_error=1)
    instruction = dut.split_word_instruction.value.integer
    assert (instruction & FULL_WIDTH_SELECTOR) != FULL_WIDTH_SELECTOR
    assert dut.split_word_error.value.integer == 0

    # Dans la première parcelle, le mot suivant est déjà dans le mot lu.
    await align(dut, address=0, word=0x0000_0003, next_word_error=1)
    assert dut.split_word_error.value.integer == 0

    # La faute du mot qui porte le PC vaut toujours, quelle que soit la taille.
    for word in (SHORT_HIGH_PARCEL, FULL_WIDTH_HIGH_PARCEL):
        await align(dut, address=2, word=word, word_error=1)
        assert dut.split_word_error.value.integer == 1


@cocotb.test()
async def test_both_configurations_agree_on_aligned_full_width_fetches(dut):
    """Sur un PC aligné sur un mot, les deux configurations coïncident.

    C'est ce qui garantit qu'activer les parcelles courtes ne change rien aux
    programmes déjà écrits en instructions pleine largeur.
    """
    for address in range(0, 32, INSTRUCTION_BYTES):
        await align(dut, address=address, word=0x0BAD_C0DE, next_word=0xFEED_FACE)
        assert (
            dut.split_word_instruction.value.integer
            == dut.whole_word_instruction.value.integer
        )
        assert dut.split_word_error.value.integer == dut.whole_word_error.value.integer
