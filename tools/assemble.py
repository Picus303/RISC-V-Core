"""Assembleur minimal pour les programmes de test du cœur.

Aucun encodage n'est écrit en dur : les bits fixes de chaque instruction
viennent d'`external/riscv-opcodes/instr_dict.json`, et la position des champs
de `config/isa_layout.toml`. Une instruction ajoutée à la configuration du cœur
devient donc assemblable sans toucher à ce fichier.

Syntaxe acceptée :

    boucle:                     # les étiquettes et commentaires sont libres
        addi  x1, zero, 5
        lw    a0, 8(sp)
        beq   x1, x2, boucle
        csrrw x1, mstatus, x2
        fence rw, rw
        .word 0xdeadbeef
        .half 0x8000            # une parcelle brute de seize bits

Une opérande immédiate est la valeur telle que le décodeur du cœur la
reconstruit, à une exception près : pour le format U (LUI, AUIPC) c'est le champ
de vingt bits, comme dans l'assembleur GNU. Les cibles de branchement et de saut
s'écrivent au choix comme une étiquette ou comme un déplacement signé.
"""

import re
import tomllib
from argparse import ArgumentParser
from functools import cache
from pathlib import Path

from opcodes import find as find_opcode

ROOT = Path(__file__).resolve().parents[1]

BITS_PER_BYTE = 8
COMPRESSED_SELECTOR = 0b11

# L'ordre des opérandes est une convention d'écriture de l'assembleur : il ne
# se déduit pas des données d'encodage officielles.
OPERAND_ORDER = {
    "R": ("rd", "rs1", "rs2"),
    "I": ("rd", "rs1", "immediate"),
    "S": ("rs2", "immediate", "rs1"),
    "B": ("rs1", "rs2", "immediate"),
    "U": ("rd", "immediate"),
    "J": ("rd", "immediate"),
    "CSR": ("rd", "csr", "rs1"),
    "SYSTEM": (),
}

# Les accès mémoire s'écrivent « registre, déplacement(base) » quel que soit
# leur format d'encodage.
MEMORY_OPERAND_ORDER = {
    "I": ("rd", "immediate", "rs1"),
    "S": ("rs2", "immediate", "rs1"),
}

# Les cibles de branchement sont relatives au PC de l'instruction elle-même.
PC_RELATIVE_FORMATS = frozenset({"B", "J"})

# Rôle occupé par chaque champ variable de la base officielle. Tout champ non
# nommé ici transporte l'immédiat, quel que soit son nom amont : `imm12`,
# `jimm20`, `shamtw`, `bimm12hi`…
VARIABLE_FIELD_ROLES = {
    "rd": "rd",
    "rs1": "rs1",
    "rs2": "rs2",
    "csr": "csr",
    # Les formes immédiates de Zicsr logent zimm dans le champ rs1.
    "zimm5": "rs1",
}

REGISTER_NAMES = {
    "zero": 0, "ra": 1, "sp": 2, "gp": 3, "tp": 4,
    "t0": 5, "t1": 6, "t2": 7,
    "s0": 8, "fp": 8, "s1": 9,
    "a0": 10, "a1": 11, "a2": 12, "a3": 13,
    "a4": 14, "a5": 15, "a6": 16, "a7": 17,
    "s2": 18, "s3": 19, "s4": 20, "s5": 21, "s6": 22,
    "s7": 23, "s8": 24, "s9": 25, "s10": 26, "s11": 27,
    "t3": 28, "t4": 29, "t5": 30, "t6": 31,
}

# Bits de FENCE : ils décrivent un ordonnancement mémoire que ce cœur ignore,
# mais l'encodage doit rester exact.
FENCE_ORDERING_BITS = {"i": 8, "o": 4, "r": 2, "w": 1}
FENCE_PREDECESSOR_LSB = 24
FENCE_SUCCESSOR_LSB = 20

LABEL_PATTERN = re.compile(r"^([A-Za-z_.$][\w.$]*):")
OFFSET_PATTERN = re.compile(r"^(.*)\(([^()]+)\)$")
CSR_DEFINITION_PATTERN = re.compile(r"CSR_(\w+)\s*=\s*12'h([0-9a-fA-F]+)")


class AssemblyError(Exception):
    """Erreur de syntaxe ou d'encodage, localisée dans le fichier source."""


@cache
def load_configuration(name):
    with (ROOT / "config" / name).open("rb") as stream:
        return tomllib.load(stream)


@cache
def load_csr_names():
    """Relit les adresses de CSR depuis `csr_pkg.sv`.

    Ces adresses sont imposées par l'architecture privilégiée et le package
    SystemVerilog en est la référence ; les redéclarer ici créerait une seconde
    source de vérité qui finirait par diverger.
    """
    source = (ROOT / "rtl" / "core" / "csr_pkg.sv").read_text()
    return {
        name.lower(): int(address, 16)
        for name, address in CSR_DEFINITION_PATTERN.findall(source)
    }


def instruction_word_bits():
    return load_configuration("isa_layout.toml")["isa"]["instruction_bits"]


def register_width():
    return load_configuration("core.toml")["core"]["xlen"]


def lookup_encoding(mnemonic):
    encoding = find_opcode(mnemonic, register_width())

    if encoding is None:
        raise AssemblyError(f"instruction inconnue : {mnemonic}")

    return encoding


def microarchitecture_specification(mnemonic):
    micro = load_configuration("microarchitecture.toml")["instructions"]
    name = mnemonic.upper().replace(".", "_")

    for candidate in (name, f"{name}_RV{register_width()}"):
        if candidate in micro:
            return micro[candidate]

    raise AssemblyError(
        f"instruction absente de config/microarchitecture.toml : {mnemonic}"
    )


def encoded_size(encoding):
    """Deux octets pour une instruction compressée, quatre sinon."""
    if int(encoding["match"], 16) & COMPRESSED_SELECTOR != COMPRESSED_SELECTOR:
        return 2
    return instruction_word_bits() // BITS_PER_BYTE


def parse_integer(text, description):
    try:
        return int(text, 0)
    except ValueError as error:
        raise AssemblyError(f"{description} invalide : {text}") from error


def parse_register(text):
    name = text.strip().lower()

    if name in REGISTER_NAMES:
        return REGISTER_NAMES[name]

    if name.startswith("x") and name[1:].isdigit():
        number = int(name[1:])
        count = load_configuration("core.toml")["core"]["register_count"]
        if number >= count:
            raise AssemblyError(f"registre hors du banc : {text}")
        return number

    raise AssemblyError(f"registre inconnu : {text}")


def parse_csr(text):
    name = text.strip().lower()

    if name in load_csr_names():
        return load_csr_names()[name]

    return parse_integer(text, "adresse de CSR")


def split_operands(text):
    """Découpe la liste d'opérandes en préservant la forme `déplacement(base)`.

    La forme `8(sp)` fournit deux rôles d'un coup, l'immédiat et le registre de
    base, quelle que soit sa position dans la ligne.
    """
    operands = []

    for field in [part.strip() for part in text.split(",") if part.strip()]:
        match = OFFSET_PATTERN.match(field)
        if match:
            operands.append(("immediate", match.group(1).strip()))
            operands.append(("rs1", match.group(2).strip()))
        else:
            operands.append((None, field))

    return operands


def written_roles(mnemonic, format_name, memory_operation):
    """Rôles à écrire pour cette instruction, dans l'ordre d'écriture.

    Le format donne l'ordre ; les champs variables de l'encodage disent
    lesquels existent réellement. Les opérations unaires de Zbb empruntent
    ainsi le format I sans porter d'immédiat, leur champ étant figé.
    """
    if memory_operation != "NONE":
        order = MEMORY_OPERAND_ORDER[format_name]
    else:
        order = OPERAND_ORDER[format_name]

    encoded = {
        VARIABLE_FIELD_ROLES.get(field, "immediate")
        for field in lookup_encoding(mnemonic)["variable_fields"]
    }
    return tuple(role for role in order if role in encoded)


def bind_operands(mnemonic, specification, text):
    """Associe chaque opérande écrite au rôle qu'elle occupe dans l'encodage."""
    format_name = specification["format"]
    memory_operation = specification.get("memory_operation", "NONE")

    # Une instruction système s'écrit seule : ses champs sont figés par
    # l'encodage, même quand celui-ci emprunte un format à opérandes.
    if not text.strip() and specification.get("system_operation", "NONE") != "NONE":
        return {}

    order = written_roles(mnemonic, format_name, memory_operation)

    bound = {}
    unassigned = []

    for role, value in split_operands(text):
        if role is None:
            unassigned.append(value)
        elif role in bound:
            raise AssemblyError(f"rôle {role} fourni deux fois : {mnemonic}")
        else:
            bound[role] = value

    remaining = [role for role in order if role not in bound]

    if len(unassigned) != len(remaining):
        expected = ", ".join(order) if order else "aucune opérande"
        raise AssemblyError(
            f"{mnemonic} attend {expected} ; reçu {len(unassigned) + len(bound)} "
            f"opérande(s)"
        )

    bound.update(zip(remaining, unassigned))
    return bound


def encode_immediate(specification, value):
    """Inverse exact de la description de `[immediates]` dans isa_layout."""
    word = 0

    for part in specification["parts"]:
        width = part["source_msb"] - part["source_lsb"] + 1
        chunk = (value >> part["destination_lsb"]) & ((1 << width) - 1)
        word |= chunk << part["source_lsb"]

    return word


def decode_immediate(specification, word, xlen):
    """Reproduit ce que le décodeur matériel reconstruit, pour vérification."""
    value = 0

    for part in specification["parts"]:
        width = part["source_msb"] - part["source_lsb"] + 1
        chunk = (word >> part["source_lsb"]) & ((1 << width) - 1)
        value |= chunk << part["destination_lsb"]

    if specification.get("signed"):
        highest = max(
            part["destination_lsb"] + part["source_msb"] - part["source_lsb"]
            for part in specification["parts"]
        )
        if value & (1 << highest):
            value -= 1 << (highest + 1)

    return value & ((1 << xlen) - 1)


def place_immediate(format_name, value, mnemonic, fixed_bits):
    layout = load_configuration("isa_layout.toml")
    immediate_name = layout["formats"][format_name].get("immediate")

    if immediate_name is None:
        raise AssemblyError(f"{mnemonic} n'accepte pas d'immédiat")

    specification = layout["immediates"][immediate_name]
    xlen = register_width()

    # Le format U s'écrit comme dans l'assembleur GNU : l'opérande est le champ
    # de vingt bits, que le décodeur replacera en position 31:12.
    if format_name == "U":
        if not 0 <= value < (1 << 20):
            raise AssemblyError(
                f"{mnemonic} attend un champ de vingt bits non signé : {value}"
            )
        value <<= 12

    word = encode_immediate(specification, value)

    # Les décalages immédiats n'occupent qu'une partie du champ du format : le
    # reste appartient à l'encodage lui-même. Un immédiat qui déborde sur ces
    # bits fixes décrirait une autre instruction.
    if word & fixed_bits:
        raise AssemblyError(
            f"immédiat hors du champ variable de {mnemonic} : {value}"
        )

    if decode_immediate(specification, word, xlen) != value & ((1 << xlen) - 1):
        raise AssemblyError(
            f"immédiat non représentable dans le format {format_name} : {value}"
        )

    return word


def place_field(field_name, value):
    field = load_configuration("isa_layout.toml")["fields"][field_name]
    width = field["msb"] - field["lsb"] + 1

    if not 0 <= value < (1 << width):
        raise AssemblyError(f"champ {field_name} hors limites : {value}")

    return value << field["lsb"]


def encode_fence(text):
    """Encode les ensembles d'ordonnancement `pred` et `succ` de FENCE."""
    parts = [part.strip().lower() for part in text.split(",") if part.strip()]

    if len(parts) != 2:
        raise AssemblyError("fence attend deux ensembles, par exemple : fence rw, rw")

    word = 0
    for part, lsb in zip(parts, (FENCE_PREDECESSOR_LSB, FENCE_SUCCESSOR_LSB)):
        bits = 0
        for letter in part:
            if letter not in FENCE_ORDERING_BITS:
                raise AssemblyError(f"ordonnancement fence inconnu : {letter}")
            bits |= FENCE_ORDERING_BITS[letter]
        word |= bits << lsb

    return word



def bit_field(word, msb, lsb):
    return (word >> lsb) & ((1 << (msb - lsb + 1)) - 1)


def compressed_entry(mnemonic):
    """Description de décompression de `mnemonic`, ou None s'il est pleine largeur."""
    name = mnemonic.upper().replace(".", "_")
    return load_configuration("compressed.toml")["instructions"].get(name)


def compressed_field(name):
    return load_configuration("compressed.toml")["fields"][name]


def compressed_written_roles(entry, base_specification):
    """Rôles que l'écriture doit fournir, dans l'ordre.

    Les registres figés par l'encodage ne s'écrivent pas, et deux rôles qui
    partagent un même champ ne s'écrivent qu'une fois : c'est ce qui donne
    `c.addi rd, imm` là où la forme pleine largeur demande `addi rd, rd, imm`.
    """
    format_name = base_specification["format"]
    memory_operation = base_specification.get("memory_operation", "NONE")

    if memory_operation != "NONE":
        order = MEMORY_OPERAND_ORDER[format_name]
    else:
        order = OPERAND_ORDER[format_name]

    roles = []
    seen_fields = set()

    for role in order:
        if role == "immediate":
            if "immediate" in entry:
                roles.append(role)
            continue

        source = entry.get(role)
        if not isinstance(source, str) or source in seen_fields:
            continue

        seen_fields.add(source)
        roles.append(role)

    return tuple(roles)


def place_compressed_register(field_name, number, mnemonic):
    field = compressed_field(field_name)
    offset = field.get("offset", 0)
    width = field["msb"] - field["lsb"] + 1

    if not offset <= number < offset + (1 << width):
        raise AssemblyError(
            f"{mnemonic} ne peut désigner que x{offset} à "
            f"x{offset + (1 << width) - 1} : reçu x{number}"
        )

    return (number - offset) << field["lsb"]


def encode_compressed(mnemonic, entry, operands, address, labels):
    encoding = lookup_encoding(mnemonic)
    word = int(encoding["match"], 16)

    base_specification = microarchitecture_specification(entry["base"])
    order = compressed_written_roles(entry, base_specification)

    bound = {}
    unassigned = []

    for role, value in split_operands(operands):
        if role is None:
            unassigned.append(value)
        elif role == "rs1" and isinstance(entry.get("rs1"), int):
            # La forme `déplacement(base)` peut nommer un registre que
            # l'encodage fige déjà : on se contente alors de le vérifier.
            if parse_register(value) != entry["rs1"]:
                raise AssemblyError(
                    f"{mnemonic} accède par x{entry['rs1']}, pas par {value}"
                )
        else:
            bound[role] = value

    remaining = [role for role in order if role not in bound]

    if len(unassigned) != len(remaining):
        expected = ", ".join(order) if order else "aucune opérande"
        raise AssemblyError(f"{mnemonic} attend {expected}")

    bound.update(zip(remaining, unassigned))

    for role, value in bound.items():
        if role == "immediate":
            continue
        word |= place_compressed_register(
            entry[role], parse_register(value), mnemonic
        )

    if "immediate" in bound:
        specification = entry["immediate"]
        if base_specification["format"] in PC_RELATIVE_FORMATS:
            value = resolve_target(bound["immediate"], address, labels)
        else:
            value = parse_integer(bound["immediate"], "immédiat")

        encoded = encode_immediate(specification, value)
        if encoded & int(encoding["mask"], 16):
            raise AssemblyError(
                f"immédiat hors du champ variable de {mnemonic} : {value}"
            )
        if decode_immediate(specification, encoded, register_width()) != (
            value & ((1 << register_width()) - 1)
        ):
            raise AssemblyError(
                f"immédiat non représentable par {mnemonic} : {value}"
            )
        word |= encoded

    # La table décrit aussi les encodages que la spécification réserve : les
    # écrire n'aurait pas de sens, le cœur les refuserait.
    for role in entry.get("reserved_when_zero", []):
        if role == "immediate":
            reserved = all(
                bit_field(word, part["source_msb"], part["source_lsb"]) == 0
                for part in entry["immediate"]["parts"]
            )
        else:
            field = compressed_field(entry[role])
            reserved = bit_field(word, field["msb"], field["lsb"]) == 0

        if reserved:
            raise AssemblyError(
                f"{mnemonic} réserve l'encodage dont {role} est nul"
            )

    return word


def encode_instruction(mnemonic, operands, address, labels):
    entry = compressed_entry(mnemonic)
    if entry is not None:
        return encode_compressed(mnemonic, entry, operands, address, labels)

    encoding = lookup_encoding(mnemonic)
    word = int(encoding["match"], 16)

    if mnemonic.lower() == "fence":
        return word | encode_fence(operands) if operands.strip() else word

    specification = microarchitecture_specification(mnemonic)
    format_name = specification["format"]
    bound = bind_operands(mnemonic, specification, operands)
    fixed_bits = int(encoding["mask"], 16)

    for role, text in bound.items():
        if role == "immediate":
            if format_name in PC_RELATIVE_FORMATS:
                value = resolve_target(text, address, labels)
            else:
                value = parse_integer(text, "immédiat")
            word |= place_immediate(format_name, value, mnemonic, fixed_bits)
        elif role == "csr":
            word |= place_field("csr", parse_csr(text))
        elif role == "rs1" and specification.get("csr_source") == "IMMEDIATE":
            # Les formes CSRRWI/CSRRSI/CSRRCI logent un immédiat de cinq bits
            # dans le champ rs1.
            word |= place_field("rs1", parse_integer(text, "immédiat de CSR"))
        else:
            word |= place_field(role, parse_register(text))

    return word


def resolve_target(text, address, labels):
    """Un branchement s'écrit comme une étiquette ou comme un déplacement."""
    if text in labels:
        return labels[text] - address

    return parse_integer(text, "cible de branchement")


def parse_line(line):
    """Retire commentaire et étiquette, puis renvoie (étiquette, mnémonique, opérandes)."""
    body = line.split("#", 1)[0].strip()
    label = None

    match = LABEL_PATTERN.match(body)
    if match:
        label = match.group(1)
        body = body[match.end():].strip()

    if not body:
        return label, None, ""

    parts = body.split(None, 1)
    return label, parts[0], parts[1] if len(parts) > 1 else ""


# Constantes brutes : un mot entier, ou une seule parcelle.
DATA_DIRECTIVE_SIZES = {
    ".word": None,
    ".half": 2,
}


def statement_size(mnemonic):
    if mnemonic in DATA_DIRECTIVE_SIZES:
        size = DATA_DIRECTIVE_SIZES[mnemonic]
        return size if size is not None else instruction_word_bits() // BITS_PER_BYTE
    return encoded_size(lookup_encoding(mnemonic))


def parse_origin(operands, address):
    """`.org` place la suite du listing à une adresse d'octet donnée."""
    target = parse_integer(operands.strip(), "adresse de .org")

    if target < address:
        raise AssemblyError(
            f".org recule à 0x{target:x} alors que 0x{address:x} est déjà atteint"
        )

    return target


def assemble(text, source_name="<listing>"):
    """Assemble un listing et renvoie l'image mémoire, en octets."""
    statements = []
    labels = {}
    address = 0

    # Première passe : position de chaque instruction, donc des étiquettes.
    for number, line in enumerate(text.splitlines(), start=1):
        try:
            label, mnemonic, operands = parse_line(line)

            if label is not None:
                if label in labels:
                    raise AssemblyError(f"étiquette déjà définie : {label}")
                labels[label] = address

            if mnemonic is None:
                continue

            if mnemonic == ".org":
                address = parse_origin(operands, address)
                continue

            statements.append((number, address, mnemonic, operands))
            address += statement_size(mnemonic)
        except AssemblyError as error:
            raise AssemblyError(f"{source_name}:{number}: {error}") from None

    # Seconde passe : encodage proprement dit.
    image = bytearray()

    for number, address, mnemonic, operands in statements:
        try:
            # Un trou laissé par `.org` reste à zéro, comme la mémoire au reset.
            image += bytes(address - len(image))

            size = statement_size(mnemonic)

            if mnemonic in DATA_DIRECTIVE_SIZES:
                word = parse_integer(operands.strip(), "constante")
            else:
                word = encode_instruction(mnemonic, operands, address, labels)

            image += (word & ((1 << (size * BITS_PER_BYTE)) - 1)).to_bytes(
                size, "little"
            )
        except AssemblyError as error:
            raise AssemblyError(f"{source_name}:{number}: {error}") from None

    return bytes(image)


def format_memory_image(image):
    """Présente l'image en mots, comme l'attend `$readmemh`."""
    word_bytes = instruction_word_bits() // BITS_PER_BYTE
    padding = -len(image) % word_bytes
    image += bytes(padding)

    words = [
        int.from_bytes(image[offset:offset + word_bytes], "little")
        for offset in range(0, len(image), word_bytes)
    ]
    digits = word_bytes * 2

    return "".join(f"{word:0{digits}x}\n" for word in words)


def assemble_file(path):
    path = Path(path)
    return format_memory_image(assemble(path.read_text(), path.name))


def main():
    parser = ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("source", type=Path, help="Listing assembleur à traduire")
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        help="Fichier hexadécimal à écrire ; défaut : sortie standard",
    )
    arguments = parser.parse_args()

    image = assemble_file(arguments.source)

    if arguments.output:
        arguments.output.write_text(image)
    else:
        print(image, end="")


if __name__ == "__main__":
    main()
