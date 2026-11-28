"""Repair repeated UTF-8-as-Latin-1 mojibake in text-bearing JSON resources."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BAD = "ÃÂâ€™â€œâ€�â€“â€”�"


def score(value: str) -> int:
    return sum(value.count(char) for char in BAD)


def repair(value: str) -> str:
    current = value
    # One legacy pass used CP1252's low punctuation for the circumflex.
    current = current.replace(chr(0x00C3) + chr(0x201A), chr(0x00C2))
    current = current.replace(chr(0x00C3) + chr(0x00A2), chr(0x00E2))
    for _ in range(3):
        try:
            # Mojibake may have passed through Windows-1252 (€, ƒ, smart
            # quotes), so latin-1 alone cannot recover sequences such as Ã€.
            candidate = current.encode("cp1252").decode("utf-8")
        except (UnicodeEncodeError, UnicodeDecodeError):
            break
        if score(candidate) >= score(current):
            break
        current = candidate
    return current


def walk(value):
    if isinstance(value, str):
        return repair(value)
    if isinstance(value, list):
        return [walk(item) for item in value]
    if isinstance(value, dict):
        return {key: walk(item) for key, item in value.items()}
    return value


def main():
    changed = 0
    paths = list((ROOT / "resourcepacks").rglob("*.json"))
    paths += list((ROOT / "config").rglob("*.json"))
    paths += list((ROOT / "kubejs").rglob("*.json"))
    for path in paths:
        try:
            data = json.loads(path.read_text(encoding="utf-8-sig"))
        except (OSError, UnicodeDecodeError, json.JSONDecodeError):
            continue
        fixed = walk(data)
        if fixed != data:
            path.write_text(json.dumps(fixed, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            changed += 1
    print(f"fixed {changed} JSON files")


if __name__ == "__main__":
    main()
