"""Restore French source text and diacritics without changing translation keys."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LANG = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets" / "cmh" / "lang" / "fr_fr.json"
TIPS_LANG = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets" / "cmh_tips" / "lang" / "fr_fr.json"

WORD_FIXES = {
    "Securise": "Sécurise", "securise": "sécurise", "lumiere": "lumière",
    "entrepot": "entrepôt", "eclaire": "éclairé", "evitent": "évitent",
    "Prepare": "Prépare", "prepare": "prépare", "Prepare": "Prépare",
    "demenager": "déménager", "pres": "près", "agrandir": "agrandir",
    "identite": "identité", "Identite": "Identité", "regles": "règles", "Regles": "Règles",
    "partagee": "partagée", "Partagee": "Partagée", "partagees": "partagées",
    "communaute": "communauté", "Communaute": "Communauté", "liees": "liées",
    "quetes": "quêtes", "quete": "quête", "maitrises": "maîtrises",
    "maitriser": "maîtriser", "recompensent": "récompensent", "dedie": "dédié",
    "precis": "précis", "preparer": "préparer", "couteux": "coûteux",
    "eclairage": "éclairage", "securite": "sécurité", "orientation": "orientation",
    "clotures": "clôtures", "nommes": "nommés", "memoire": "mémoire",
    "separes": "séparés", "séparées": "séparées", "agreables": "agréables", "reunit": "réunit",
    "reunir": "réunir", "chapitres": "chapitres", "depart": "départ", "Depart": "Départ",
    "cote": "côté", "cotier": "côtier", "cotiere": "côtière", "gener": "gêner",
    "detail": "détail", "arret": "arrêt", "reseau": "réseau", "reseaux": "réseaux",
    "detection": "détection", "wagon": "wagon", "entree": "entrée", "controlee": "contrôlée",
    "integre": "intègre", "pollinisation": "pollinisation", "celebration": "célébration",
    "vertical": "vertical", "acces": "accès", "signal": "signal", "aventure": "aventure",
    "demarre": "démarre", "demarrage": "démarrage", "deplacer": "déplacer",
    "deplace": "déplacé", "ancien": "ancien", "systemes": "systèmes",
    "pieces": "pièces", "imprevus": "imprévus", "banniere": "bannière",
    "nommer": "nommer", "donne": "donne", "claire": "claire",
    # No "a" -> "à": "a" is also the verb (il a, n'a pas) and part of "Create Me a Home"; that rule broke both.
}


def mojibake(value: str) -> str:
    for _ in range(3):
        try:
            candidate = value.encode("cp1252").decode("utf-8")
        except (UnicodeEncodeError, UnicodeDecodeError):
            break
        if sum(candidate.count(c) for c in "ÃÂâ") >= sum(value.count(c) for c in "ÃÂâ"):
            break
        value = candidate
    return value.replace(chr(0x00C3) + chr(0x201A), chr(0x00C2)).replace(chr(0x00C3) + chr(0x00A2), chr(0x00E2))


def accents(value: str) -> str:
    value = mojibake(value)
    for source, target in WORD_FIXES.items():
        value = re.sub(rf"(?<![A-Za-zÀ-ÿ]){re.escape(source)}(?![A-Za-zÀ-ÿ])", target, value)
    # French contractions commonly present in the generated tips.
    value = re.sub(r"\ba l\b", "à l’", value)
    value = re.sub(r"\bqu il\b", "qu’il", value)
    value = re.sub(r"\bqu on\b", "qu’on", value)
    value = re.sub(r"\bun hiver\b", "un hiver", value)
    return value


def main():
    for path in (LANG, TIPS_LANG):
        data = json.loads(path.read_text(encoding="utf-8"))
        for key, value in list(data.items()):
            if isinstance(value, str):
                data[key] = accents(value)
        path.write_text(json.dumps(dict(sorted(data.items())), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"restored French accents in {len(data)} keys: {path.name}")


if __name__ == "__main__":
    main()
