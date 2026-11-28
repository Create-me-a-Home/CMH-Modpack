"""Check pinned upstream sources and the scope of the conservative overrides."""
import hashlib
import json
from pathlib import Path
import re
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def commands(text):
    return [s.strip() for s in text.splitlines() if s.strip() and not s.lstrip().startswith('#')]


def arguments(body):
    parts, start, depth, quoted, escaped = [], 0, 0, False, False
    for i, char in enumerate(body):
        if escaped:
            escaped = False
            continue
        if char == '\\' and quoted:
            escaped = True
            continue
        if char == '"':
            quoted = not quoted
        if quoted:
            continue
        if char in '{[':
            depth += 1
        elif char in '}]':
            depth -= 1
        elif char == ',' and depth == 0:
            parts.append(body[start:i])
            start = i + 1
    parts.append(body[start:])
    return parts


def canonical(line):
    # The changed selectors have no array literals. Scores/NBT compounds are
    # split structurally, not at their internal commas.
    def selector(match):
        args = arguments(match[2])
        prefix = line[:match.start()]
        # A Boolean existence test with limit=1 never consumes the chosen
        # entity. Preserve limit/count semantics, but ignore nearest ordering.
        if prefix.endswith(('if entity ', 'unless entity ')) and 'limit=1' in args:
            args = [a for a in args if a != 'sort=nearest']
        return '@' + match[1] + '[' + ','.join(sorted(args)) + ']'

    return re.sub(r'@([aeps])\[([^\[\]\n]*)\]', selector, line)


def main():
    entries = json.loads((ROOT / 'tools/datapack-cpu-overrides.json').read_text())
    total = 0
    for entry in entries:
        archive = ROOT / 'test-profiles/server-current/mods' / entry['jar']
        with zipfile.ZipFile(archive) as jar:
            original = jar.read(entry['entry'])
        assert hashlib.sha256(original).hexdigest() == entry['source_sha256'], (
            'Upstream changed; review override: ' + entry['target'])
        updated = (ROOT / entry['target']).read_bytes()
        assert hashlib.sha256(updated).hexdigest() == entry['sha256'], entry['target']
        before, after = commands(original.decode()), commands(updated.decode())
        if entry.get('validation') == 'ethereal_lance_type_branch':
            pick_re = re.compile(
                r'^execute if score #ethereal_lance\.type stellarity\.misc matches ([123]) '
                r'if score @s stellarity\.eol\.attack_duration matches ([^ ]+) '
                r'at @a\[distance=\.\.40\] run function '
                r'stellarity:mobs/eol/attacks/code/ethereal_lance/pick_point$')
            expected = {1: [], 2: [], 3: []}
            prefix_suffix = []
            for line in before:
                match = pick_re.match(line)
                if match:
                    expected[int(match[1])].append(match[2])
                else:
                    prefix_suffix.append(line)
            assert all(expected.values()), entry['target']
            branch_lines = [
                f'execute if score #ethereal_lance.type stellarity.misc matches {kind} '
                f'run function cmh_cpu:stellarity/eol/ethereal_lance_type_{kind}'
                for kind in (1, 2, 3)]
            assert [line for line in after if 'cmh_cpu:stellarity/eol/ethereal_lance_type_' in line] == branch_lines
            after_without_branches = [line for line in after if line not in branch_lines]
            assert after_without_branches == prefix_suffix, entry['target']
            for kind, durations in expected.items():
                helper = ROOT / f'kubejs/data/cmh_cpu/functions/stellarity/eol/ethereal_lance_type_{kind}.mcfunction'
                assert commands(helper.read_text()) == [
                    f'execute if score @s stellarity.eol.attack_duration matches {duration} '
                    'at @a[distance=..40] run function '
                    'stellarity:mobs/eol/attacks/code/ethereal_lance/pick_point'
                    for duration in durations]
            total += len(before)
            continue
        assert len(before) == len(after), entry['target']
        for number, (a, b) in enumerate(zip(before, after), 1):
            assert canonical(a) == canonical(b), (entry['target'], number, a, b)
            total += 1
    helper_entries = json.loads((ROOT / 'tools/datapack-cpu-helpers.json').read_text())
    for helper_entry in helper_entries:
        helper_path = ROOT / helper_entry['target']
        assert hashlib.sha256(helper_path.read_bytes()).hexdigest() == helper_entry['sha256'], helper_entry['target']
    print(f'PASS: {len(entries)} pinned overrides; {total} upstream commands and {len(helper_entries)} helpers verified.')


if __name__ == '__main__':
    main()
