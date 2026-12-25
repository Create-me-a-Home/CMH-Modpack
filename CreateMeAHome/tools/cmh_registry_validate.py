import argparse
import json
import re
import sys
import zipfile
from pathlib import Path

ID_RE = re.compile(r"(?<![A-Za-z0-9_.-])([a-z0-9_.-]+:[a-z0-9_./-]+)")

IGNORED_NAMESPACES = {
    "cmh",
    "embersquesting",
    "minecraft",
    "c",
    "fabric",
    "forge",
    "default",
}

KNOWN_VANILLA_INVALID = {
    "minecraft:camera",
    "minecraft:frame",
    "minecraft:flower_item",
}

KNOWN_INVALID = {
    "create:zeta_item",
    "gliders:glider",
    "gliders:hang_glider",
    "zipline:zipline_hook",
    "zipline:zipline_hook_launcher",
    "zipline:zipline_cable",
    "naturalist:animal_net",
    "naturalist:butterfly_net",
    "ribbits:frog_net",
    "smallships:ship_engine",
    "smallships:cargo_crate",
    "smallships:floating_dock",
    "villagersplus:village_sign",
    "village_healthcare:hospital_bed",
    "towns_and_towers:town_center",
    "tidal_towns:tidal_bridge",
    "camerapture:photo_album",
    "camerapture:photo_station",
    "camerapture:professional_camera",
}

KNOWN_INVALID_PREFIXES = (
    "automaticmemories:memory_",
    "spuds_shops:",
)

SCAN_SUFFIXES = {".json", ".js", ".toml", ".json5", ".properties", ".snbt", ".mcmeta"}
SCAN_DIRS = ("config", "kubejs", "defaultconfigs")


def load_jar_index(pack_dir):
    index = {}
    jar_dirs = [pack_dir / "mods", pack_dir / "test-profiles" / "server-current" / "mods"]
    for jar_dir in jar_dirs:
        if not jar_dir.exists():
            continue
        for jar in jar_dir.glob("*.jar"):
            try:
                with zipfile.ZipFile(jar) as zf:
                    for name in zf.namelist():
                        parts = name.split("/")
                        if len(parts) < 4:
                            continue
                        root, namespace = parts[0], parts[1]
                        if root not in {"assets", "data"}:
                            continue
                        if namespace not in index:
                            index[namespace] = {"jar": jar.name, "paths": set()}
                        index[namespace]["paths"].add(name)
            except zipfile.BadZipFile:
                continue
    return index


def expected_paths(namespace, path):
    clean = path.removesuffix(".json")
    return [
        f"assets/{namespace}/models/item/{clean}.json",
        f"assets/{namespace}/blockstates/{clean}.json",
        f"data/{namespace}/advancements/{clean}.json",
        f"data/{namespace}/recipes/{clean}.json",
        f"data/{namespace}/structures/{clean}.nbt",
        f"data/{namespace}/worldgen/structure/{clean}.json",
        f"data/{namespace}/tags/items/{clean}.json",
        f"data/{namespace}/tags/blocks/{clean}.json",
        f"data/{namespace}/tags/entity_types/{clean}.json",
    ]


def normalize_id(raw):
    rid = raw.strip(".,;)'\"")
    rid = re.sub(r"^\d+x", "", rid)
    return rid


def scan_source(pack_dir):
    refs = {}
    for dirname in SCAN_DIRS:
        root = pack_dir / dirname
        if not root.exists():
            continue
        for path in root.rglob("*"):
            if not path.is_file() or path.suffix.lower() not in SCAN_SUFFIXES:
                continue
            try:
                text = path.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            rel = path.relative_to(pack_dir).as_posix()
            for match in ID_RE.finditer(text):
                rid = normalize_id(match.group(1))
                if not rid or ":" not in rid:
                    continue
                refs.setdefault(rid, set()).add(rel)
    return refs


def validate(refs, jar_index, strict_missing):
    findings = []
    for rid, locations in sorted(refs.items()):
        namespace, path = rid.split(":", 1)
        verdict = None
        evidence = ""

        if rid in KNOWN_VANILLA_INVALID or rid in KNOWN_INVALID or any(rid.startswith(p) for p in KNOWN_INVALID_PREFIXES):
            verdict = "invalid-known"
            evidence = "audit suspicious/invalid ID list"
        elif namespace in IGNORED_NAMESPACES:
            continue
        elif namespace not in jar_index:
            if not strict_missing:
                continue
            verdict = "namespace-missing"
            evidence = "no installed JAR exposes this namespace"
        else:
            paths = jar_index[namespace]["paths"]
            candidates = expected_paths(namespace, path)
            found = [p for p in candidates if p in paths]
            if found:
                continue
            # Entity IDs and code-only registries may not have a direct JSON resource.
            if any(f"/{path}.json" in p or f"/{path}.nbt" in p for p in paths):
                continue
            if not strict_missing:
                continue
            verdict = "not-found-in-jar-resources"
            evidence = jar_index[namespace]["jar"]

        if verdict:
            findings.append(
                {
                    "id": rid,
                    "verdict": verdict,
                    "evidence": evidence,
                    "locations": sorted(locations),
                }
            )
    return findings


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--pack-dir", default=".")
    parser.add_argument("--out-json")
    parser.add_argument("--out-md")
    parser.add_argument("--strict-missing", action="store_true")
    args = parser.parse_args()

    pack_dir = Path(args.pack_dir).resolve()
    refs = scan_source(pack_dir)
    jar_index = load_jar_index(pack_dir)
    findings = validate(refs, jar_index, args.strict_missing)

    result = {
        "pack_dir": str(pack_dir),
        "ids_scanned": len(refs),
        "namespaces_indexed": sorted(jar_index.keys()),
        "finding_count": len(findings),
        "strict_missing": args.strict_missing,
        "findings": findings,
    }

    if args.out_json:
        Path(args.out_json).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_json).write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding="utf-8")

    if args.out_md:
        lines = [
            "# CMH Registry Validation",
            "",
            f"- IDs scanned: `{len(refs)}`",
            f"- Findings: `{len(findings)}`",
            "",
        ]
        if findings:
            lines.append("| ID | Verdict | Evidence | Locations |")
            lines.append("|---|---|---|---|")
            for f in findings:
                locs = "<br>".join(f["locations"][:8])
                if len(f["locations"]) > 8:
                    locs += f"<br>... +{len(f['locations']) - 8}"
                lines.append(f"| `{f['id']}` | {f['verdict']} | {f['evidence']} | {locs} |")
        else:
            lines.append("No invalid IDs found by the current validator.")
        Path(args.out_md).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_md).write_text("\n".join(lines) + "\n", encoding="utf-8")

    if findings:
        print(f"registry validation failed: {len(findings)} finding(s)")
        for f in findings[:25]:
            print(f"- {f['id']} [{f['verdict']}]")
        return 1

    print("registry validation ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
