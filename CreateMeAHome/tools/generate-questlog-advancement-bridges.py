import csv
import json
import shutil
import sys
from pathlib import Path


def read_rows(path):
    with Path(path).open("r", encoding="utf-8-sig", newline="") as fh:
        return list(csv.reader(fh))


def find_header(rows, required):
    required = set(required)
    for index, row in enumerate(rows):
        if required.issubset(set(row)):
            return index, row
    raise SystemExit(f"Missing header with columns: {sorted(required)}")


def rows_as_dicts(path, required):
    rows = read_rows(path)
    header_index, header = find_header(rows, required)
    return [dict(zip(header, row)) for row in rows[header_index + 1 :] if any(cell.strip() for cell in row)]


def ensure_under(root, path):
    root = root.resolve()
    path = path.resolve()
    if root != path and root not in path.parents:
        raise SystemExit(f"Refusing to write outside pack directory: {path}")
    return path


def collect_advancement_objectives(quest_root):
    objectives = {}
    for path in quest_root.rglob("*.json"):
        payload = json.loads(path.read_text(encoding="utf-8-sig"))
        for objective in payload.get("objectives", []):
            if objective.get("type") != "questlog:advancement":
                continue
            advancement = objective.get("advancement")
            if advancement:
                objectives[advancement] = {
                    "quest_title": payload.get("title", advancement),
                    "objective_name": objective.get("name", payload.get("title", advancement)),
                    "icon": payload.get("icon", {"item": "minecraft:paper"}),
                    "criterion": objective.get("criterion"),
                }
    return objectives


def advancement_path(root, advancement_id):
    namespace, path = advancement_id.split(":", 1)
    if namespace != "cmh":
        raise SystemExit(f"Unexpected advancement namespace: {advancement_id}")
    return ensure_under(root, root / "kubejs/data" / namespace / "advancements" / f"{path}.json")


def write_advancement(root, advancement_id, payload):
    target = advancement_path(root, advancement_id)
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def explicit_criterion(objective):
    """Return an explicitly authored criterion, never a criterion derived from the icon.

    Quest icons are presentation only.  Falling back to inventory_changed for the
    icon made unrelated quests complete when a player merely picked up an item
    such as a chest.  Until a quest declares a real criterion, keep the bridge
    manual rather than inventing gameplay semantics.
    """
    criterion = objective.get("criterion")
    if isinstance(criterion, dict) and criterion.get("trigger"):
        return criterion
    return {"trigger": "minecraft:impossible"}


def explicit_criteria(objective):
    """Return {name: criterion}. A list `criterion` means any one of them grants the advancement."""
    criterion = objective.get("criterion")
    if isinstance(criterion, list) and criterion and all(isinstance(c, dict) and c.get("trigger") for c in criterion):
        return {f"explicit_criterion_{index}": c for index, c in enumerate(criterion)}
    single = explicit_criterion(objective)
    return {"manual_validation" if single["trigger"] == "minecraft:impossible" else "explicit_criterion": single}


def category_for(advancement_id):
    path = advancement_id.split(":", 1)[1]
    return path.split("/", 1)[0] if "/" in path else "general"


def category_title(category):
    titles = {
        "community": "Communaute",
        "create": "Create",
        "dimensions": "Dimensions",
        "exploration": "Exploration",
        "food": "Cuisine et ferme",
        "home": "Foyer",
        "industry": "Industrie",
        "life": "Vie du serveur",
        "manual": "Validations manuelles",
        "mastery": "Maitrises",
        "rail": "Rail",
    }
    return titles.get(category, category.replace("_", " ").title())


def category_icon(category):
    icons = {
        "community": "minecraft:bell",
        "create": "create:cogwheel",
        "dimensions": "minecraft:ender_eye",
        "exploration": "minecraft:filled_map",
        "food": "minecraft:bread",
        "home": "minecraft:campfire",
        "industry": "minecraft:blast_furnace",
        "life": "minecraft:writable_book",
        "manual": "minecraft:lever",
        "mastery": "minecraft:nether_star",
        "rail": "minecraft:rail",
    }
    return icons.get(category, "minecraft:paper")


def write_roots(pack_dir, categories):
    write_advancement(pack_dir, "cmh:root", {
        "display": {
            "icon": {"item": "minecraft:writable_book"},
            "title": {"text": "Create Me a Home"},
            "description": {"text": "Progression du modpack"},
            "background": "minecraft:textures/block/oak_planks.png",
            "frame": "task",
            "show_toast": False,
            "announce_to_chat": False,
            "hidden": False,
        },
        "criteria": {
            "tick": {
                "trigger": "minecraft:tick",
            }
        },
    })
    for category in sorted(categories):
        write_advancement(pack_dir, f"cmh:{category}/root", {
            "parent": "cmh:root",
            "display": {
                "icon": {"item": category_icon(category)},
                "title": {"text": category_title(category)},
                "description": {"text": "Objectifs lies aux quetes Questlog."},
                "frame": "task",
                "show_toast": False,
                "announce_to_chat": False,
                "hidden": False,
            },
            "criteria": {
                "tick": {
                    "trigger": "minecraft:tick",
                }
            },
        })


def main():
    if len(sys.argv) != 3:
        raise SystemExit("Usage: generate-questlog-advancement-bridges.py <csv-dir> <pack-dir>")

    csv_dir = Path(sys.argv[1])
    pack_dir = Path(sys.argv[2])
    adv_root = ensure_under(pack_dir, pack_dir / "kubejs/data/cmh/advancements")
    quest_root = ensure_under(pack_dir, pack_dir / "config/questlog/quests")

    bridge_rows = rows_as_dicts(csv_dir / "bridge-advancements.csv", ["Advancement ID", "Quest", "Condition métier", "Détail"])
    bridge_meta = {
        row["Advancement ID"].strip(): row
        for row in bridge_rows
        if row.get("Advancement ID", "").strip().startswith("cmh:")
    }
    objectives = collect_advancement_objectives(quest_root)

    if adv_root.exists():
        shutil.rmtree(adv_root)

    custom_objectives = {
        advancement_id: objective
        for advancement_id, objective in objectives.items()
        if advancement_id.startswith("cmh:")
    }
    write_roots(pack_dir, {category_for(advancement_id) for advancement_id in custom_objectives})

    for advancement_id, objective in sorted(custom_objectives.items()):
        meta = bridge_meta.get(advancement_id, {})
        title = meta.get("Quest") or objective["quest_title"]
        description = meta.get("Condition métier") or meta.get("Détail") or objective["objective_name"]
        category = category_for(advancement_id)
        criteria = explicit_criteria(objective)
        payload = {
            "parent": f"cmh:{category}/root",
            "display": {
                "icon": objective["icon"],
                "title": {"text": title},
                "description": {"text": description},
                "frame": "task",
                "show_toast": True,
                "announce_to_chat": False,
                "hidden": False,
            },
            "criteria": criteria,
            "requirements": [list(criteria)],
        }
        write_advancement(pack_dir, advancement_id, payload)

    missing_meta = sorted(set(custom_objectives) - set(bridge_meta))
    unused_meta = sorted(set(bridge_meta) - set(custom_objectives))
    print(f"Generated {len(custom_objectives)} Questlog advancement bridges")
    print(f"Native/non-CMH advancement objectives left untouched: {len(objectives) - len(custom_objectives)}")
    print(f"Bridge metadata matched: {len(set(custom_objectives) & set(bridge_meta))}")
    print(f"Missing bridge metadata: {len(missing_meta)}")
    print(f"Unused bridge metadata: {len(unused_meta)}")
    if missing_meta:
        print("Missing metadata sample:", ", ".join(missing_meta[:10]))


if __name__ == "__main__":
    main()
