import json, sys, tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
source = Path(sys.argv[1])

with (ROOT / "config/core.toml").open("rb") as f:
    config = tomllib.load(f)

wanted = [
    n.lower()
    for n in [
        *config["isa"]["implemented_instructions"],
        *config.get("privileged", {}).get("implemented_instructions", []),
    ]
]
data = json.loads(source.read_text())

missing = [n for n in wanted if n not in data]
if missing:
    raise SystemExit(f"Instructions absentes de la source officielle: {missing}")

out = {n: data[n] for n in wanted}
dst = ROOT / "external/riscv-opcodes/instr_dict.json"
dst.write_text(json.dumps(out, indent=2, sort_keys=True) + "\n")

print(f"imported: {dst.relative_to(ROOT)}")
