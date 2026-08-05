"""Vérifie la cohérence de la configuration avant toute génération.

Ce contrôle est volontairement séparé de `tools/generate.py` : le générateur
peut alors supposer une configuration valide et rester lisible. Toute règle qui
protège le cœur d'une configuration absurde a sa place ici, pas là-bas.
"""

import tomllib
from pathlib import Path

from control_schema import BOOLEAN_CONTROLS, CONTROL_ENUMS
from isa import alignment_bits
from opcodes import find as find_opcode

ROOT = Path(__file__).resolve().parents[1]

BITS_PER_BYTE = 8
WORD_BITS = 32
PRIVILEGE_MODES = {"M", "S", "U"}
INTERRUPT_SOURCES = ("machine_software", "machine_timer", "machine_external")
COMPARISON_BRANCHES = {"EQ", "NE", "LT", "GE", "LTU", "GEU"}
TRAPPING_SYSTEM_OPERATIONS = {"ECALL", "EBREAK", "MRET"}

# Les barrières n'observent que l'ordre des accès : elles ne produisent aucun
# effet architectural visible dans les registres ou le flot de contrôle.
BARRIER_SYSTEM_OPERATIONS = {"FENCE", "FENCE_I"}


class ConfigurationError(Exception):
    """Configuration incohérente : la génération ne doit pas avoir lieu."""


def require(condition, message):
    if not condition:
        raise ConfigurationError(message)


def load_configuration(name):
    with (ROOT / "config" / name).open("rb") as stream:
        return tomllib.load(stream)


def implemented_instruction_names(core):
    return [
        *core["isa"]["implemented_instructions"],
        *core.get("privileged", {}).get("implemented_instructions", []),
    ]


def check_core(core, layout):
    xlen = core["core"]["xlen"]
    ialign_bytes = alignment_bits(core, layout) // BITS_PER_BYTE
    instruction_bytes = layout["isa"]["instruction_bits"] // BITS_PER_BYTE
    instruction_words = core["core"]["instruction_words"]
    reset_vector = core["core"]["reset_vector"]
    register_count = core["core"]["register_count"]
    register_addr_size = core["core"]["register_addr_size"]

    require(xlen in {32, 64}, "ce cœur prend actuellement en charge RV32 ou RV64")
    require(instruction_words > 0, "la RAM d'instructions doit contenir au moins un mot")
    require(reset_vector % ialign_bytes == 0, "reset_vector doit respecter IALIGN")
    require(
        reset_vector < instruction_words * instruction_bytes,
        "reset_vector doit pointer dans la RAM d'instructions",
    )
    require(register_count > 0, "le cœur doit exposer au moins un registre")
    require(
        register_count <= (1 << register_addr_size),
        "register_addr_size est trop petit pour register_count",
    )
    require(
        0 <= core["core"]["hart_id"] < (1 << xlen),
        "hart_id doit tenir dans XLEN",
    )


def check_memory(core):
    data_width = core["memory"]["data_width"]

    require(
        data_width >= WORD_BITS,
        "le bus de données doit pouvoir transporter un word RISC-V",
    )
    require(
        data_width % BITS_PER_BYTE == 0,
        "la largeur du bus de données doit être un multiple de la taille d'un octet",
    )

    data_bytes = data_width // BITS_PER_BYTE
    require(
        data_bytes & (data_bytes - 1) == 0,
        "le nombre de lanes du bus doit être une puissance de deux",
    )
    require(
        core["memory"]["word_count"] > 0,
        "la RAM de données doit contenir au moins un mot de bus",
    )
    require(
        core["memory"]["response_latency"] >= 1,
        "la latence de la RAM simulée doit être d'au moins un cycle",
    )


def check_extensions(core):
    for extension in core["isa"]["extensions"]:
        require(extension, "un nom d'extension ISA ne peut pas être vide")
        if len(extension) == 1:
            require(
                "A" <= extension.upper() <= "Z",
                f"extension ISA invalide: {extension}",
            )


def check_privilege(core):
    modes = core.get("privileged", {}).get("modes", [])

    require(len(modes) == len(set(modes)), "modes privilegies dupliques")
    require(set(modes) <= PRIVILEGE_MODES, "mode privilegie inconnu")

    if core.get("privileged", {}).get("implemented_instructions"):
        require(
            "M" in modes,
            "les instructions privilegiees actuelles exigent le mode M",
        )

    interrupts = core.get("interrupts", {})
    for name in INTERRUPT_SOURCES:
        implemented = interrupts.get(name, False)
        require(isinstance(implemented, bool), f"{name} doit être booléen")
        if implemented:
            require("M" in modes, f"{name} exige le mode M")


def check_controls(name, specification, core):
    for field, (_, _, values) in CONTROL_ENUMS.items():
        if field in specification:
            require(
                specification[field] in values,
                f"contrôle {field} invalide pour {name}",
            )

    for field in BOOLEAN_CONTROLS:
        if field in specification:
            require(
                isinstance(specification[field], bool),
                f"contrôle {field} non booléen pour {name}",
            )

    if specification.get("register_write"):
        require("writeback" in specification, f"source de writeback manquante: {name}")


def check_control_flow(name, specification):
    branch = specification.get("branch", "NONE")

    if branch in COMPARISON_BRANCHES:
        require(specification["format"] == "B", f"format de branche invalide: {name}")
        require(
            not specification.get("register_write"),
            f"branche avec writeback: {name}",
        )

    if branch == "ALWAYS":
        require(specification["format"] == "J", f"format de JAL invalide: {name}")
        require(
            specification.get("writeback") == "LINK",
            f"lien JAL invalide: {name}",
        )

    if branch == "JALR":
        require(specification["format"] == "I", f"format de JALR invalide: {name}")
        require(
            specification.get("writeback") == "LINK",
            f"lien JALR invalide: {name}",
        )


def check_memory_access(name, specification):
    operation = specification.get("memory_operation", "NONE")

    if operation in {"LOAD", "STORE"}:
        expected_format = "I" if operation == "LOAD" else "S"
        kind = "load" if operation == "LOAD" else "store"

        require(
            specification["format"] == expected_format,
            f"format de {kind} invalide: {name}",
        )
        require(
            specification.get("operand_a") == "RS1",
            f"base de {kind} invalide: {name}",
        )
        require(
            specification.get("operand_b") == "IMMEDIATE",
            f"offset de {kind} invalide: {name}",
        )
        require("memory_size" in specification, f"taille de {kind} manquante: {name}")

    if operation == "LOAD":
        require(
            specification.get("writeback") == "MEMORY",
            f"writeback de load invalide: {name}",
        )
        require(
            specification.get("register_write"),
            f"load sans écriture registre: {name}",
        )

    if operation == "STORE":
        require(
            not specification.get("register_write"),
            f"store avec écriture registre: {name}",
        )
        require(
            "writeback" not in specification,
            f"store avec source de writeback: {name}",
        )

    if specification.get("load_unsigned"):
        require(operation == "LOAD", f"load_unsigned sans load: {name}")


def check_csr_access(name, specification):
    if specification.get("csr_operation", "NONE") == "NONE":
        return

    require(specification["format"] == "CSR", f"format CSR invalide: {name}")
    require(specification.get("writeback") == "CSR", f"writeback CSR invalide: {name}")
    require(
        specification.get("register_write"),
        f"instruction CSR sans writeback registre: {name}",
    )
    require(
        specification.get("memory_operation", "NONE") == "NONE",
        f"instruction CSR avec acces memoire: {name}",
    )
    require(
        specification.get("branch", "NONE") == "NONE",
        f"instruction CSR avec branchement: {name}",
    )


def check_muldiv_operation(name, specification):
    operation = specification.get("muldiv_operation", "NONE")
    writeback = specification.get("writeback")

    if operation == "NONE":
        require(
            writeback != "MULDIV",
            f"{name} attend un résultat de l'unité mul/div sans la solliciter",
        )
        return

    require(specification["format"] == "R", f"format mul/div invalide: {name}")
    require(writeback == "MULDIV", f"writeback mul/div invalide: {name}")
    require(
        specification.get("register_write"),
        f"instruction mul/div sans écriture registre: {name}",
    )
    require(
        specification.get("memory_operation", "NONE") == "NONE",
        f"{name} ne doit pas accéder à la mémoire",
    )
    require(
        specification.get("branch", "NONE") == "NONE",
        f"{name} ne doit pas rediriger le PC",
    )
    require(
        specification.get("csr_operation", "NONE") == "NONE",
        f"{name} ne doit pas être une opération Zicsr",
    )
    require(
        specification.get("system_operation", "NONE") == "NONE",
        f"{name} ne doit pas être une instruction système",
    )


def check_bitmanip_operation(name, specification):
    operation = specification.get("bitmanip_operation", "NONE")
    writeback = specification.get("writeback")

    if operation == "NONE":
        require(
            writeback != "BITMANIP",
            f"{name} attend un résultat de l'unité bitmanip sans la solliciter",
        )
        return

    require(
        specification["format"] in {"R", "I"},
        f"format bitmanip invalide: {name}",
    )
    require(writeback == "BITMANIP", f"writeback bitmanip invalide: {name}")
    require(
        specification.get("register_write"),
        f"instruction bitmanip sans écriture registre: {name}",
    )
    require(
        specification.get("operand_a") == "RS1",
        f"première opérande bitmanip invalide: {name}",
    )
    # Une forme immédiate emprunte le format I, et réciproquement : c'est la
    # provenance de la seconde opérande qui distingue les deux écritures.
    expected_operand_b = "IMMEDIATE" if specification["format"] == "I" else "RS2"
    require(
        specification.get("operand_b", "RS2") in {expected_operand_b, "RS2"},
        f"seconde opérande bitmanip incohérente avec le format: {name}",
    )
    require(
        specification.get("memory_operation", "NONE") == "NONE",
        f"{name} ne doit pas accéder à la mémoire",
    )
    require(
        specification.get("branch", "NONE") == "NONE",
        f"{name} ne doit pas rediriger le PC",
    )
    require(
        specification.get("muldiv_operation", "NONE") == "NONE",
        f"{name} ne doit pas solliciter l'unité mul/div",
    )


def check_system_operation(name, specification, core):
    operation = specification.get("system_operation", "NONE")

    if operation in BARRIER_SYSTEM_OPERATIONS:
        require(
            not specification.get("register_write"),
            f"{name} ne doit pas écrire de registre",
        )
        require(
            specification.get("memory_operation", "NONE") == "NONE",
            f"{name} ne doit pas créer de requête mémoire",
        )
        require(
            specification.get("branch", "NONE") == "NONE",
            f"{name} ne doit pas rediriger le PC",
        )
        require(
            specification.get("csr_operation", "NONE") == "NONE",
            f"{name} ne doit pas être une opération Zicsr",
        )

    if operation in TRAPPING_SYSTEM_OPERATIONS:
        require(specification["format"] == "SYSTEM", f"format SYSTEM invalide: {name}")
        require(
            not specification.get("register_write"),
            f"{name} ne doit pas écrire de registre",
        )
        require(
            specification.get("memory_operation", "NONE") == "NONE",
            f"{name} ne doit pas accéder à la mémoire",
        )
        require(
            specification.get("branch", "NONE") == "NONE",
            f"{name} ne doit pas être un branchement ordinaire",
        )
        require(
            specification.get("csr_operation", "NONE") == "NONE",
            f"{name} ne doit pas être une opération Zicsr",
        )

    if operation == "MRET":
        require(
            name in core.get("privileged", {}).get("implemented_instructions", []),
            "MRET doit rester privilegie",
        )
        require(
            "M" in core.get("privileged", {}).get("modes", []),
            "MRET exige le mode Machine",
        )


def check_instruction(name, core, layout, micro):
    require(name in micro["instructions"], f"microarchitecture manquante: {name}")
    require(
        find_opcode(name, core["core"]["xlen"]) is not None,
        f"riscv-opcodes manquant: {name}",
    )

    specification = micro["instructions"][name]
    require(
        specification["format"] in layout["formats"],
        f"format inconnu: {name}",
    )

    check_controls(name, specification, core)
    check_control_flow(name, specification)
    check_memory_access(name, specification)
    check_csr_access(name, specification)
    check_muldiv_operation(name, specification)
    check_bitmanip_operation(name, specification)
    check_system_operation(name, specification, core)


def check_decoding_order(names, xlen):
    """Interdit qu'une instruction en masque une autre dans le classifier.

    Le décodeur généré est une chaîne de priorité : si deux encodages peuvent
    reconnaître le même mot, seul le premier de la liste sera jamais atteint.
    Le cas légitime est celui d'un encodage plus spécifique qu'un autre — par
    exemple C.EBREAK à l'intérieur de C.ADD — et il doit alors venir en premier.
    """
    for position, name in enumerate(names):
        encoding = find_opcode(name, xlen)
        mask = int(encoding["mask"], 16)
        match = int(encoding["match"], 16)

        for other in names[position + 1:]:
            other_encoding = find_opcode(other, xlen)
            other_mask = int(other_encoding["mask"], 16)
            other_match = int(other_encoding["match"], 16)

            common = mask & other_mask
            if (match ^ other_match) & common:
                continue

            require(
                mask.bit_count() > other_mask.bit_count(),
                f"{name} masque {other} dans le décodeur : l'encodage le plus "
                f"spécifique doit être listé en premier",
            )



def check_compressed_field(name, field):
    require("msb" in field and "lsb" in field, f"champ compressé incomplet: {name}")
    require(field["msb"] >= field["lsb"], f"champ compressé inversé: {name}")

    offset = field.get("offset", 0)
    if offset:
        width = field["msb"] - field["lsb"] + 1
        require(
            offset == (1 << width),
            f"le décalage de {name} doit valoir exactement la portée du champ, "
            f"faute de quoi il demanderait une addition",
        )


def check_compressed_instruction(name, entry, compressed, core, micro, xlen):
    require(
        find_opcode(name, xlen) is not None,
        f"riscv-opcodes manquant pour l'encodage compressé: {name}",
    )

    base = entry.get("base")
    require(base is not None, f"instruction de base manquante: {name}")
    require(
        base in implemented_instruction_names(core),
        f"{name} se décompresse en {base}, qui n'est pas implémentée",
    )

    for role in ("rd", "rs1", "rs2"):
        source = entry.get(role)
        if isinstance(source, str):
            require(
                source in compressed["fields"],
                f"champ compressé inconnu pour {role} de {name}: {source}",
            )
        elif isinstance(source, int):
            require(
                0 <= source < core["core"]["register_count"],
                f"registre hors du banc pour {role} de {name}: {source}",
            )

    for role in entry.get("reserved_when_zero", []):
        require(
            role == "immediate" or role in ("rd", "rs1", "rs2"),
            f"condition réservée inconnue pour {name}: {role}",
        )
        if role != "immediate":
            require(
                isinstance(entry.get(role), str),
                f"{name} ne peut réserver {role} qu'à partir d'un champ",
            )
        else:
            require(
                "immediate" in entry,
                f"{name} réserve un immédiat qu'il ne définit pas",
            )


def check_compressed(compressed, core, layout, micro):
    xlen = core["core"]["xlen"]

    for name, field in compressed.get("fields", {}).items():
        check_compressed_field(name, field)

    instructions = compressed.get("instructions", {})
    for name, entry in instructions.items():
        check_compressed_instruction(name, entry, compressed, core, micro, xlen)

        if "immediate" in entry:
            base_format = layout["formats"][micro["instructions"][entry["base"]]["format"]]
            require(
                "immediate" in base_format,
                f"{name} porte un immédiat que le format de {entry['base']} "
                f"n'accueille pas",
            )

    # L'expanseur est lui aussi une chaîne de priorité.
    check_decoding_order(list(instructions), xlen)


def main():
    core = load_configuration("core.toml")
    layout = load_configuration("isa_layout.toml")
    micro = load_configuration("microarchitecture.toml")
    compressed = load_configuration("compressed.toml")

    check_core(core, layout)
    check_memory(core)
    check_extensions(core)
    check_privilege(core)

    names = implemented_instruction_names(core)
    require(len(names) == len(set(names)), "instruction déclarée deux fois")

    for name in names:
        check_instruction(name, core, layout, micro)

    check_decoding_order(names, core["core"]["xlen"])
    check_compressed(compressed, core, layout, micro)

    print(f"OK: {len(names)} instructions")


if __name__ == "__main__":
    main()
