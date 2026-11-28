"""Checks the public repository before a push: no local path, e-mail address, token or private key in a tracked
text file, and no tracked file larger than 5 MB. Exit code 1 lists the problems.
Usage: python CreateMeAHome/tools/check_public.py   (from anywhere in the repository; checks staged and tracked files)
"""
import re, subprocess, sys
from pathlib import Path

MAX_BYTES = 5 * 1024 * 1024
LEAKS = re.compile(r'[A-Za-z]:[\\/]+Users[\\/]|AppData[\\/]+(Roaming|Local)[\\/]|'
                   r'[\w.+-]+@(?!users\.noreply\.github\.com)[\w-]+\.[a-z]{2,}\b|ghp_\w{20,}|github_pat_\w{20,}|mrp_\w{20,}|'
                   r'-----BEGIN [A-Z ]*PRIVATE KEY', re.I)
TEXT = {'.md', '.toml', '.json', '.json5', '.js', '.py', '.ps1', '.txt', '.properties', '.cfg', '.yml', '.yaml',
        '.mcfunction', '.mcmeta', '.snbt', '.conf', '.jsonc'}
# Public addresses found on review (third-party configs, credits); add one only after checking it.
ALLOWED = set()


def check(path, rel):
    problems = []
    if path.stat().st_size > MAX_BYTES:
        problems.append(f'{rel}: {path.stat().st_size // 1048576} MB')
    if path.suffix.lower() in TEXT:
        for n, line in enumerate(path.read_text(encoding='utf-8', errors='replace').splitlines(), 1):
            m = LEAKS.search(line)
            if m and m.group(0).lower() not in ALLOWED:
                problems.append(f'{rel}:{n}: {m.group(0)}')
    return problems


def main():
    root = Path(subprocess.run(['git', 'rev-parse', '--show-toplevel'], capture_output=True, text=True, check=True).stdout.strip())
    files = subprocess.run(['git', 'ls-files', '-c', '-o', '--exclude-standard'], cwd=root, capture_output=True, text=True,
                           encoding='utf-8', check=True).stdout.splitlines()
    problems = [p for f in files if (root / f).is_file() for p in check(root / f, f)]
    print('\n'.join(problems[:100]) if problems else f'{len(files)} files checked, nothing to report.')
    sys.exit(1 if problems else 0)


if __name__ == '__main__':
    main()
