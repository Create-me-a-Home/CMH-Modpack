"""Move CMH advancement and Questlog text into Minecraft language resources."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ADV_ROOT = ROOT / "kubejs" / "data" / "cmh" / "advancements"
QUEST_ROOT = ROOT / "config" / "questlog"
LANG_ROOT = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets" / "cmh" / "lang"


def read(path: Path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write(path: Path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def key_part(path: Path, root: Path) -> str:
    return ".".join(path.relative_to(root).with_suffix("").parts)


def localize_advancements(values: dict[str, str]):
    for path in ADV_ROOT.rglob("*.json"):
        data = read(path)
        display = data.get("display")
        if not isinstance(display, dict):
            continue
        prefix = f"cmh.advancement.{key_part(path, ADV_ROOT)}"
        for field in ("title", "description"):
            component = display.get(field)
            if not isinstance(component, dict) or "text" not in component:
                continue
            value = str(component.pop("text"))
            values[f"{prefix}.{field}"] = value
            component["translate"] = f"{prefix}.{field}"
        write(path, data)


def localize_quests(values: dict[str, str]):
    for path in (QUEST_ROOT / "quests").rglob("*.json"):
        data = read(path)
        prefix = f"cmh.quest.{key_part(path, QUEST_ROOT / 'quests')}"
        changed = False
        for field in ("title", "description", "description_completed", "description_failed"):
            value = data.get(field)
            if not isinstance(value, str):
                continue
            values[f"{prefix}.{field}"] = value
            data[field] = f"{prefix}.{field}"
            changed = True
        if changed:
            data["translatable"] = True
        for index, objective in enumerate(data.get("objectives", [])):
            if not isinstance(objective, dict) or not isinstance(objective.get("name"), str):
                continue
            key = f"{prefix}.objective.{index}"
            values[key] = objective["name"]
            objective["name"] = key
            objective["translatable"] = True
            changed = True
        if changed:
            write(path, data)

    for path in (QUEST_ROOT / "chapters").glob("*.json"):
        data = read(path)
        value = data.get("name")
        if not isinstance(value, str):
            continue
        key = f"cmh.chapter.{path.stem}"
        values[key] = value
        data["name"] = key
        data["translatable"] = True
        write(path, data)


def write_lang(values: dict[str, str], locale: str):
    # French is the canonical source for this migration. English and Spanish
    # receive the complete key set so translators can work without touching
    # gameplay/configuration files; existing English tips remain separate.
    path = LANG_ROOT / f"{locale}.json"
    existing = read(path) if path.exists() else {}
    existing.update(values)
    write(path, dict(sorted(existing.items())))


def main():
    values: dict[str, str] = {}
    localize_advancements(values)
    localize_quests(values)
    values.update({
        "cmh.chapter.main": "Journal",
        "cmh.chapter.community": "Community",
        "cmh.chapter.dimensions": "Dimensions",
        "cmh.chapter.engineering": "Engineering",
        "cmh.chapter.exploration": "Exploration",
        "cmh.chapter.farming": "Farming",
        "cmh.chapter.home": "Home",
        "cmh.chapter.industry": "Industry",
        "cmh.chapter.life": "Life",
        "cmh.chapter.mastery": "Mastery",
        "cmh.chapter.transport": "Transport",
        "item.cmh.grass_seeds": "Grass Seeds",
        "item.cmh.trinket_bauble_white": "Bauble de camelote blanche",
        "item.cmh.trinket_bauble_orange": "Bauble de camelote orange",
        "item.cmh.trinket_bauble_magenta": "Bauble de camelote magenta",
        "item.cmh.trinket_bauble_light_blue": "Bauble de camelote bleu clair",
        "item.cmh.trinket_bauble_yellow": "Bauble de camelote jaune",
        "item.cmh.trinket_bauble_lime": "Bauble de camelote vert clair",
        "item.cmh.trinket_bauble_pink": "Bauble de camelote rose",
        "item.cmh.trinket_bauble_gray": "Bauble de camelote grise",
        "item.cmh.trinket_bauble_light_gray": "Bauble de camelote gris clair",
        "item.cmh.trinket_bauble_cyan": "Bauble de camelote cyan",
        "item.cmh.trinket_bauble_purple": "Bauble de camelote violette",
        "item.cmh.trinket_bauble_blue": "Bauble de camelote bleue",
        "item.cmh.trinket_bauble_brown": "Bauble de camelote brune",
        "item.cmh.trinket_bauble_green": "Bauble de camelote verte",
        "item.cmh.trinket_bauble_red": "Bauble de camelote rouge",
        "item.cmh.trinket_bauble_black": "Bauble de camelote noire",
    })
    for locale in ("fr_fr", "en_us", "es_es"):
        write_lang(values, locale)
    print(f"localized {len(values)} text keys")


if __name__ == "__main__":
    main()
