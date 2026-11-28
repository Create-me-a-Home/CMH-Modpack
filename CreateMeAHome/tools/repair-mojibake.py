#!/usr/bin/env python3
"""Repair UTF-8 text that was accidentally decoded as Latin-1."""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
LANG_FILES = ROOT.glob("resourcepacks/*/assets/*/lang/*.json")
MOJIBAKE_MARKERS = "ÃÂâð"
UNICODE_REPLACEMENTS = {
    "â€™": "’",
    "â€˜": "‘",
    "â€œ": "“",
    "â€": "”",
    "â€“": "–",
    "â€”": "—",
    "â€¦": "…",
    "Â ": " ",
    "Â§": "§",
    "Â¡": "¡",
    "Â¿": "¿",
    "Â©": "©",
    "Â®": "®",
    "Ã€": "À",
    "Ã‚": "Â",
    "Ã„": "Ä",
    "Ã‡": "Ç",
    "Ãˆ": "È",
    "Ã‰": "É",
    "ÃŠ": "Ê",
    "Ã‹": "Ë",
    "ÃŽ": "Î",
    "Ã�": "Ï",
    "Ã“": "Ó",
    "Ã”": "Ô",
    "Ã–": "Ö",
    "Ã™": "Ù",
    "Ãš": "Ú",
    "Ã›": "Û",
    "Ãœ": "Ü",
    "Ã‘": "Ñ",
    "ÃŸ": "ß",
    "Å“": "œ",
    "Å’": "Œ",
    "â†’": "→",
    "âœ”": "✔",
}


def marker_count(value: str) -> int:
    count = value.count("Ã")
    count += sum(value.count(marker) for marker in ("Â§", "Â ", "Â¡", "Â¿", "Â©", "Â®"))
    count += sum(value.count(marker) for marker in UNICODE_REPLACEMENTS if marker.startswith("â"))
    return count


def repair(value: str) -> str:
    for _ in range(3):
        candidate = value
        for source, replacement in UNICODE_REPLACEMENTS.items():
            candidate = candidate.replace(source, replacement)
        # Décoder aussi les paires UTF-8 isolées au milieu d’un texte qui
        # contient déjà des caractères Unicode valides (ex. « É...Ã© »).
        repaired_pairs: list[str] = []
        index = 0
        while index < len(candidate):
            if candidate[index] == "Ã" and index + 1 < len(candidate):
                try:
                    repaired_pairs.append(bytes((0xC3, ord(candidate[index + 1]))).decode("utf-8"))
                    index += 2
                    continue
                except (UnicodeDecodeError, ValueError):
                    pass
            repaired_pairs.append(candidate[index])
            index += 1
        candidate = "".join(repaired_pairs)
        try:
            decoded = candidate.encode("latin-1").decode("utf-8")
        except UnicodeError:
            decoded = candidate
        if marker_count(decoded) < marker_count(value):
            value = decoded
        else:
            value = candidate
            break
    return value


def main() -> None:
    changed_files = 0
    changed_values = 0
    for path in sorted(LANG_FILES):
        data = json.loads(path.read_text(encoding="utf-8-sig"))
        changed = 0
        for key, value in data.items():
            if isinstance(value, str):
                repaired = repair(value)
                if repaired != value:
                    data[key] = repaired
                    changed += 1
        if changed:
            path.write_text(
                json.dumps(data, ensure_ascii=False, indent=2) + "\n",
                encoding="utf-8",
            )
            changed_files += 1
            changed_values += changed
            print(f"{path}: {changed} valeurs corrigées")
    print(f"Fichiers corrigés: {changed_files}; valeurs corrigées: {changed_values}")


if __name__ == "__main__":
    main()
