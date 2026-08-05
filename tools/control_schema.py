"""Shared schema for generated decode controls.

The generator and the configuration checker import this module so that accepted
TOML values and emitted SystemVerilog enums cannot silently drift apart.
"""

CONTROL_ENUMS = {
    # Les trois unités d'exécution décrivent leur opération de la même façon.
    # L'ordre des valeurs fixe leur encodage matériel.
    "alu_operation": (
        "alu_operation_t",
        "ALU",
        ("ADD", "SUB", "AND", "OR", "XOR", "SLL", "SRL", "SRA", "SLT", "SLTU"),
    ),
    "operand_a": ("operand_a_select_t", "OPERAND_A", ("RS1", "PC", "ZERO")),
    "operand_b": ("operand_b_select_t", "OPERAND_B", ("RS2", "IMMEDIATE")),
    "writeback": (
        "writeback_select_t",
        "WRITEBACK",
        ("ALU", "MEMORY", "LINK", "CSR", "MULDIV", "BITMANIP"),
    ),
    # L'unité de manipulation de bits partage les sélecteurs d'opérandes de
    # l'ALU : les formes registre et immédiate d'une même opération ne diffèrent
    # que par `operand_b`.
    "bitmanip_operation": (
        "bitmanip_operation_t",
        "BITMANIP",
        (
            "NONE",
            "SH1ADD",
            "SH2ADD",
            "SH3ADD",
            "ANDN",
            "ORN",
            "XNOR",
            "CLZ",
            "CTZ",
            "CPOP",
            "MAX",
            "MAXU",
            "MIN",
            "MINU",
            "SEXT_B",
            "SEXT_H",
            "ZEXT_H",
            "ROL",
            "ROR",
            "ORC_B",
            "REV8",
            "BCLR",
            "BEXT",
            "BINV",
            "BSET",
        ),
    ),
    "muldiv_operation": (
        "muldiv_operation_t",
        "MULDIV",
        (
            "NONE",
            "MUL",
            "MULH",
            "MULHSU",
            "MULHU",
            "DIV",
            "DIVU",
            "REM",
            "REMU",
        ),
    ),
    "branch": (
        "branch_operation_t",
        "BRANCH",
        ("NONE", "EQ", "NE", "LT", "GE", "LTU", "GEU", "ALWAYS", "JALR"),
    ),
    "memory_operation": (
        "memory_operation_t",
        "MEMORY",
        ("NONE", "LOAD", "STORE"),
    ),
    "memory_size": (
        "memory_size_t",
        "MEMORY_SIZE",
        ("BYTE", "HALF", "WORD"),
    ),
    "system_operation": (
        "system_operation_t",
        "SYSTEM",
        ("NONE", "FENCE", "FENCE_I", "ECALL", "EBREAK", "MRET"),
    ),
    "csr_operation": (
        "csr_operation_t",
        "CSR",
        ("NONE", "WRITE", "SET", "CLEAR"),
    ),
    "csr_source": (
        "csr_source_t",
        "CSR_SOURCE",
        ("RS1", "IMMEDIATE"),
    ),
}

CONTROL_DEFAULTS = {
    "alu_operation": "ADD",
    "operand_a": "RS1",
    "operand_b": "RS2",
    "writeback": "ALU",
    "branch": "NONE",
    "memory_operation": "NONE",
    "memory_size": "WORD",
    "system_operation": "NONE",
    "csr_operation": "NONE",
    "csr_source": "RS1",
    "muldiv_operation": "NONE",
    "bitmanip_operation": "NONE",
    "register_write": False,
    "load_unsigned": False,
}

BOOLEAN_CONTROLS = ("register_write", "load_unsigned")
