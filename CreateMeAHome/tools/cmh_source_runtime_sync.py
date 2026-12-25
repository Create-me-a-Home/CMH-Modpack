import argparse
import hashlib
import json
import sys
from pathlib import Path

CHECK_DIRS = ["config/embersquesting", "kubejs"]
RUNTIME_ONLY_FILES = {
    "kubejs": {
        "README.txt",
        "config/common.properties",
    },
}


def file_hash(path):
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def manifest(root, subdir):
    base = root / subdir
    result = {}
    if not base.exists():
        return result
    for path in base.rglob("*"):
        if path.is_file():
            rel = path.relative_to(base).as_posix()
            result[rel] = file_hash(path)
    return result


def without_runtime_only(subdir, files):
    ignored = RUNTIME_ONLY_FILES.get(subdir, set())
    if not ignored:
        return files
    return {rel: digest for rel, digest in files.items() if rel not in ignored}


def compare(source_root, runtime_root):
    checks = []
    for subdir in CHECK_DIRS:
        src = manifest(source_root, subdir)
        run = without_runtime_only(subdir, manifest(runtime_root, subdir))
        src_keys = set(src)
        run_keys = set(run)
        changed = sorted(k for k in src_keys & run_keys if src[k] != run[k])
        checks.append(
            {
                "subdir": subdir,
                "source_count": len(src),
                "runtime_count": len(run),
                "missing_in_runtime": sorted(src_keys - run_keys),
                "extra_in_runtime": sorted(run_keys - src_keys),
                "changed": changed,
            }
        )
    return checks


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--pack-dir", default=".")
    parser.add_argument("--runtime-dir", default="test-profiles/server-current")
    parser.add_argument("--out-json")
    parser.add_argument("--out-md")
    args = parser.parse_args()

    pack_dir = Path(args.pack_dir).resolve()
    runtime_dir = (pack_dir / args.runtime_dir).resolve()
    checks = compare(pack_dir, runtime_dir)
    mismatch_count = sum(
        len(c["missing_in_runtime"]) + len(c["extra_in_runtime"]) + len(c["changed"])
        for c in checks
    )

    result = {
        "source": str(pack_dir),
        "runtime": str(runtime_dir),
        "mismatch_count": mismatch_count,
        "checks": checks,
    }

    if args.out_json:
        Path(args.out_json).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_json).write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding="utf-8")

    if args.out_md:
        lines = [
            "# CMH Source Runtime Sync",
            "",
            f"- Source: `{pack_dir}`",
            f"- Runtime: `{runtime_dir}`",
            f"- Mismatches: `{mismatch_count}`",
            "",
        ]
        for c in checks:
            lines.append(f"## {c['subdir']}")
            lines.append(f"- Source files: `{c['source_count']}`")
            lines.append(f"- Runtime files: `{c['runtime_count']}`")
            for key in ("missing_in_runtime", "extra_in_runtime", "changed"):
                values = c[key]
                lines.append(f"- {key}: `{len(values)}`")
                for value in values[:20]:
                    lines.append(f"  - `{value}`")
                if len(values) > 20:
                    lines.append(f"  - ... +{len(values) - 20}")
            lines.append("")
        Path(args.out_md).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out_md).write_text("\n".join(lines), encoding="utf-8")

    if mismatch_count:
        print(f"source/runtime sync failed: {mismatch_count} mismatch(es)")
        return 1
    print("source/runtime sync ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
