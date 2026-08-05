import math
import tomllib
from pathlib import Path

from control_schema import BOOLEAN_CONTROLS, CONTROL_DEFAULTS, CONTROL_ENUMS
from isa import alignment_bits
from opcodes import find as find_opcode

ROOT = Path(__file__).resolve().parents[1]
TEMPLATES = ROOT / "tools" / "templates"
LF = chr(10)


def join_lines(*lines):
    return LF.join(lines)


def join_blocks(blocks):
    return (LF * 2).join(blocks)


def load_template(template_name):
    return (TEMPLATES / template_name).read_text()


def render_template(template_name, **values):
    content = load_template(template_name)
    for key, value in values.items():
        content = content.replace(f"@{key}@", str(value))
    return content


def load_toml(name):
    with (ROOT / "config" / name).open("rb") as file:
        return tomllib.load(file)


def write(path, content):
    path = ROOT / path
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists() or path.read_text() != content:
        path.write_text(content)
        print("generated:", path.relative_to(ROOT))


def encoding_width(count):
    return max(1, math.ceil(math.log2(max(2, count))))


def render_enum(items, prefix="        "):
    width = encoding_width(len(items))
    lines = []
    for index, item in enumerate(items):
        suffix = "," if index < len(items) - 1 else ""
        lines.append(f"{prefix}{item} = {width}'d{index}{suffix}")
    return width, join_lines(*lines)


def render_control_enums():
    blocks = []
    for _, (type_name, enum_prefix, values) in CONTROL_ENUMS.items():
        width, body = render_enum([f"{enum_prefix}_{value}" for value in values])
        logic_type = "logic" if width == 1 else f"logic [{width - 1}:0]"
        blocks.append(
            join_lines(
                f"    typedef enum {logic_type} {{",
                body,
                f"    }} {type_name};",
            )
        )
    return join_blocks(blocks)


def render_control_fields():
    return join_lines(
        *[
            f"        {type_name} {field_name};"
            for field_name, (type_name, _, _) in CONTROL_ENUMS.items()
        ]
    )


def control_assignments(spec, prefix="                "):
    values = {**CONTROL_DEFAULTS, **spec}
    lines = []
    for field_name, (_, enum_prefix, _) in CONTROL_ENUMS.items():
        lines.append(
            f"{prefix}control.{field_name} = "
            f"cpu_config_pkg::{enum_prefix}_{values[field_name]};"
        )
    for field_name in BOOLEAN_CONTROLS:
        bit = 1 if values[field_name] else 0
        lines.append(f"{prefix}control.{field_name} = 1'b{bit};")
    return join_lines(*lines)


def immediate_expr(spec, xlen):
    assigns = []
    for part in spec["parts"]:
        source_msb = part["source_msb"]
        source_lsb = part["source_lsb"]
        destination_lsb = part["destination_lsb"]
        width = source_msb - source_lsb + 1
        destination_msb = destination_lsb + width - 1
        lhs = (
            f"value[{destination_msb}:{destination_lsb}]"
            if width > 1
            else f"value[{destination_lsb}]"
        )
        rhs = (
            f"encoded_instruction[{source_msb}:{source_lsb}]"
            if width > 1
            else f"encoded_instruction[{source_msb}]"
        )
        assigns.append(f"        {lhs} = {rhs};")

    highest_bit = max(
        part["destination_lsb"] + part["source_msb"] - part["source_lsb"]
        for part in spec["parts"]
    )
    if spec.get("signed") and highest_bit < xlen - 1:
        assigns.append(
            "        "
            f"value[{xlen - 1}:{highest_bit + 1}] = "
            f"{{{xlen - 1 - highest_bit}{{encoded_instruction[{spec['sign_source']}]}}}};"
        )
    return join_lines(*assigns)


def render_instruction_fields(layout):
    ports = []
    assigns = []
    for name, spec in layout["fields"].items():
        width = spec["msb"] - spec["lsb"] + 1
        ports.append(f"    output logic [{width - 1}:0] {name}")
        assigns.append(f"    assign {name} = instruction[{spec['msb']}:{spec['lsb']}];")

    rendered_ports = join_lines(*[f"{port}," for port in ports[:-1]], ports[-1])
    return render_template(
        "instruction_fields.sv.tpl",
        ports=rendered_ports,
        assigns=join_lines(*assigns),
    )


def render_instruction_classifier(names, micro, xlen):
    cases = []
    for name in names:
        opcode = find_opcode(name, xlen)
        spec = micro["instructions"][name]
        cases.append(
            render_template(
                "instruction_classifier_case.sv.tpl",
                mask=f"{int(opcode['mask'], 16):08x}",
                match=f"{int(opcode['match'], 16):08x}",
                name=name,
                format=spec["format"],
            ).rstrip()
        )

    return render_template("instruction_classifier.sv.tpl", cases=join_lines(*cases))


def render_immediate_decoder(layout, xlen):
    blocks = []
    selectors = []
    for name, spec in layout["immediates"].items():
        blocks.append(
            render_template(
                "immediate_function.sv.tpl",
                name=name,
                assigns=immediate_expr(spec, xlen),
            ).rstrip()
        )
        selectors.append(
            f"            isa_pkg::FORMAT_{name}: immediate = decode_{name}(instruction);"
        )

    return render_template(
        "immediate_decoder.sv.tpl",
        functions=join_blocks(blocks),
        selectors=join_lines(*selectors),
    )


def render_control_decoder(names, micro):
    cases = []
    for name in names:
        spec = micro["instructions"][name]
        cases.append(
            render_template(
                "control_case.sv.tpl",
                name=name,
                assignments=control_assignments(spec),
            ).rstrip()
        )

    return render_template(
        "control_decoder.sv.tpl",
        defaults=control_assignments({}, prefix="        "),
        cases=join_lines(*cases),
    )


def render_isa_package(layout, formats, ids, ialign_bits):
    _, format_body = render_enum(formats)
    _, id_body = render_enum(ids)
    format_width = encoding_width(len(formats))
    id_width = encoding_width(len(ids))

    return render_template(
        "isa_pkg.sv.tpl",
        instruction_bits=layout["isa"]["instruction_bits"],
        ialign_bits=ialign_bits,
        format_width=format_width - 1,
        format_body=format_body,
        id_width=id_width - 1,
        id_body=id_body,
    )


def render_cpu_config_package(core, xlen):
    return render_template(
        "cpu_config_pkg.sv.tpl",
        xlen=xlen,
        instruction_words=core["core"]["instruction_words"],
        data_width=core["memory"]["data_width"],
        data_memory_words=core["memory"]["word_count"],
        data_memory_latency=core["memory"]["response_latency"],
        register_addr_size=core["core"]["register_addr_size"],
        register_count=core["core"]["register_count"],
        hart_id=core["core"]["hart_id"],
        has_machine_software_interrupt=(
            "1'b1"
            if core.get("interrupts", {}).get("machine_software", False)
            else "1'b0"
        ),
        has_machine_timer_interrupt=(
            "1'b1"
            if core.get("interrupts", {}).get("machine_timer", False)
            else "1'b0"
        ),
        has_machine_external_interrupt=(
            "1'b1"
            if core.get("interrupts", {}).get("machine_external", False)
            else "1'b0"
        ),
        misa_value=f"{misa_value(core['isa']['extensions'], xlen):0{xlen // 4}x}",
        reset_vector=f"{core['core']['reset_vector']:08x}",
        control_enums=render_control_enums(),
        control_fields=render_control_fields(),
    )


def misa_value(extensions, xlen):
    """Construit misa a partir des extensions nommees par une seule lettre.

    Les extensions multi-lettres, telles que Zicsr, ne possedent pas de bit
    dans misa et sont donc volontairement ignorees ici.
    """
    mxl = {32: 1, 64: 2}[xlen]
    extension_bits = 0
    for extension in extensions:
        if len(extension) == 1:
            extension_bits |= 1 << (ord(extension.upper()) - ord("A"))
    return (mxl << (xlen - 2)) | extension_bits


def implemented_instruction_names(core):
    return [
        *core["isa"]["implemented_instructions"],
        *core.get("privileged", {}).get("implemented_instructions", []),
    ]


def render_sim_constants(core, layout, xlen, names, ialign_bits):
    instruction_ids = ", ".join(
        repr(name) + ": " + str(index + 1) for index, name in enumerate(names)
    )

    control_constants = []
    for _, (type_name, _, values) in CONTROL_ENUMS.items():
        constant_name = type_name.removesuffix("_t").upper()
        encoded = {value: index for index, value in enumerate(values)}
        control_constants.append(f"{constant_name}={encoded!r}")

    return render_template(
        "sim_constants.py.tpl",
        xlen=xlen,
        ialign_bytes=ialign_bits // 8,
        instruction_bytes=layout["isa"]["instruction_bits"] // 8,
        reset_vector=core["core"]["reset_vector"],
        misa_value=misa_value(core["isa"]["extensions"], xlen),
        instruction_words=core["core"]["instruction_words"],
        data_width=core["memory"]["data_width"],
        data_bytes=core["memory"]["data_width"] // 8,
        data_memory_words=core["memory"]["word_count"],
        data_memory_latency=core["memory"]["response_latency"],
        has_machine_software_interrupt=core.get("interrupts", {}).get(
            "machine_software", False
        ),
        has_machine_timer_interrupt=core.get("interrupts", {}).get(
            "machine_timer", False
        ),
        has_machine_external_interrupt=core.get("interrupts", {}).get(
            "machine_external", False
        ),
        instruction_ids=instruction_ids,
        control_constants=join_lines(*control_constants),
    )



REGISTER_ROLES = ("rd", "rs1", "rs2")


def compressed_register_expression(compressed, source, register_bits):
    """Numéro de registre désigné par un champ compressé.

    Un champ de trois bits ne peut désigner que huit registres consécutifs :
    son décalage se traduit par des bits de poids fort constants, pas par une
    addition.
    """
    if isinstance(source, int):
        return f"{register_bits}'d{source}"

    field = compressed["fields"][source]
    slice_expression = f"compressed[{field['msb']}:{field['lsb']}]"
    offset = field.get("offset", 0)

    if offset == 0:
        return slice_expression

    width = field["msb"] - field["lsb"] + 1
    high_bits = register_bits - width
    return f"{{{high_bits}'d{offset >> width}, {slice_expression}}}"


def immediate_bit_sources(compressed_spec, base_spec):
    """Associe chaque bit de l'instruction produite au bit compressé qui l'alimente.

    La composition traverse la valeur intermédiaire : les bits de l'encodage
    court la reconstituent, puis le format de l'instruction de base dit où
    chacun de ses bits atterrit.
    """
    value_sources = {}
    for part in compressed_spec["parts"]:
        width = part["source_msb"] - part["source_lsb"] + 1
        for offset in range(width):
            value_sources[part["destination_lsb"] + offset] = part["source_lsb"] + offset

    highest_value_bit = max(value_sources)
    sources = {}

    for part in base_spec["parts"]:
        width = part["source_msb"] - part["source_lsb"] + 1
        for offset in range(width):
            value_bit = part["destination_lsb"] + offset
            instruction_bit = part["source_lsb"] + offset

            if value_bit in value_sources:
                sources[instruction_bit] = value_sources[value_bit]
            elif compressed_spec.get("signed") and value_bit > highest_value_bit:
                sources[instruction_bit] = compressed_spec["sign_source"]
            # Les autres bits restent nuls, ce que le match de base assure déjà.

    return sources


def group_bit_runs(sources):
    """Regroupe les bits contigus en tranches, pour un code lisible.

    Deux formes se présentent : une tranche recopiée telle quelle, et la
    réplication d'un même bit de signe sur plusieurs positions.
    """
    runs = []

    for instruction_bit in sorted(sources):
        source_bit = sources[instruction_bit]

        if runs:
            start, source, length, kind = runs[-1]
            if instruction_bit == start + length:
                if kind in (None, "slice") and source_bit == source + length:
                    runs[-1] = (start, source, length + 1, "slice")
                    continue
                if kind in (None, "repeat") and source_bit == source:
                    runs[-1] = (start, source, length + 1, "repeat")
                    continue

        runs.append((instruction_bit, source_bit, 1, None))

    return runs


def render_immediate_assignments(sources, prefix):
    lines = []

    for start, source, length, kind in group_bit_runs(sources):
        if length == 1:
            lines.append(f"{prefix}instruction[{start}] = compressed[{source}];")
        elif kind == "repeat":
            lines.append(
                f"{prefix}instruction[{start + length - 1}:{start}] = "
                f"{{{length}{{compressed[{source}]}}}};"
            )
        else:
            lines.append(
                f"{prefix}instruction[{start + length - 1}:{start}] = "
                f"compressed[{source + length - 1}:{source}];"
            )

    return lines


def reserved_condition(entry, compressed):
    """Expression vraie quand l'encodage tombe dans un cas réservé."""
    tests = []

    for role in entry.get("reserved_when_zero", []):
        if role == "immediate":
            bits = []
            for part in entry["immediate"]["parts"]:
                if part["source_msb"] == part["source_lsb"]:
                    bits.append(f"compressed[{part['source_msb']}]")
                else:
                    bits.append(f"compressed[{part['source_msb']}:{part['source_lsb']}]")
            tests.append(f"({{{', '.join(bits)}}} == '0)")
        else:
            field = compressed["fields"][entry[role]]
            tests.append(f"(compressed[{field['msb']}:{field['lsb']}] == '0)")

    return " || ".join(tests) if tests else "1'b0"


def render_compressed_expander(compressed, layout, micro, core, xlen):
    register_bits = core["core"]["register_addr_size"]
    compressed_bits = max(
        int(find_opcode(name, xlen)["mask"], 16).bit_length()
        for name in compressed["instructions"]
    )
    compressed_bits = 16 if compressed_bits <= 16 else 32
    prefix = " " * 12

    cases = []
    for name, entry in compressed["instructions"].items():
        encoding = find_opcode(name, xlen)
        base = find_opcode(entry["base"], xlen)
        base_format = layout["formats"][micro["instructions"][entry["base"]]["format"]]

        lines = [f"{prefix}instruction = 32'h{int(base['match'], 16):08x};"]

        for role in REGISTER_ROLES:
            if role not in entry:
                continue
            field = layout["fields"][role]
            expression = compressed_register_expression(
                compressed, entry[role], register_bits
            )
            lines.append(
                f"{prefix}instruction[{field['msb']}:{field['lsb']}] = {expression};"
            )

        if "immediate" in entry:
            immediate_name = base_format["immediate"]
            lines.extend(
                render_immediate_assignments(
                    immediate_bit_sources(
                        entry["immediate"], layout["immediates"][immediate_name]
                    ),
                    prefix,
                )
            )

        lines.append(
            f"{prefix}illegal_instruction = {reserved_condition(entry, compressed)};"
        )

        cases.append(
            render_template(
                "compressed_case.sv.tpl",
                width=compressed_bits,
                mask=f"{int(encoding['mask'], 16):0{compressed_bits // 4}x}",
                match=f"{int(encoding['match'], 16):0{compressed_bits // 4}x}",
                assignments=join_lines(*lines),
            ).rstrip()
        )

    return render_template(
        "compressed_expander.sv.tpl",
        compressed_bits=compressed_bits,
        cases=join_lines(*cases),
    )


def main():
    core = load_toml("core.toml")
    layout = load_toml("isa_layout.toml")
    micro = load_toml("microarchitecture.toml")
    compressed = load_toml("compressed.toml")

    xlen = core["core"]["xlen"]
    ialign_bits = alignment_bits(core, layout)
    names = implemented_instruction_names(core)
    formats = ["FORMAT_INVALID", *["FORMAT_" + name for name in layout["formats"]]]
    ids = ["INSN_ILLEGAL", *["INSN_" + name for name in names]]

    write(
        Path("rtl/generated/isa_pkg.sv"),
        render_isa_package(layout, formats, ids, ialign_bits),
    )
    write(Path("rtl/generated/cpu_config_pkg.sv"), render_cpu_config_package(core, xlen))
    write(Path("rtl/generated/instruction_fields.sv"), render_instruction_fields(layout))
    write(
        Path("rtl/generated/instruction_classifier.sv"),
        render_instruction_classifier(names, micro, xlen),
    )
    write(Path("rtl/generated/immediate_decoder.sv"), render_immediate_decoder(layout, xlen))
    write(Path("rtl/generated/control_decoder.sv"), render_control_decoder(names, micro))
    write(
        Path("sim/generated/constants.py"),
        render_sim_constants(core, layout, xlen, names, ialign_bits),
    )
    write(
        Path("rtl/generated/compressed_expander.sv"),
        render_compressed_expander(compressed, layout, micro, core, xlen),
    )
    write(Path("sim/generated/__init__.py"), "")


if __name__ == "__main__":
    main()
