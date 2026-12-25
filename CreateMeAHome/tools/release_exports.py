#!/usr/bin/env python3
"""Build release exports from one source of truth: the Packwiz Modrinth export.

1. <name>-client.mrpack : Modrinth format with overrides / client-overrides / server-overrides.
2. <name>-server.zip    : exactly what the mrpack installs in server mode (verified).
3. <name>-curseforge.zip: client mrpack install, CurseForge-hosted files as manifest refs,
                          everything else in overrides; every ref is checked against CurseForge.
"""
import argparse
import hashlib
import io
import json
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib
import urllib.request
import zipfile
from pathlib import Path

UA = {'User-Agent': 'cmh-release-exports'}
# Local jars have no metafile side: list the client-only ones here.
CLIENT_ONLY = ('resourcepacks/', 'shaderpacks/', 'options.txt', 'servers.dat', 'mods/cmh-book-piles-', 'mods/cmh-tweaks-', 'emotes/')
SERVER_ONLY = ('server.properties',)
MANIFEST_DIRS = ('mods/', 'resourcepacks/', 'shaderpacks/')  # CurseForge installs these by class
IGNORED_JAR_ENTRIES = ('META-INF/MANIFEST.MF',)
# Ember's Modding License: a launcher must download these jars from Modrinth, a server pack must not contain them.
DOWNLOAD_ONLY = ('mods/embersatlas-', 'mods/embersquesting-', 'mods/embersteamsandclaims-', 'mods/embersrestrictionslib-')
DOWNLOAD_NOTE = 'DOWNLOAD-EMBER-MODS.txt'


def sha(data, algo='sha1'):
    return hashlib.new(algo, data).hexdigest()


def fetch(url, cache, expected_sha1=None):
    key = expected_sha1 or sha(url.encode())
    target = cache / key
    if not target.exists():
        with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=120) as r:
            data = r.read()
        if expected_sha1 and sha(data) != expected_sha1:
            raise SystemExit(f'Hash incorrect pour {url}')
        target.write_bytes(data)
    return target.read_bytes()


def load_metafiles(pack_dir):
    """Map installed path (dir/filename) -> metafile data, for files indexed by Packwiz."""
    pack = tomllib.loads((pack_dir / 'pack.toml').read_text(encoding='utf-8'))
    index = tomllib.loads((pack_dir / pack['index']['file']).read_text(encoding='utf-8'))
    metas = {}
    for entry in index['files']:
        if entry.get('metafile'):
            meta = tomllib.loads((pack_dir / entry['file']).read_text(encoding='utf-8'))
            metas[(Path(entry['file']).parent / meta['filename']).as_posix()] = meta
    return pack, metas


def override_target(path, metas):
    meta = metas.get(path)
    side = meta.get('side', 'both') if meta else None
    if side == 'client' or (side is None and path.startswith(CLIENT_ONLY)):
        return 'client-overrides/'
    if side == 'server' or (side is None and path.startswith(SERVER_ONLY)):
        return 'server-overrides/'
    return 'overrides/'


def build_mrpack(raw, out, metas, launcher_name, launcher):
    with zipfile.ZipFile(raw) as src, zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as dst:
        for info in src.infolist():
            if info.is_dir():
                continue
            name = info.filename
            if name.startswith('overrides/'):
                rel = name[len('overrides/'):]
                name = override_target(rel, metas) + rel
            dst.writestr(name, src.read(info))
        dst.writestr('server-overrides/' + launcher_name, launcher)


def install(mrpack, side, cache):
    """Return {path: bytes} as a Modrinth-compliant installer would produce for `side`."""
    files = {}
    with zipfile.ZipFile(mrpack) as z:
        index = json.loads(z.read('modrinth.index.json'))
        for f in index['files']:
            if f.get('env', {}).get(side, 'required') == 'unsupported':
                continue
            data = fetch(f['downloads'][0], cache, f['hashes']['sha1'])
            if sha(data, 'sha512') != f['hashes']['sha512']:
                raise SystemExit(f'sha512 incorrect: {f["path"]}')
            files[f['path']] = data
        for prefix in ('overrides/', f'{side}-overrides/'):  # side overrides win
            for name in z.namelist():
                if name.startswith(prefix) and not name.endswith('/'):
                    files[name[len(prefix):]] = z.read(name)
    return index, files


def split_download_only(index, files):
    """Drop DOWNLOAD_ONLY jars from `files` and add DOWNLOAD_NOTE with the commands that fetch them."""
    urls = {f['path']: f['downloads'][0] for f in index['files']}
    paths = sorted(p for p in files if p.startswith(DOWNLOAD_ONLY))
    if not paths:
        return files
    lines = ["Ember's mods are under the Ember's Modding License, which forbids shipping them in a server pack.",
             'Run these commands in the server folder before the first start (curl comes with Windows 10+, macOS and Linux):', '']
    lines += [f'curl -L -o "{p}" "{urls[p]}"' for p in paths]
    out = {p: d for p, d in files.items() if p not in paths}
    out[DOWNLOAD_NOTE] = ('\n'.join(lines) + '\n').encode()
    return out


def write_zip(out, files):
    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
        for path in sorted(files):
            z.writestr(path, files[path])


def read_zip(path, prefix=''):
    with zipfile.ZipFile(path) as z:
        return {n[len(prefix):]: z.read(n) for n in z.namelist() if n.startswith(prefix) and not n.endswith('/')}


def is_resource_pack(names):
    return 'pack.mcmeta' in names and not any(n.endswith(('.class', 'fabric.mod.json')) for n in names)


def same_content(a, b):
    """Archives equal for the game: jars except build metadata (MANIFEST.MF), nested jars included;
    resource packs on what Minecraft reads (assets/, pack.mcmeta, pack.png), ignoring credits/readme files."""
    def entries(data):
        with zipfile.ZipFile(io.BytesIO(data)) as z:
            names = [n for n in z.namelist() if not n.endswith('/')]
            if is_resource_pack(names):
                names = [n for n in names if n.startswith('assets/') or n in ('pack.mcmeta', 'pack.png')]
            return {n: z.read(n) for n in names if n not in IGNORED_JAR_ENTRIES}
    try:
        ea, eb = entries(a), entries(b)
    except zipfile.BadZipFile:
        return False
    if ea.keys() != eb.keys():
        return False
    return all(ea[n] == eb[n] or (n.endswith('.jar') and same_content(ea[n], eb[n])) for n in ea)


def build_curseforge(out, pack, metas, client):
    manifest_files, overrides = [], {}
    for path, data in client.items():
        cf = metas.get(path, {}).get('update', {}).get('curseforge')
        if cf and path.startswith(MANIFEST_DIRS):
            manifest_files.append({'projectID': cf['project-id'], 'fileID': cf['file-id'], 'required': True,
                                   '_path': path})
        else:
            overrides[path] = data
    manifest = {
        'minecraft': {'version': pack['versions']['minecraft'],
                      'modLoaders': [{'id': 'fabric-' + pack['versions']['fabric'], 'primary': True}]},
        'manifestType': 'minecraftModpack', 'manifestVersion': 1,
        'name': pack['name'], 'version': pack['version'], 'author': pack.get('author', ''),
        'files': [{k: v for k, v in f.items() if k != '_path'} for f in sorted(manifest_files, key=lambda f: f['_path'])],
        'overrides': 'overrides',
    }
    files = {'manifest.json': json.dumps(manifest, indent=2).encode()}
    files.update({'overrides/' + p: d for p, d in overrides.items()})
    write_zip(out, files)
    return {(f['projectID'], f['fileID']): f['_path'] for f in manifest_files}


def rename_references(files, renames):
    """CurseForge installs manifest files under CurseForge's filename: point text configs
    (global_packs.toml, options.txt...) from the Modrinth filename {old: new} to it."""
    if not renames:
        return files
    pattern = re.compile(rb'(?<=[/"\'=\s])(' + b'|'.join(re.escape(o.encode()) for o in renames) + rb')')
    out = {}
    for path, data in files.items():
        if not path.endswith(('.jar', '.zip', '.png', '.ogg', '.nbt', '.dat')):
            data = pattern.sub(lambda m: renames[m.group(1).decode()].encode(), data)
        out[path] = data
    return out


def curseforge_files(cf_zip):
    """Resolve manifest refs through CurseForge (packwiz import): {(project, file): (filename, sha1)}."""
    with tempfile.TemporaryDirectory() as tmp:
        result = subprocess.run(['packwiz', 'curseforge', 'import', str(cf_zip), '-y'], cwd=tmp,
                                capture_output=True, text=True, encoding='utf-8', errors='replace')
        if result.returncode != 0:
            raise SystemExit('packwiz curseforge import a echoue:\n' + result.stderr[-2000:])
        resolved = {}
        for meta_path in Path(tmp).rglob('*.pw.toml'):
            meta = tomllib.loads(meta_path.read_text(encoding='utf-8'))
            cf = meta.get('update', {}).get('curseforge')
            if cf and meta['download'].get('hash-format') == 'sha1':
                resolved[(cf['project-id'], cf['file-id'])] = (meta['filename'], meta['download']['hash'])
        return resolved


def unavailable_projects(pack_dir, projects, workers=8):
    """Projects for which CurseForge serves no file for this Minecraft/loader (deleted, hidden or all rejected).
    packwiz import still resolves such files by id, but CurseForge refuses them in a modpack manifest."""
    from concurrent.futures import ThreadPoolExecutor

    def probe(project):
        with tempfile.TemporaryDirectory() as tmp:
            shutil.copy(pack_dir / 'pack.toml', tmp)
            Path(tmp, 'index.toml').write_text('hash-format = "sha256"\n', encoding='utf-8')
            r = subprocess.run(['packwiz', 'curseforge', 'add', '--addon-id', str(project), '-y'], cwd=tmp,
                               capture_output=True, text=True, encoding='utf-8', errors='replace')
            # Version-tag mismatches also fail here; only "has no files" proves the project is unusable.
            return project if 'has no files' in r.stdout + r.stderr else None

    with ThreadPoolExecutor(workers) as pool:
        return sorted(p for p in pool.map(probe, sorted(projects)) if p)


def verify_curseforge(cf_zip, refs, client, cache, pack_dir, resolved):
    errors, notes = [], []
    paths = {p: path for (p, _), path in refs.items()}
    for project in unavailable_projects(pack_dir, set(paths)):
        errors.append(f'{paths[project]}: projet CurseForge {project} sans fichier disponible (supprime ou masque)')
    for key, path in sorted(refs.items(), key=lambda kv: kv[1]):
        if key not in resolved:
            errors.append(f'{path}: reference CurseForge {key} introuvable')
            continue
        name, cf_sha1 = resolved[key]
        if cf_sha1 == sha(client[path]):
            continue
        url = f'https://edge.forgecdn.net/files/{key[1] // 1000}/{key[1] % 1000}/{urllib.request.quote(name)}'
        if same_content(fetch(url, cache, cf_sha1), client[path]):
            notes.append(f'{path}: contenu de jeu identique (metadonnees de build ou credits seulement) -> {key}')
        else:
            errors.append(f'{path}: contenu CurseForge different pour {key} ({name})')
    overrides = read_zip(cf_zip, 'overrides/')
    expected = {p: sha(d) for p, d in client.items() if p not in refs.values()}
    actual = {p: sha(d) for p, d in overrides.items()}
    if expected != actual:
        errors.append(f'overrides CurseForge differents du client mrpack: {sorted(set(expected) ^ set(actual))[:10]}')
    return errors, notes


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('pack', type=Path)
    ap.add_argument('--raw-mrpack', type=Path, required=True, help='packwiz modrinth export output')
    ap.add_argument('--dist', type=Path, required=True)
    ap.add_argument('--installer', default='1.1.2', help='Fabric server launcher version')
    ap.add_argument('--curseforge', action='store_true', help='also build the CurseForge zip (paused, see CURSEFORGE.md)')
    args = ap.parse_args()
    pack_dir = args.pack.resolve()
    pack, metas = load_metafiles(pack_dir)
    cache = args.dist / '.download-cache'
    cache.mkdir(parents=True, exist_ok=True)
    base = f'Create-Me-a-Home-{pack["version"]}'
    mc, loader = pack['versions']['minecraft'], pack['versions']['fabric']

    launcher_name = f'fabric-server-mc.{mc}-loader.{loader}-launcher.{args.installer}.jar'
    launcher = fetch(f'https://meta.fabricmc.net/v2/versions/loader/{mc}/{loader}/{args.installer}/server/jar', cache)
    mrpack = args.dist / f'{base}-client.mrpack'
    build_mrpack(args.raw_mrpack, mrpack, metas, launcher_name, launcher)

    server_index, server = install(mrpack, 'server', cache)
    server = split_download_only(server_index, server)
    server_zip = args.dist / f'{base}-server.zip'
    write_zip(server_zip, server)
    if {p: sha(d) for p, d in read_zip(server_zip).items()} != {p: sha(d) for p, d in server.items()}:
        raise SystemExit('Zip serveur different de l installation serveur du mrpack.')
    if not args.curseforge:
        print(f'mrpack: {mrpack}\nserveur: {server_zip} ({len(server)} fichiers, conforme au mrpack serveur)')
        print('CurseForge: en pause, pas de zip (voir CURSEFORGE.md).')
        return

    _, client = install(mrpack, 'client', cache)
    cf_zip = args.dist / f'{base}-curseforge.zip'
    refs = build_curseforge(cf_zip, pack, metas, client)
    resolved = curseforge_files(cf_zip)
    renames = {Path(path).name: resolved[key][0] for key, path in refs.items()
               if key in resolved and resolved[key][0] != Path(path).name}
    if renames:
        client = rename_references(client, renames)
        build_curseforge(cf_zip, pack, metas, client)
    errors, notes = verify_curseforge(cf_zip, refs, client, cache, pack_dir, resolved)
    notes += [f'Nom CurseForge different, configs reecrites: {o} -> {n}' for o, n in sorted(renames.items())]
    print('\n'.join(notes))
    print(f'mrpack: {mrpack}\nserveur: {server_zip} ({len(server)} fichiers, conforme au mrpack serveur)')
    print(f'CurseForge: {cf_zip} ({len(refs)} references, {len(client) - len(refs)} overrides)')
    if errors:
        cf_zip.unlink()
        raise SystemExit('Export CurseForge invalide, archive supprimee:\n' + '\n'.join(errors))
    print('References CurseForge verifiees: contenu identique au mrpack client.')


if __name__ == '__main__':
    main()
