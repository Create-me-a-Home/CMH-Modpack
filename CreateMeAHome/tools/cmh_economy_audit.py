import argparse
import json
import re
from pathlib import Path

COIN_IDS = {
    "numismatic-overhaul:bronze_coin": "bronze",
    "numismatic-overhaul:silver_coin": "silver",
    "numismatic-overhaul:gold_coin": "gold",
}

HIGH_RISK_REWARDS = {
    "minecraft:blaze_powder",
    "minecraft:netherite_scrap",
    "minecraft:netherite_ingot",
    "minecraft:elytra",
    "minecraft:totem_of_undying",
    "minecraft:dragon_egg",
}


def load_json(path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return None


def strip_json5(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"^\s*//.*$", "", text, flags=re.M)
    return text


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--pack-dir", default=".")
    parser.add_argument("--out-json")
    parser.add_argument("--out-md")
    args = parser.parse_args()

    pack = Path(args.pack_dir).resolve()
    findings = []

    for path in sorted((pack / "kubejs/data/bountiful/bounty_pools").rglob("*.json")):
        data = load_json(path)
        if not data:
            continue
        for key, entry in data.get("content", {}).items():
            content = entry.get("content") or entry.get("item") or entry.get("block")
            if not content:
                continue
            rel = path.relative_to(pack).as_posix()
            if content in COIN_IDS:
                amount = entry.get("amount", {})
                maximum = amount.get("max", amount if isinstance(amount, int) else None)
                tier = COIN_IDS[content]
                if tier in {"silver", "gold"}:
                    findings.append({"source": rel, "entry": key, "issue": f"repeatable {tier} coin reward", "risk": "high"})
                elif isinstance(maximum, int) and maximum > 32:
                    findings.append({"source": rel, "entry": key, "issue": "large bronze coin repeatable reward", "risk": "medium"})
            if content in HIGH_RISK_REWARDS:
                findings.append({"source": rel, "entry": key, "issue": f"progression reward {content}", "risk": "high"})

    numismatic = pack / "config/numismatic-overhaul.json5"
    if numismatic.exists():
        data = json.loads(strip_json5(numismatic.read_text(encoding="utf-8")))
        mobs = data.get("mobsToBaseValues", {})
        if data.get("scaleOnHealth"):
            for mob, value in mobs.items():
                if mob == "minecraft:warden" and value > 0:
                    findings.append({"source": "config/numismatic-overhaul.json5", "entry": mob, "issue": "warden coin drop with health scaling", "risk": "high"})
                elif value >= 100:
                    findings.append({"source": "config/numismatic-overhaul.json5", "entry": mob, "issue": "large mob coin base value with health scaling", "risk": "medium"})

    result = {"finding_count": len(findings), "findings": findings}
    if args.out_json:
        Path(args.out_json).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_json).write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding="utf-8")
    if args.out_md:
        lines = ["# CMH Economy Audit", "", f"- Findings: `{len(findings)}`", ""]
        if findings:
            lines.append("| Source | Entry | Risk | Issue |")
            lines.append("|---|---|---|---|")
            for f in findings:
                lines.append(f"| `{f['source']}` | `{f['entry']}` | {f['risk']} | {f['issue']} |")
        else:
            lines.append("No economy findings.")
        Path(args.out_md).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_md).write_text("\n".join(lines) + "\n", encoding="utf-8")

    print(f"economy findings: {len(findings)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
