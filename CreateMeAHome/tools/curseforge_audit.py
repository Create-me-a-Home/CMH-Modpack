#!/usr/bin/env python3
"""Audit indexed Packwiz client files and a generated CurseForge archive."""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import sys
import tomllib
import zipfile

sys.path.insert(0, str(Path(__file__).parent))
from release_exports import MANIFEST_DIRS  # noqa: E402


def read_toml(path):
    with path.open('rb') as stream:
        return tomllib.load(stream)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('pack', type=Path)
    parser.add_argument('--report', type=Path, required=True)
    parser.add_argument('--archive', type=Path)
    args = parser.parse_args()
    root = args.pack.resolve()
    pack = read_toml(root / 'pack.toml')
    index = read_toml(root / pack['index']['file'])
    rows, refs, errors, orphans = [], [], [], {}
    for entry in index['files']:
        path = entry['file']
        if not entry.get('metafile'):
            if path.lower().startswith('mods/') and path.lower().endswith('.jar'):
                rows.append({'status': 'orphelin_a_verifier', 'path': path, 'name': Path(path).name,
                             'filename': Path(path).name, 'side': 'both'})
                orphans['overrides/' + path] = (index.get('hash-format', 'sha256'), entry['hash'])
            continue
        meta = read_toml(root / path)
        if meta.get('side', 'both') == 'server':
            continue
        cf = meta.get('update', {}).get('curseforge', {})
        project, file_id = cf.get('project-id'), cf.get('file-id')
        # Only these directories can be manifest refs; anything else (e.g. Paxi datapacks) ships in overrides.
        valid = (type(project) is int and project > 0 and type(file_id) is int and file_id > 0
                 and path.startswith(MANIFEST_DIRS))
        mr = meta.get('update', {}).get('modrinth', {})
        rows.append({'status': 'reference_a_verifier' if valid else 'orphelin_a_verifier',
                     'path': path, 'name': meta.get('name', ''),
                     'filename': meta.get('filename', ''), 'side': meta.get('side', 'both'),
                     'curseforge_project_id': project or '', 'curseforge_file_id': file_id or '',
                     'modrinth_project': mr.get('mod-id', ''), 'modrinth_version': mr.get('version', ''),
                     'download_url': meta.get('download', {}).get('url', '')})
        if valid:
            refs.append((project, file_id))
        else:
            filename = meta.get('filename', '')
            download = meta.get('download', {})
            if not filename or '/' in filename or '\\' in filename:
                errors.append(f'Nom de fichier invalide: {path}')
            elif download.get('hash-format') not in ('sha1', 'sha256', 'sha512') or not download.get('hash'):
                errors.append(f'Hash non pris en charge pour le fichier orphelin: {path}')
            else:
                dest = 'overrides/' + (Path(path).parent / filename).as_posix()
                if dest in orphans:
                    errors.append(f'Plusieurs fichiers correspondent a {dest}')
                orphans[dest] = (download['hash-format'], download['hash'])
    if len(set(refs)) != len(refs):
        errors.append('References CurseForge en double dans les metadonnees.')
    args.report.parent.mkdir(parents=True, exist_ok=True)
    with args.report.open('w', newline='', encoding='utf-8-sig') as stream:
        fields = ['status', 'path', 'name', 'filename', 'side', 'curseforge_project_id',
                  'curseforge_file_id', 'modrinth_project', 'modrinth_version', 'download_url']
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)
    if args.archive:
        with zipfile.ZipFile(args.archive) as archive:
            names = archive.namelist()
            if len(names) != len(set(names)):
                errors.append('Archive: entrees en double.')
            if 'manifest.json' not in names or not any(n.startswith('overrides/') for n in names):
                errors.append('Archive: manifest.json ou overrides/ absent.')
            else:
                manifest = json.loads(archive.read('manifest.json'))
                actual = [(item.get('projectID'), item.get('fileID')) for item in manifest.get('files', [])]
                if sorted(actual) != sorted(refs):
                    errors.append('Archive: references du manifeste differentes des metadonnees client.')
                if (manifest.get('name') != pack['name'] or manifest.get('version') != pack['version']
                        or manifest.get('minecraft', {}).get('version') != pack['versions']['minecraft']
                        or not any(loader.get('id') == 'fabric-' + pack['versions']['fabric'] and loader.get('primary')
                                   for loader in manifest.get('minecraft', {}).get('modLoaders', []))):
                    errors.append('Archive: nom, version, Minecraft ou Fabric incorrect.')
            jars = [name for name in names if name.lower().startswith('overrides/mods/') and name.lower().endswith('.jar')]
            unexpected = [name for name in jars if name not in orphans]
            if unexpected:
                errors.append('Archive: JAR inattendus dans overrides/mods: ' + ', '.join(unexpected))
            for name, (algorithm, expected_hash) in orphans.items():
                if name not in names:
                    errors.append(f'Archive: fichier orphelin absent: {name}')
                    continue
                digest = hashlib.new(algorithm)
                with archive.open(name) as stream:
                    for chunk in iter(lambda: stream.read(1024 * 1024), b''):
                        digest.update(chunk)
                if digest.hexdigest().lower() != expected_hash.lower():
                    errors.append(f'Archive: hash du fichier orphelin incorrect: {name}')
            forbidden = [name for name in names if name.lower().startswith(('overrides/dist/', 'overrides/exports/', 'overrides/test-reports/', 'overrides/scripts/'))]
            if forbidden:
                errors.append('Archive: fichiers internes: ' + ', '.join(forbidden))
    missing = sum(row['status'] == 'orphelin_a_verifier' for row in rows)
    print(f'Audit CurseForge: {len(rows)} fichiers client indexes, {missing} fichiers orphelins. Rapport: {args.report}')
    if errors:
        print('\n'.join(errors[:10]), file=sys.stderr)
        if len(errors) > 10:
            print(f'... {len(errors) - 10} autres problemes; consulter le rapport.', file=sys.stderr)
        return 1
    print('Controle structurel reussi. Verifier les versions, droits et approbations CurseForge avant publication.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
