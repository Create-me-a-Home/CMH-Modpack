import argparse
import json
import re
import sys
from pathlib import Path

PROGRESSION_ITEMS = {
    "minecraft:elytra": "End/dragon mobility",
    "minecraft:dragon_egg": "post-dragon trophy",
    "minecraft:netherite_ingot": "late material",
    "minecraft:netherite_scrap": "late material",
    "minecraft:totem_of_undying": "high-value survival item",
    "create:blaze_burner": "Nether/Create heat gate",
    "minecraft:blaze_rod": "Nether gate",
    "minecraft:blaze_powder": "Nether fuel gate",
    "immersive_aircraft:biplane": "Nether aircraft tier",
    "immersive_aircraft:gyrodyne": "Nether + Aether aircraft tier",
    "immersive_aircraft:warship": "multi-dimension aircraft tier",
    "vc_gliders:paraglider_wood": "mid mobility tier",
}

AIRCRAFT_GATES = {
    "immersive_aircraft:airship": {
        "must_not_include": {"minecraft:blaze_rod", "minecraft:blaze_powder", "aether:zanite_gemstone"},
        "must_include_any": [{"create:andesite_alloy", "create:brass_ingot", "create:precision_mechanism"}],
    },
    "immersive_aircraft:quadrocopter": {
        "must_not_include": {"minecraft:blaze_rod", "minecraft:blaze_powder", "aether:zanite_gemstone"},
        "must_include_any": [{"create:andesite_alloy", "create:brass_ingot", "create:precision_mechanism"}],
    },
    "immersive_aircraft:biplane": {
        "must_include_any": [
            {"minecraft:blaze_rod", "minecraft:blaze_powder"},
            {"create:brass_ingot", "create:precision_mechanism"},
        ],
    },
    "immersive_aircraft:gyrodyne": {
        "must_include_any": [
            {"minecraft:blaze_rod", "minecraft:blaze_powder"},
            {"aether:zanite_gemstone", "aether:ambrosium_shard"},
            {"create:precision_mechanism"},
        ],
    },
    "immersive_aircraft:warship": {
        "must_include_any": [
            {"minecraft:netherite_ingot", "minecraft:blaze_rod", "minecraft:blaze_powder"},
            {"aether:zanite_gemstone", "aether:ambrosium_shard"},
            {"deeperdarker:reinforced_echo_shard", "deeperdarker:warden_carapace"},
            {"create:precision_mechanism", "create_ironworks:steel_ingot"},
        ],
    },
}

STARTER_BANNED = {
    "minecraft:elytra",
    "vc_gliders:paraglider_wood",
    "minecraft:netherite_ingot",
    "minecraft:diamond",
    "minecraft:shield",
    "minecraft:iron_sword",
}


def load_json(path):
    try:
        return json.loads(path.read_text(encoding="utf-8-sig"))
    except Exception:
        return None


def strip_json5(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"^\s*//.*$", "", text, flags=re.M)
    return text


def walk_values(value):
    if isinstance(value, dict):
        for key, child in value.items():
            if key in {"item", "block", "entity", "content", "id"} and isinstance(child, str):
                yield child
            yield from walk_values(child)
    elif isinstance(value, list):
        for child in value:
            yield from walk_values(child)


def recipe_result(data):
    result = data.get("result")
    if isinstance(result, str):
        return result
    if isinstance(result, dict):
        return result.get("item") or result.get("id")
    return None


def recipe_inputs(data):
    values = set(walk_values({k: v for k, v in data.items() if k != "result"}))
    return {v for v in values if ":" in v}


def quest_rewards(data):
    rewards = data.get("rewards", [])
    if not isinstance(rewards, list):
        return []
    found = []
    for reward in rewards:
        if not isinstance(reward, dict):
            continue
        item = reward.get("item") or reward.get("content")
        if item:
            found.append((item, reward.get("count") or reward.get("amount") or 1))
    return found


def severity_for_quest_reward(path, data, item):
    requirements = json.dumps(data.get("deps", {}), ensure_ascii=False)
    chapter = path.parent.name
    if item in {"minecraft:blaze_powder", "minecraft:blaze_rod"} and (
        "dimensions/" in requirements or "biplane" in path.name or "create/" in requirements
    ):
        return "observe"
    if item in {"minecraft:dragon_egg", "minecraft:elytra"} and "mastery" in chapter:
        return "observe"
    return "high"


def add_finding(findings, source, risk, issue, evidence, recommendation):
    findings.append(
        {
            "source": source,
            "risk": risk,
            "issue": issue,
            "evidence": evidence,
            "recommendation": recommendation,
        }
    )


def scan_aircraft_recipes(pack, findings):
    recipes_dir = pack / "kubejs/data/immersive_aircraft/recipes"
    for path in sorted(recipes_dir.glob("*.json")):
        data = load_json(path)
        if not data:
            continue
        result = recipe_result(data)
        if result not in AIRCRAFT_GATES:
            continue
        inputs = recipe_inputs(data)
        gate = AIRCRAFT_GATES[result]
        for group in gate.get("must_include_any", []):
            if inputs.isdisjoint(group):
                add_finding(
                    findings,
                    path.relative_to(pack).as_posix(),
                    "high",
                    f"{result} recipe misses a required progression gate",
                    f"Expected one of {sorted(group)}, found inputs {sorted(inputs)}",
                    "Add a real ingredient from the missing gate or intentionally document the exception.",
                )
        forbidden = inputs & gate.get("must_not_include", set())
        if forbidden:
            add_finding(
                findings,
                path.relative_to(pack).as_posix(),
                "medium",
                f"{result} recipe includes a later gate ingredient",
                f"Forbidden early-tier inputs: {sorted(forbidden)}",
                "Keep early utility aircraft pre-Nether/pre-Aether unless the progression plan changes.",
            )


def scan_quest_rewards(pack, findings):
    for path in sorted((pack / "config/embersquesting/books/main/chapters").rglob("*.json")):
        if path.name == "chapter.json":
            continue
        data = load_json(path)
        if not data:
            continue
        for item, count in quest_rewards(data):
            if item not in PROGRESSION_ITEMS:
                continue
            risk = severity_for_quest_reward(path, data, item)
            add_finding(
                findings,
                path.relative_to(pack).as_posix(),
                risk,
                f"Quest reward grants progression-sensitive item {item}",
                f"Reward count: {count}; gate: {PROGRESSION_ITEMS[item]}",
                "Keep only if the quest requirements prove the same or later gate; otherwise replace with coins/cosmetic/modest utility.",
            )


def scan_bountiful_rewards(pack, findings):
    pools = pack / "kubejs/data/bountiful/bounty_pools"
    for path in sorted(pools.rglob("*.json")):
        data = load_json(path)
        if not data:
            continue
        for key, entry in data.get("content", {}).items():
            if not isinstance(entry, dict):
                continue
            item = entry.get("content") or entry.get("item") or entry.get("block")
            if item in PROGRESSION_ITEMS:
                add_finding(
                    findings,
                    path.relative_to(pack).as_posix(),
                    "high",
                    f"Repeatable bounty pool can grant {item}",
                    f"Entry: {key}; gate: {PROGRESSION_ITEMS[item]}",
                    "Remove the item from repeatable pools or make it a one-time gated quest reward.",
                )


def scan_starter(pack, findings):
    candidates = []
    for root in [pack / "config", pack / "defaultconfigs", pack / "kubejs"]:
        if not root.exists():
            continue
        for path in root.rglob("*"):
            if not path.is_file() or path.suffix.lower() not in {".json", ".json5", ".toml", ".txt", ".js"}:
                continue
            rel = path.relative_to(pack).as_posix().lower()
            if any(token in rel for token in ("starter", "starting", "onboarding")):
                candidates.append(path)

    for path in candidates:
        text = path.read_text(encoding="utf-8", errors="ignore")
        upper = text.upper()
        if "STARTER" not in upper and "STARTING" not in upper and "ONBOARDING" not in upper:
            continue
        for item in sorted(STARTER_BANNED):
            if item not in text:
                continue
            add_finding(
                findings,
                path.relative_to(pack).as_posix(),
                "high",
                f"Starter-related files mention banned starter item {item}",
                "Potential starter progression bypass.",
                "Verify the starter kit path and remove mobility/combat/progression skips from first-login grants.",
            )


def scan_numismatic_loot(pack, findings):
    path = pack / "config/numismatic-overhaul.json5"
    if not path.exists():
        return
    data = json.loads(strip_json5(path.read_text(encoding="utf-8")))
    loot_options = data.get("lootOptions", {})
    for key, value in loot_options.items():
        if not isinstance(value, dict):
            continue
        maximum = value.get("max") or value.get("maximum")
        if isinstance(maximum, (int, float)) and maximum > 4000:
            add_finding(
                findings,
                path.relative_to(pack).as_posix(),
                "medium",
                f"High exploration coin loot ceiling in {key}",
                f"Max value: {maximum}",
                "Confirm this is intentional for late structures; otherwise keep the 50-60% faucet baseline from the plan.",
            )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--pack-dir", default=".")
    parser.add_argument("--out-json")
    parser.add_argument("--out-md")
    args = parser.parse_args()

    pack = Path(args.pack_dir).resolve()
    findings = []
    scan_aircraft_recipes(pack, findings)
    scan_quest_rewards(pack, findings)
    scan_bountiful_rewards(pack, findings)
    scan_starter(pack, findings)
    scan_numismatic_loot(pack, findings)

    blocking = [f for f in findings if f["risk"] in {"high", "medium"}]
    result = {
        "finding_count": len(findings),
        "blocking_count": len(blocking),
        "findings": findings,
    }

    if args.out_json:
        Path(args.out_json).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_json).write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding="utf-8")

    if args.out_md:
        lines = [
            "# CMH Progression Bypass Audit",
            "",
            f"- Findings: `{len(findings)}`",
            f"- Blocking findings: `{len(blocking)}`",
            "",
        ]
        if findings:
            lines.extend(["| Risk | Source | Issue | Evidence | Recommendation |", "|---|---|---|---|---|"])
            for f in findings:
                lines.append(
                    f"| {f['risk']} | `{f['source']}` | {f['issue']} | {f['evidence']} | {f['recommendation']} |"
                )
        else:
            lines.append("No progression-bypass findings.")
        Path(args.out_md).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_md).write_text("\n".join(lines) + "\n", encoding="utf-8")

    print(f"progression bypass findings: {len(findings)} ({len(blocking)} blocking)")
    return 1 if blocking else 0


if __name__ == "__main__":
    sys.exit(main())
