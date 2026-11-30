"""Genera lib/domain/who/who_lms_data.dart dalle tabelle OMS (LMS giornaliere).

Fonte: WHO Child Growth Standards (2006), file del pacchetto ufficiale
"anthro" dell'OMS:
https://github.com/WorldHealthOrganization/anthro/tree/master/data-raw/growthstandards
(weianthro.txt, lenanthro.txt, hcanthro.txt).

Uso:  python tool/genera_oms.py <cartella con i tre file .txt>
Tiene solo 0-730 giorni (0-24 mesi, lunghezza in posizione supina).
"""

import hashlib
import sys
from pathlib import Path

MAX_DAY = 730
FILES = {
    "weight": "weianthro.txt",
    "length": "lenanthro.txt",
    "head": "hcanthro.txt",
}


def read(path: Path):
    rows = {1: [], 2: []}
    lines = path.read_text(encoding="utf-8").splitlines()
    for line in lines[1:]:
        parts = line.split()
        sex, age = int(parts[0]), int(parts[1])
        if age > MAX_DAY:
            continue
        l, m, s = (float(x) for x in parts[2:5])
        rows[sex].append((age, l, m, s))
    for sex in rows:
        rows[sex].sort()
        ages = [r[0] for r in rows[sex]]
        assert ages == list(range(MAX_DAY + 1)), f"{path}: giorni mancanti"
    return rows


def fmt(values):
    return ",".join(repr(v) for v in values)


def main():
    src = Path(sys.argv[1])
    out = [
        "// GENERATO da tool/genera_oms.py: non modificare a mano.",
        "// Fonte: WHO Child Growth Standards (2006), pacchetto ufficiale OMS",
        "// \"anthro\" (data-raw/growthstandards). Valori L, M, S giornalieri,",
        "// 0-730 giorni. Sesso: indice 0 = maschi, 1 = femmine.",
    ]
    for key, name in FILES.items():
        digest = hashlib.sha256((src / name).read_bytes()).hexdigest()
        out.append(f"// {name} sha256 {digest}")
    out.append("")
    out.append("// dart format off")
    out.append("")
    for key, name in FILES.items():
        rows = read(src / name)
        for sex, label in ((1, "Boys"), (2, "Girls")):
            r = rows[sex]
            for idx, col in ((1, "L"), (2, "M"), (3, "S")):
                out.append(
                    f"const who{key.capitalize()}{label}{col} = <double>"
                    f"[{fmt(x[idx] for x in r)}];"
                )
    target = Path(__file__).resolve().parent.parent / "lib/domain/who/who_lms_data.dart"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"Scritto {target}")


if __name__ == "__main__":
    main()
