"""Restore French source text and diacritics without changing translation keys."""
from __future__ import annotations

import json
import re
import subprocess
import io
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LANG = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets" / "cmh" / "lang" / "fr_fr.json"
TIPS_LANG = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets" / "cmh_tips" / "lang" / "fr_fr.json"
QUEST_ROOT = ROOT / "config" / "questlog" / "quests"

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
    "nommer": "nommer", "donne": "donne", "claire": "claire", "a": "à",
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


def load_original_quests():
    raw = subprocess.check_output(["git", "archive", "--format=zip", "HEAD", "CreateMeAHome/config/questlog/quests"])
    result = {}
    with zipfile.ZipFile(io.BytesIO(raw)) as archive:
        prefix = "CreateMeAHome/config/questlog/quests/"
        for name in archive.namelist():
            if not name.startswith(prefix) or not name.endswith(".json"):
                continue
            result[name.removeprefix(prefix)] = json.loads(archive.read(name).decode("utf-8-sig"))
    return result


def original_quest(relative: str, originals):
    rel = relative.split(".")
    field = rel.pop()
    objective_index = None
    if rel and rel[-1] == "objective":
        rel.pop()
        objective_index = int(field)
    path = QUEST_ROOT.joinpath(*rel).with_suffix(".json")
    lookup = path.relative_to(QUEST_ROOT).as_posix()
    data = originals.get(lookup)
    if data is None:
        return None
    if objective_index is not None:
        return data.get("objectives", [])[objective_index].get("name")
    return data.get(field)


def main():
    originals = load_original_quests()
    for path in (LANG, TIPS_LANG):
        data = json.loads(path.read_text(encoding="utf-8"))
        for key, value in list(data.items()):
            if path == LANG and key.startswith("cmh.quest."):
                restored = original_quest(key.removeprefix("cmh.quest."), originals)
                if restored is not None:
                    value = restored
            if isinstance(value, str):
                data[key] = accents(value)
        path.write_text(json.dumps(dict(sorted(data.items())), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"restored French accents in {len(data)} keys: {path.name}")


if __name__ == "__main__":
    main()
