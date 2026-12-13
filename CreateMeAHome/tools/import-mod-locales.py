#!/usr/bin/env python3
"""Import official mod language files into the CMH resource-pack overrides."""

from __future__ import annotations

import json
import re
import zipfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIR = ROOT / "tools" / ".mod-lang-sources"
LANG_DIR = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets"
LOCALES = ("en_us", "fr_fr", "es_es")
# Titres de menus qu'Immersive Interfaces Mod Support vide pour afficher son illustration a la place :
# les reimporter ici (priorite maximale) ferait reapparaitre le texte par-dessus.
SKIP_KEYS = {
    "farmersdelight.container.basket",
    "farmersdelight.container.cabinet",
    "farmersdelight.container.cooking_pot",
}


def load_json(raw: bytes, source: str) -> dict[str, str]:
    try:
        value = json.loads(raw.decode("utf-8-sig"))
    except json.JSONDecodeError as error:
        raise ValueError(f"JSON invalide dans {source}: {error}") from error
    return {str(k): str(v) for k, v in value.items() if isinstance(v, str)}


def main() -> None:
    imported: dict[str, dict[str, dict[str, str]]] = {}
    for jar in sorted(SOURCE_DIR.glob("*.jar")):
        with zipfile.ZipFile(jar) as archive:
            for name in archive.namelist():
                match = re.fullmatch(r"assets/([^/]+)/lang/((?:en|fr|es)_[a-z]{2})\.json", name)
                if not match:
                    continue
                namespace, locale = match.groups()
                try:
                    values = load_json(archive.read(name), f"{jar.name}!/{name}")
                except ValueError as error:
                    print(f"AVERTISSEMENT: {error}")
                    continue
                imported.setdefault(namespace, {}).setdefault(locale, {}).update(values)

    for namespace, locales in sorted(imported.items()):
        # Plusieurs mods livrent une traduction régionale plutôt qu'un fichier
        # strictement nommé fr_fr/es_es. On la réutilise comme base lorsque la
        # locale demandée n'existe pas, sans remplacer une traduction exacte.
        for locale, prefix in (("fr_fr", "fr_"), ("es_es", "es_")):
            if locale not in locales:
                candidates = [values for name, values in locales.items() if name.startswith(prefix)]
                if candidates:
                    locales[locale] = max(candidates, key=len)

        for locale in LOCALES:
            values = {k: v for k, v in locales.get(locale, {}).items() if k not in SKIP_KEYS}
            if not values:
                continue
            target = LANG_DIR / namespace / "lang" / f"{locale}.json"
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(
                json.dumps(dict(sorted(values.items())), ensure_ascii=False, indent=2) + "\n",
                encoding="utf-8",
            )
            print(f"{namespace}/{locale}: {len(values)} clés")


if __name__ == "__main__":
    main()
