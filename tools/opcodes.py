"""Accès à la base officielle riscv-opcodes.

Les noms amont ne sont pas ceux de la configuration : le point y devient un
tiret bas, et une instruction dont l'encodage dépend de la largeur des
registres porte un suffixe. `RORI` se nomme ainsi `rori_rv32` sur RV32, mais
`rori` sur RV64. La configuration du cœur reste donc écrite avec les noms nus,
et c'est ce module qui fait la correspondance.
"""

import json
from functools import cache
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATABASE = ROOT / "external" / "riscv-opcodes" / "instr_dict.json"


@cache
def load_opcodes():
    return json.loads(DATABASE.read_text())


def opcode_key(name, xlen):
    """Nom de `name` dans la base officielle, ou None s'il n'y figure pas."""
    opcodes = load_opcodes()
    base = name.lower().replace(".", "_")

    for candidate in (base, f"{base}_rv{xlen}"):
        if candidate in opcodes:
            return candidate

    return None


def find(name, xlen):
    """Encodage officiel de `name`, ou None s'il n'y figure pas."""
    key = opcode_key(name, xlen)
    return load_opcodes()[key] if key is not None else None
