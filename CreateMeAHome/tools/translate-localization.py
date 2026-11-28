"""Translate CMH language values with the locally installed Ollama model."""
from __future__ import annotations

import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets" / "cmh" / "lang" / "fr_fr.json"
TARGETS = {"en_us": "English", "es_es": "Spanish"}
BATCH = 5


def translate(batch: dict[str, str], language: str) -> dict[str, str]:
    prompt = (
        f"Translate the following French Minecraft modpack UI strings into {language}. "
        "Return ONLY a valid JSON object with exactly the same keys. Preserve mod names, "
        "Minecraft IDs, punctuation placeholders, Roman numerals, and technical words. "
        "Use natural concise game UI language.\n\n" + json.dumps(batch, ensure_ascii=False)
    )
    result = subprocess.run(
        ["ollama", "run", "gpt-oss:20b", "--think=false", "--format", "json"], input=prompt, text=True,
        capture_output=True, encoding="utf-8", errors="replace", timeout=900,
    )
    text = result.stdout.strip()
    start, end = text.find("{"), text.rfind("}")
    if result.returncode or start < 0 or end <= start:
        raise RuntimeError(result.stderr or "Ollama returned no JSON")
    data = json.loads(text[start:end + 1])
    if set(data) != set(batch):
        raise RuntimeError("Translation batch changed the key set")
    return {key: str(data[key]) for key in batch}


def main():
    source = json.loads(SOURCE.read_text(encoding="utf-8"))
    unique = {}
    for value in source.values():
        if isinstance(value, str):
            unique.setdefault(value, None)
    values = list(unique)
    for locale, language in TARGETS.items():
        target = SOURCE.with_name(f"{locale}.json")
        translated = {}
        for offset in range(0, len(values), BATCH):
            chunk = {str(i): value for i, value in enumerate(values[offset:offset + BATCH])}
            result = translate(chunk, language)
            translated.update({values[offset + int(i)]: value for i, value in result.items()})
            print(f"{locale}: {min(offset + BATCH, len(values))}/{len(values)}", flush=True)
        target.write_text(json.dumps({key: translated[value] for key, value in source.items()}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
