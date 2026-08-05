"""
Télécharge temporairement le dépôt officiel riscv-opcodes, génère
instr_dict.json, puis copie uniquement ce fichier dans le projet.

Usage :
    python3 tools/update_riscv_opcodes.py
    python3 tools/update_riscv_opcodes.py --extensions rv_i rv32_i rv_zicsr
    python3 tools/update_riscv_opcodes.py --skip-generate

Sans --extensions, les fichiers amont sont deduits de XLEN et de la liste
des extensions declarees dans config/core.toml.
"""

import argparse
import shutil
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path


REPOSITORY_URL = "https://github.com/riscv/riscv-opcodes.git"

# Certaines extensions ratifiees regroupent plusieurs jeux amont et n'ont donc
# pas de fichier a leur nom. B est la reunion de Zba, Zbb et Zbs.
COMPOSITE_EXTENSIONS = {
    "B": ("Zba", "Zbb", "Zbs"),
}

COMPRESSED_EXTENSION = "C"


def run(command: list[str], cwd: Path | None = None) -> None:
    location = f" (dans {cwd})" if cwd else ""
    print(f"+ {' '.join(command)}{location}")
    subprocess.run(command, cwd=cwd, check=True)


def require_command(name: str) -> None:
    if shutil.which(name) is None:
        raise RuntimeError(f"La commande '{name}' est introuvable dans PATH.")


def load_isa_configuration(
    project_root: Path,
) -> tuple[int, list[str], list[str]]:
    with (project_root / "config" / "core.toml").open("rb") as stream:
        configuration = tomllib.load(stream)

    return (
        configuration["core"]["xlen"],
        configuration["isa"]["extensions"],
        configuration.get("privileged", {}).get("modes", []),
    )


def compressed_table_exists(project_root: Path) -> bool:
    return (project_root / "config" / "compressed.toml").is_file()


def resolve_upstream_extensions(
    checkout: Path,
    xlen: int,
    configured_extensions: list[str],
    privileged_modes: list[str],
    include_compressed: bool = False,
) -> list[str]:
    """Associe une extension ISA aux fichiers ratifies de riscv-opcodes.

    Une extension peut avoir une partie commune (`rv_i`) et une partie propre
    a XLEN (`rv32_i`). On ne transmet que les fichiers qui existent reellement
    dans le checkout amont, ce qui convient aussi a Zicsr, uniquement defini
    par `rv_zicsr`.
    """
    extension_directory = checkout / "extensions"
    selected: list[str] = []

    requested = list(configured_extensions)

    # Le decompresseur est genere depuis config/compressed.toml, qui nomme des
    # instructions compressees : leurs encodages officiels sont necessaires des
    # que cette table existe, meme avant que l'extension ne soit activee.
    if include_compressed and COMPRESSED_EXTENSION not in requested:
        requested.append(COMPRESSED_EXTENSION)

    for extension in requested:
        for part in COMPOSITE_EXTENSIONS.get(extension, (extension,)):
            normalized = part.lower()
            candidates = [f"rv_{normalized}", f"rv{xlen}_{normalized}"]
            matches = [
                candidate
                for candidate in candidates
                if (extension_directory / candidate).is_file()
            ]

            if not matches:
                raise RuntimeError(
                    f"aucun fichier riscv-opcodes ratifie pour l'extension "
                    f"{part!r} avec XLEN={xlen}"
                )

            for match in matches:
                if match not in selected:
                    selected.append(match)

    # riscv-opcodes regroupe les instructions privilegiees communes, telles
    # que MRET, SRET et WFI, dans une source distincte des extensions ISA.
    if privileged_modes:
        system_source = "rv_system"
        if not (extension_directory / system_source).is_file():
            raise RuntimeError("fichier riscv-opcodes rv_system introuvable")
        selected.append(system_source)

    return selected


def generate_database(
    destination: Path,
    requested_extensions: list[str] | None,
    xlen: int,
    configured_extensions: list[str],
    privileged_modes: list[str],
    include_compressed: bool,
) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="riscv-opcodes-") as temp_directory:
        checkout = Path(temp_directory) / "riscv-opcodes"

        run([
            "git",
            "clone",
            "--depth",
            "1",
            REPOSITORY_URL,
            str(checkout),
        ])

        extensions = requested_extensions or resolve_upstream_extensions(
            checkout,
            xlen,
            configured_extensions,
            privileged_modes,
            include_compressed,
        )
        print(f"Extensions riscv-opcodes selectionnees : {extensions}")

        # instr_dict.json est produit systématiquement par l'outil Python.
        # Ce n'est pas une cible Makefile distincte.
        run(
            ["uv", "run", "riscv_opcodes", *extensions],
            cwd=checkout,
        )

        generated_file = checkout / "instr_dict.json"
        if not generated_file.is_file():
            raise RuntimeError(
                "riscv-opcodes n'a pas produit instr_dict.json."
            )

        temporary_destination = destination.with_suffix(".json.tmp")
        shutil.copy2(generated_file, temporary_destination)
        temporary_destination.replace(destination)


def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Régénère le fichier instr_dict.json du projet depuis "
            "le dépôt officiel riscv-opcodes."
        )
    )

    parser.add_argument(
        "--output",
        type=Path,
        default=Path("external/riscv-opcodes/instr_dict.json"),
        help="Fichier instr_dict.json à créer ou remplacer.",
    )

    parser.add_argument(
        "--extensions",
        nargs="+",
        default=None,
        help=(
            "Fichiers riscv-opcodes à inclure. Par défaut, ils sont déduits "
            "de config/core.toml."
        ),
    )

    parser.add_argument(
        "--skip-generate",
        action="store_true",
        help="Ne pas lancer tools/generate.py après la mise à jour.",
    )

    return parser.parse_args()


def main() -> int:
    args = parse_arguments()
    project_root = Path(__file__).resolve().parent.parent

    output = args.output
    if not output.is_absolute():
        output = project_root / output

    require_command("git")
    require_command("uv")

    xlen, configured_extensions, privileged_modes = load_isa_configuration(project_root)

    generate_database(
        output,
        args.extensions,
        xlen,
        configured_extensions,
        privileged_modes,
        compressed_table_exists(project_root),
    )
    print(f"\nBase officielle mise à jour : {output}")

    if not args.skip_generate:
        generator = project_root / "tools" / "generate.py"
        if not generator.is_file():
            raise RuntimeError(
                f"Le générateur local est introuvable : {generator}"
            )

        run([sys.executable, str(generator)], cwd=project_root)

    print("\nMise à jour terminée.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except subprocess.CalledProcessError as error:
        print(
            f"\nÉchec de la commande avec le code {error.returncode}.",
            file=sys.stderr,
        )
        raise SystemExit(error.returncode)
    except RuntimeError as error:
        print(f"\nErreur : {error}", file=sys.stderr)
        raise SystemExit(1)
