import argparse
import json
import sys
from pathlib import Path

SOCIAL_TERMS = [
    "ecouter",
    "écouter",
    "quelqu'un",
    "ensemble",
    "groupe",
    "ami",
    "cadeau",
    "soirée",
    "conversation",
]

PLACE_TERMS = ["placer", "poser", "installer", "accrocher"]
CRAFT_TERMS = ["fabriquer", "craft", "forger"]
VISIT_TERMS = ["visiter", "trouver", "explorer"]


def load_json(path):
    try:
        return json.loads(path.read_text(encoding="utf-8-sig"))
    except Exception:
        return None


def flatten_objective_types(quest):
    return [task.get("type", "") for task in quest.get("tasks", []) if isinstance(task, dict)]


def advancement_triggers(pack, adv_id):
    try:
        namespace, path = adv_id.split(":", 1)
    except ValueError:
        return []
    adv_path = pack / "kubejs" / "data" / namespace / "advancements" / f"{path}.json"
    data = load_json(adv_path)
    if not data:
        return []
    return [c.get("trigger", "") for c in data.get("criteria", {}).values() if isinstance(c, dict)]


def icon_proxy_criteria(pack, adv_id):
    """Find criteria that use the display icon as an inventory condition."""
    try:
        namespace, path = adv_id.split(":", 1)
    except ValueError:
        return []
    adv_path = pack / "kubejs" / "data" / namespace / "advancements" / f"{path}.json"
    data = load_json(adv_path)
    if not data:
        return []
    icon = (data.get("display", {}).get("icon") or {}).get("item")
    if not icon:
        return []
    findings = []
    for name, criterion in data.get("criteria", {}).items():
        if not isinstance(criterion, dict) or criterion.get("trigger") != "minecraft:inventory_changed":
            continue
        for item_group in criterion.get("conditions", {}).get("items", []):
            if icon in item_group.get("items", []):
                findings.append({"name": name, "icon": icon})
    return findings


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--pack-dir", default=".")
    parser.add_argument("--out-json")
    parser.add_argument("--out-md")
    args = parser.parse_args()

    pack = Path(args.pack_dir).resolve()
    findings = []

    for path in sorted((pack / "config/embersquesting/books/main/chapters").rglob("*.json")):
        if path.name == "chapter.json":
            continue
        quest = load_json(path)
        if not quest:
            continue
        title = str(quest.get("title", ""))
        desc = str(quest.get("description", ""))
        text = f"{title} {desc}".lower()
        types = flatten_objective_types(quest)
        rel = path.relative_to(pack).as_posix()
        adv_ids = [obj.get("advancement") for obj in quest.get("tasks", []) if isinstance(obj, dict) and obj.get("type") == "advancement"]
        manual_advancement = bool(adv_ids) and all(
            advancement_triggers(pack, adv_id) == ["minecraft:impossible"]
            for adv_id in adv_ids
        )

        if any(term in text for term in SOCIAL_TERMS) and "advancement" in types and not manual_advancement:
            findings.append(
                {
                    "quest": rel,
                    "title": title,
                    "adequacy": "manual-preferred",
                    "issue": "social or abstract action backed by advancement; inspect criterion for weak inventory proxy",
                    "objective_types": types,
                }
            )
        if any(term in text for term in PLACE_TERMS) and any(t in types for t in ["craft", "item"]):
            findings.append(
                {
                    "quest": rel,
                    "title": title,
                    "adequacy": "weak",
                    "issue": "placement wording uses craft/obtain objective",
                    "objective_types": types,
                }
            )
        if any(term in text for term in CRAFT_TERMS) and "item" in types:
            findings.append(
                {
                    "quest": rel,
                    "title": title,
                    "adequacy": "weak",
                    "issue": "craft wording uses obtain objective",
                    "objective_types": types,
                }
            )
        for adv_id in adv_ids:
            for proxy in icon_proxy_criteria(pack, adv_id):
                findings.append(
                    {
                        "quest": rel,
                        "title": title,
                        "adequacy": "invalid-proxy",
                        "issue": f"advancement {adv_id} uses display icon {proxy['icon']} as an inventory completion condition",
                        "objective_types": types,
                    }
                )

    result = {"finding_count": len(findings), "findings": findings}
    if args.out_json:
        Path(args.out_json).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_json).write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding="utf-8")
    if args.out_md:
        lines = ["# CMH Quest Semantics", "", f"- Findings: `{len(findings)}`", ""]
        if findings:
            lines.append("| Quest | Title | Adequacy | Issue | Objectives |")
            lines.append("|---|---|---|---|---|")
            for f in findings:
                lines.append(
                    f"| `{f['quest']}` | {f['title']} | {f['adequacy']} | {f['issue']} | {', '.join(f['objective_types'])} |"
                )
        else:
            lines.append("No semantic findings.")
        Path(args.out_md).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_md).write_text("\n".join(lines) + "\n", encoding="utf-8")

    print(f"quest semantics findings: {len(findings)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
