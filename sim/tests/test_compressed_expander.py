"""Décompression des instructions de seize bits, vérifiée exhaustivement.

Le modèle de référence est écrit directement d'après les tables de
l'extension C, sans lire `config/compressed.toml` : une erreur de saisie dans
la table ne peut donc pas se retrouver des deux côtés de la comparaison.

Les 65 536 demi-mots possibles sont parcourus, légalité comprise.
"""

import cocotb
from cocotb.triggers import Timer

from sim.tests.common import SETTLE_DELAY_NS

COMPRESSED_VALUES = 1 << 16

# Opcodes des instructions de base, écrits d'après le jeu RV32I.
OP_LOAD = 0x03
OP_IMMEDIATE = 0x13
OP_STORE = 0x23
OP_REGISTER = 0x33
OP_LUI = 0x37
OP_BRANCH = 0x63
OP_JALR = 0x67
OP_JAL = 0x6F

EBREAK = 0x00100073

STACK_POINTER = 2
RETURN_ADDRESS = 1


def bits(value, high, low):
    return (value >> low) & ((1 << (high - low + 1)) - 1)


def sign_extend(value, width):
    return value - (1 << width) if value & (1 << (width - 1)) else value


def short_register(number):
    """Les champs de trois bits ne désignent que x8 à x15."""
    return number + 8


def r_type(funct7, rs2, rs1, funct3, rd, opcode):
    return (
        (funct7 << 25) | (rs2 << 20) | (rs1 << 15)
        | (funct3 << 12) | (rd << 7) | opcode
    )


def i_type(immediate, rs1, funct3, rd, opcode):
    return (
        ((immediate & 0xFFF) << 20) | (rs1 << 15)
        | (funct3 << 12) | (rd << 7) | opcode
    )


def s_type(immediate, rs2, rs1, funct3, opcode):
    return (
        (bits(immediate & 0xFFF, 11, 5) << 25) | (rs2 << 20) | (rs1 << 15)
        | (funct3 << 12) | (bits(immediate & 0xFFF, 4, 0) << 7) | opcode
    )


def b_type(immediate, rs2, rs1, funct3, opcode):
    value = immediate & 0x1FFF
    return (
        (bits(value, 12, 12) << 31) | (bits(value, 10, 5) << 25)
        | (rs2 << 20) | (rs1 << 15) | (funct3 << 12)
        | (bits(value, 4, 1) << 8) | (bits(value, 11, 11) << 7) | opcode
    )


def u_type(immediate, rd, opcode):
    return ((immediate & 0xFFFFF) << 12) | (rd << 7) | opcode


def j_type(immediate, rd, opcode):
    value = immediate & 0x1FFFFF
    return (
        (bits(value, 20, 20) << 31) | (bits(value, 10, 1) << 21)
        | (bits(value, 11, 11) << 20) | (bits(value, 19, 12) << 12)
        | (rd << 7) | opcode
    )


def expand_quadrant_zero(halfword):
    funct3 = bits(halfword, 15, 13)
    rd_short = short_register(bits(halfword, 4, 2))
    rs1_short = short_register(bits(halfword, 9, 7))

    if funct3 == 0b000:
        # C.ADDI4SPN : nzuimm[5:4|9:6|2|3]
        immediate = (
            (bits(halfword, 12, 11) << 4)
            | (bits(halfword, 10, 7) << 6)
            | (bits(halfword, 6, 6) << 2)
            | (bits(halfword, 5, 5) << 3)
        )
        if immediate == 0:
            return None
        return i_type(immediate, STACK_POINTER, 0, rd_short, OP_IMMEDIATE)

    if funct3 in (0b010, 0b110):
        # C.LW et C.SW : uimm[5:3] en 12:10, uimm[2] en 6, uimm[6] en 5
        immediate = (
            (bits(halfword, 12, 10) << 3)
            | (bits(halfword, 6, 6) << 2)
            | (bits(halfword, 5, 5) << 6)
        )
        if funct3 == 0b010:
            return i_type(immediate, rs1_short, 2, rd_short, OP_LOAD)
        return s_type(immediate, rd_short, rs1_short, 2, OP_STORE)

    # Les autres encodages appartiennent aux extensions flottantes ou à RV64.
    return None


def expand_quadrant_one(halfword):
    funct3 = bits(halfword, 15, 13)
    rd = bits(halfword, 11, 7)
    rd_short = short_register(bits(halfword, 9, 7))
    rs2_short = short_register(bits(halfword, 4, 2))

    six_bit_immediate = sign_extend(
        (bits(halfword, 12, 12) << 5) | bits(halfword, 6, 2), 6
    )

    jump_offset = sign_extend(
        (bits(halfword, 12, 12) << 11)
        | (bits(halfword, 11, 11) << 4)
        | (bits(halfword, 10, 9) << 8)
        | (bits(halfword, 8, 8) << 10)
        | (bits(halfword, 7, 7) << 6)
        | (bits(halfword, 6, 6) << 7)
        | (bits(halfword, 5, 3) << 1)
        | (bits(halfword, 2, 2) << 5),
        12,
    )

    branch_offset = sign_extend(
        (bits(halfword, 12, 12) << 8)
        | (bits(halfword, 11, 10) << 3)
        | (bits(halfword, 6, 5) << 6)
        | (bits(halfword, 4, 3) << 1)
        | (bits(halfword, 2, 2) << 5),
        9,
    )

    if funct3 == 0b000:
        # C.ADDI, et C.NOP quand rd vaut zéro.
        return i_type(six_bit_immediate, rd, 0, rd, OP_IMMEDIATE)

    if funct3 == 0b001:
        return j_type(jump_offset, RETURN_ADDRESS, OP_JAL)

    if funct3 == 0b010:
        return i_type(six_bit_immediate, 0, 0, rd, OP_IMMEDIATE)

    if funct3 == 0b011:
        if rd == STACK_POINTER:
            # C.ADDI16SP : nzimm[9|4|6|8:7|5]
            immediate = sign_extend(
                (bits(halfword, 12, 12) << 9)
                | (bits(halfword, 6, 6) << 4)
                | (bits(halfword, 5, 5) << 6)
                | (bits(halfword, 4, 3) << 7)
                | (bits(halfword, 2, 2) << 5),
                10,
            )
            if immediate == 0:
                return None
            return i_type(immediate, STACK_POINTER, 0, STACK_POINTER, OP_IMMEDIATE)

        # C.LUI : nzimm[17|16:12], replacé dans le champ de vingt bits.
        immediate = sign_extend(
            (bits(halfword, 12, 12) << 5) | bits(halfword, 6, 2), 6
        )
        if immediate == 0:
            return None
        return u_type(immediate & 0xFFFFF, rd, OP_LUI)

    if funct3 == 0b100:
        operation = bits(halfword, 11, 10)
        shift_amount = bits(halfword, 6, 2)

        if operation in (0b00, 0b01):
            # Sur RV32, un décalage de plus de trente et une positions
            # n'appartient à aucun encodage valide.
            if bits(halfword, 12, 12):
                return None
            funct7 = 0x20 if operation == 0b01 else 0x00
            return r_type(
                funct7, shift_amount, rd_short, 5, rd_short, OP_IMMEDIATE
            )

        if operation == 0b10:
            return i_type(six_bit_immediate, rd_short, 7, rd_short, OP_IMMEDIATE)

        if bits(halfword, 12, 12):
            # C.SUBW et C.ADDW n'existent que sur RV64.
            return None

        funct7, funct3_register = {
            0b00: (0x20, 0),
            0b01: (0x00, 4),
            0b10: (0x00, 6),
            0b11: (0x00, 7),
        }[bits(halfword, 6, 5)]
        return r_type(
            funct7, rs2_short, rd_short, funct3_register, rd_short, OP_REGISTER
        )

    if funct3 == 0b101:
        return j_type(jump_offset, 0, OP_JAL)

    funct3_branch = 0 if funct3 == 0b110 else 1
    return b_type(branch_offset, 0, rd_short, funct3_branch, OP_BRANCH)


def expand_quadrant_two(halfword):
    funct3 = bits(halfword, 15, 13)
    rd = bits(halfword, 11, 7)
    rs2 = bits(halfword, 6, 2)

    if funct3 == 0b000:
        if bits(halfword, 12, 12):
            return None
        return r_type(0x00, rs2, rd, 1, rd, OP_IMMEDIATE)

    if funct3 == 0b010:
        # C.LWSP : uimm[5|4:2|7:6]
        if rd == 0:
            return None
        immediate = (
            (bits(halfword, 12, 12) << 5)
            | (bits(halfword, 6, 4) << 2)
            | (bits(halfword, 3, 2) << 6)
        )
        return i_type(immediate, STACK_POINTER, 2, rd, OP_LOAD)

    if funct3 == 0b100:
        if bits(halfword, 12, 12) == 0:
            if rs2 == 0:
                if rd == 0:
                    return None
                return i_type(0, rd, 0, 0, OP_JALR)
            return r_type(0x00, rs2, 0, 0, rd, OP_REGISTER)

        if rs2 == 0:
            if rd == 0:
                return EBREAK
            return i_type(0, rd, 0, RETURN_ADDRESS, OP_JALR)
        return r_type(0x00, rs2, rd, 0, rd, OP_REGISTER)

    if funct3 == 0b110:
        # C.SWSP : uimm[5:2|7:6]
        immediate = (
            (bits(halfword, 12, 9) << 2) | (bits(halfword, 8, 7) << 6)
        )
        return s_type(immediate, rs2, STACK_POINTER, 2, OP_STORE)

    return None


def expand(halfword):
    """Instruction pleine largeur équivalente, ou None si l'encodage est invalide."""
    quadrant = halfword & 0b11

    if quadrant == 0b00:
        return expand_quadrant_zero(halfword)
    if quadrant == 0b01:
        return expand_quadrant_one(halfword)
    if quadrant == 0b10:
        return expand_quadrant_two(halfword)

    # Un demi-mot dont les deux bits bas valent 11 n'est pas une instruction
    # compressée : il appartient à un encodage pleine largeur.
    return None


@cocotb.test()
async def test_every_halfword_against_the_specification(dut):
    legal = 0

    for halfword in range(COMPRESSED_VALUES):
        dut.compressed.value = halfword
        await Timer(SETTLE_DELAY_NS, units="ns")

        expected = expand(halfword)
        illegal = dut.illegal_instruction.value.integer

        if expected is None:
            assert illegal == 1, f"{halfword:#06x} devrait être invalide"
            continue

        assert illegal == 0, f"{halfword:#06x} devrait être valide"
        assert dut.instruction.value.integer == expected, (
            f"{halfword:#06x} donne {dut.instruction.value.integer:#010x}, "
            f"attendu {expected:#010x}"
        )
        legal += 1

    # Garde-fou : une chaîne de décodage vide passerait tous les cas invalides.
    assert legal > COMPRESSED_VALUES // 4, f"seulement {legal} encodages reconnus"


@cocotb.test()
async def test_canonical_illegal_instruction(dut):
    """Le demi-mot nul est l'encodage invalide de référence de l'extension."""
    dut.compressed.value = 0
    await Timer(SETTLE_DELAY_NS, units="ns")
    assert dut.illegal_instruction.value.integer == 1
