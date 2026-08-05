"""Propriétés ISA déduites de la configuration du cœur.

Certaines grandeurs ne sont pas des choix libres : elles découlent de la liste
des extensions. Les déclarer en plus dans un fichier de configuration créerait
une contradiction possible, alors qu'elles se calculent.
"""

COMPRESSED_EXTENSION = "C"
COMPRESSED_INSTRUCTION_BITS = 16


def has_extension(core, letter):
    return letter in core["isa"]["extensions"]


def alignment_bits(core, layout):
    """IALIGN : alignement imposé aux adresses d'instruction.

    Il tombe à seize bits dès qu'une extension peut produire des instructions
    de seize bits, et vaut la largeur d'instruction pleine sinon.
    """
    if has_extension(core, COMPRESSED_EXTENSION):
        return COMPRESSED_INSTRUCTION_BITS

    return layout["isa"]["instruction_bits"]
