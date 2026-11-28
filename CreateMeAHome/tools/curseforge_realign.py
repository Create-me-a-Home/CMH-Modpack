#!/usr/bin/env python3
"""Point [update.curseforge] file-id at the CurseForge file matching the current Modrinth file.

Run after `packwiz update`: packwiz keeps the old CurseForge file-id. For each metafile, the latest
CurseForge file for the pack's Minecraft/loader is fetched (packwiz API) and adopted only when its
content is identical, or game-equivalent (same_content), to the Modrinth download.
"""
import argparse
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from release_exports import fetch, same_content, sha  # noqa: E402


def latest_curseforge(pack_dir, project):
    with tempfile.TemporaryDirectory() as tmp:
        shutil.copy(pack_dir / 'pack.toml', tmp)
        Path(tmp, 'index.toml').write_text('hash-format = "sha256"\n', encoding='utf-8')
        subprocess.run(['packwiz', 'curseforge', 'add', '--addon-id', str(project), '-y'], cwd=tmp,
                       capture_output=True, text=True, encoding='utf-8', errors='replace')
        for meta_path in Path(tmp).rglob('*.pw.toml'):
            meta = tomllib.loads(meta_path.read_text(encoding='utf-8'))
            cf = meta.get('update', {}).get('curseforge', {})
            if cf.get('project-id') == project:
                return cf['file-id'], meta['filename'], meta['download']['hash']
    return None


def realign(pack_dir, metafile, cache):
    meta = tomllib.loads(metafile.read_text(encoding='utf-8'))
    cf = meta.get('update', {}).get('curseforge')
    if not cf:
        return f'{metafile.name}: pas de reference CurseForge'
    latest = latest_curseforge(pack_dir, cf['project-id'])
    if not latest:
        return f'{metafile.name}: AUCUN fichier CurseForge disponible (projet {cf["project-id"]})'
    file_id, name, cf_sha1 = latest
    modrinth = fetch(meta['download']['url'], cache)
    if cf_sha1 != sha(modrinth):
        url = f'https://edge.forgecdn.net/files/{file_id // 1000}/{file_id % 1000}/{urllib.request.quote(name)}'
        if not same_content(fetch(url, cache, cf_sha1), modrinth):
            return f'{metafile.name}: DIFFERENT - dernier fichier CurseForge {file_id} ({name}) != {meta["filename"]}'
    if file_id == cf['file-id']:
        return f'{metafile.name}: deja aligne ({file_id})'
    text = metafile.read_text(encoding='utf-8')
    text = re.sub(r'(\[update\.curseforge\][^\[]*?file-id = )\d+', rf'\g<1>{file_id}', text)
    metafile.write_text(text, encoding='utf-8')
    return f'{metafile.name}: {cf["file-id"]} -> {file_id}'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('pack', type=Path)
    ap.add_argument('metafiles', nargs='+', type=Path)
    args = ap.parse_args()
    pack_dir = args.pack.resolve()
    cache = pack_dir / 'dist' / '.download-cache'
    cache.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(8) as pool:
        results = list(pool.map(lambda m: realign(pack_dir, m, cache), args.metafiles))
    print('\n'.join(results))
    return 1 if any('DIFFERENT' in r or 'AUCUN' in r for r in results) else 0


if __name__ == '__main__':
    sys.exit(main())
