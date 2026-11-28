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


def write_json(pack_dir, rel_path, raw_json):
    target = ensure_under(pack_dir, pack_dir / rel_path)
    target.parent.mkdir(parents=True, exist_ok=True)
    payload = json.loads(raw_json)
    target.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    if len(sys.argv) != 3:
        raise SystemExit("Usage: import-questlog-from-csv.py <csv-dir> <pack-dir>")

    csv_dir = Path(sys.argv[1])
    pack_dir = Path(sys.argv[2])
    questlog_root = ensure_under(pack_dir, pack_dir / "config/questlog")

    if questlog_root.exists():
        shutil.rmtree(questlog_root)

    quest_rows = rows_as_dicts(csv_dir / "json-export.csv", ["File Path", "Quest ID", "Questlog JSON"])
    chapter_rows = rows_as_dicts(csv_dir / "chapters.csv", ["File Path", "Chapter ID", "Chapter JSON"])

    seen_ids = set()
    quest_ids = set()
    for row in quest_rows:
        quest_id = row["Quest ID"].strip()
        if quest_id in seen_ids:
            raise SystemExit(f"Duplicate quest id: {quest_id}")
        seen_ids.add(quest_id)
        quest_ids.add(quest_id)
        write_json(pack_dir, row["File Path"].strip(), row["Questlog JSON"])

    for row in chapter_rows:
        write_json(pack_dir, row["File Path"].strip(), row["Chapter JSON"])

    missing = []
    dep_rows = rows_as_dicts(csv_dir / "dependencies.csv", ["Parent Quest ID", "Child Quest ID"])
    for row in dep_rows:
        parent = row["Parent Quest ID"].strip()
        child = row["Child Quest ID"].strip()
        if parent and parent not in quest_ids:
            missing.append(parent)
        if child and child not in quest_ids:
            missing.append(child)
    if missing:
        unique = sorted(set(missing))
        raise SystemExit(f"Unknown dependency ids: {unique[:20]} ({len(unique)} total)")

    print(f"Imported {len(quest_rows)} Questlog quests and {len(chapter_rows)} chapters")


if __name__ == "__main__":
    main()
