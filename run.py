import os
import subprocess
import sys
import tomllib
from argparse import ArgumentParser
from pathlib import Path

from cocotb.runner import check_results_file, get_runner


PROJECT_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(PROJECT_DIR / "tools"))

from assemble import assemble_file  # noqa: E402  (dépend de sys.path ci-dessus)


TARGET_CONFIG = PROJECT_DIR / "config" / "targets.toml"
GENERATOR = PROJECT_DIR / "tools" / "generate.py"
CHECKER = PROJECT_DIR / "tools" / "check_data.py"
CONTROL_SCHEMA = PROJECT_DIR / "tools" / "control_schema.py"
GENERATOR_INPUTS = [
    PROJECT_DIR / "config" / "core.toml",
    PROJECT_DIR / "config" / "isa_layout.toml",
    PROJECT_DIR / "config" / "microarchitecture.toml",
    PROJECT_DIR / "external" / "riscv-opcodes" / "instr_dict.json",
    GENERATOR,
    CHECKER,
    CONTROL_SCHEMA,
    *sorted((PROJECT_DIR / "tools" / "templates").glob("*.tpl")),
]


def load_target_configuration() -> tuple[dict, dict]:
    with TARGET_CONFIG.open("rb") as stream:
        document = tomllib.load(stream)
    return document["targets"], document.get("source_sets", {})


def prepare_generated_files() -> None:
    subprocess.run([sys.executable, str(CHECKER)], cwd=PROJECT_DIR, check=True)
    subprocess.run([sys.executable, str(GENERATOR)], cwd=PROJECT_DIR, check=True)


def build_is_needed(executable: Path, dependencies: list[Path]) -> bool:
    if not executable.exists():
        return True
    executable_time = executable.stat().st_mtime
    return any(path.stat().st_mtime > executable_time for path in dependencies)

def resolve_sources(configuration: dict, source_sets: dict) -> list[Path]:
    """Développe la liste de sources d'une cible.

    Une entrée contenant un séparateur de chemin est un fichier ; toute autre
    entrée nomme un jeu de `[source_sets]`, développé récursivement. L'ordre du
    TOML est conservé et les doublons sont ignorés, ce qui laisse les packages
    SystemVerilog en tête de la liste transmise au compilateur.
    """
    sources: list[Path] = []
    seen: set[Path] = set()

    def add_file(source: str) -> None:
        path = (PROJECT_DIR / source).resolve()

        if not path.is_file():
            raise FileNotFoundError(f"Source RTL introuvable : {path}")

        if path not in seen:
            seen.add(path)
            sources.append(path)

    def add_entries(entries: list[str], expanding: tuple[str, ...]) -> None:
        for entry in entries:
            if "/" in entry:
                add_file(entry)
                continue

            if entry not in source_sets:
                raise KeyError(f"Jeu de sources inconnu : {entry}")
            if entry in expanding:
                cycle = " -> ".join([*expanding, entry])
                raise ValueError(f"Jeux de sources circulaires : {cycle}")

            add_entries(source_sets[entry], (*expanding, entry))

    add_entries(configuration.get("sources", []), ())
    return sources

def resolve_memory_image(source: str) -> Path:
    """Fournit à `$readmemh` une image mémoire prête à charger.

    Les programmes sont écrits en assembleur ; leur image hexadécimale est
    dérivée dans `build/programs`. Un `.hex` déjà présent est passé tel quel.
    """
    path = (PROJECT_DIR / source).resolve()

    if path.suffix != ".s":
        return path

    image = PROJECT_DIR / "build" / "programs" / f"{path.stem}.hex"
    image.parent.mkdir(parents=True, exist_ok=True)
    image.write_text(assemble_file(path))
    return image


def run_target(
    name: str, configuration: dict, source_sets: dict, force_rebuild: bool
) -> None:
    top = configuration["top"]
    sources = resolve_sources(configuration, source_sets)
    build_dir = PROJECT_DIR / "build" / name
    executable = build_dir / top
    dependencies = [*sources, *GENERATOR_INPUTS, TARGET_CONFIG, PROJECT_DIR / "run.py"]

    runner = get_runner("verilator")

    if force_rebuild or build_is_needed(executable, dependencies):
        print(f"\n=== Compilation de {name} ===")
        runner.build(
            sources=sources,
            hdl_toplevel=top,
            build_dir=build_dir,
            always=False,
        )
    else:
        print(f"\n=== Build de {name} déjà à jour ===")

    plusargs = []
    if "program" in configuration:
        plusargs.append(f"+PROGRAM={resolve_memory_image(configuration['program'])}")
    if "data" in configuration:
        plusargs.append(f"+DATA={resolve_memory_image(configuration['data'])}")

    python_path = os.pathsep.join(
        filter(None, [str(PROJECT_DIR), os.environ.get("PYTHONPATH", "")])
    )

    print(f"=== Tests de {name} ===")
    results_file = runner.test(
        hdl_toplevel=top,
        hdl_toplevel_lang="verilog",
        test_module=configuration["test_module"],
        build_dir=build_dir,
        plusargs=plusargs,
        extra_env={"PYTHONPATH": python_path},
    )
    check_results_file(results_file)


def main() -> None:
    targets, source_sets = load_target_configuration()

    parser = ArgumentParser()
    parser.add_argument(
        "target",
        nargs="?",
        default="all",
        choices=[*targets, "all"],
        help="Cible à tester",
    )
    parser.add_argument("--rebuild", action="store_true")
    parser.add_argument("--generate-only", action="store_true")
    arguments = parser.parse_args()

    prepare_generated_files()
    if arguments.generate_only:
        return

    selected = (
        targets
        if arguments.target == "all"
        else {arguments.target: targets[arguments.target]}
    )
    for name, configuration in selected.items():
        run_target(name, configuration, source_sets, arguments.rebuild)


if __name__ == "__main__":
    main()
