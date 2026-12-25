import io
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from release_exports import (DOWNLOAD_NOTE, build_curseforge, override_target, read_zip, rename_references,  # noqa: E402
                             same_content, split_download_only)


def jar(entries):
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, 'w') as z:
        for name, data in entries.items():
            z.writestr(name, data)
    return buf.getvalue()


def test_override_target():
    metas = {'mods/a.jar': {'side': 'client'}, 'mods/b.jar': {'side': 'server'}, 'mods/c.jar': {'side': 'both'}}
    assert override_target('mods/a.jar', metas) == 'client-overrides/'
    assert override_target('mods/b.jar', metas) == 'server-overrides/'
    assert override_target('mods/c.jar', metas) == 'overrides/'
    assert override_target('resourcepacks/x/pack.mcmeta', {}) == 'client-overrides/'
    assert override_target('server.properties', {}) == 'server-overrides/'
    assert override_target('config/x.json', {}) == 'overrides/'


def test_same_content():
    nested_a = jar({'META-INF/MANIFEST.MF': 'ts=1', 'A.class': 'x'})
    nested_b = jar({'META-INF/MANIFEST.MF': 'ts=2', 'A.class': 'x'})
    a = jar({'META-INF/MANIFEST.MF': 'ts=1', 'Main.class': 'm', 'META-INF/jars/lib.jar': nested_a})
    b = jar({'META-INF/MANIFEST.MF': 'ts=2', 'Main.class': 'm', 'META-INF/jars/lib.jar': nested_b})
    assert same_content(a, b)
    assert not same_content(a, jar({'META-INF/MANIFEST.MF': 'ts=1', 'Main.class': 'CHANGED',
                                    'META-INF/jars/lib.jar': nested_a}))
    assert not same_content(a, b'not a zip')
    # Resource pack: credits removed (CurseForge "-FIX" upload) is equivalent, texture change is not.
    rp = {'pack.mcmeta': '{}', 'assets/minecraft/textures/a.png': 'px'}
    assert same_content(jar({**rp, 'Credits.txt': 'c', '__MACOSX/._Credits.txt': 'x'}), jar(rp))
    assert not same_content(jar(rp), jar({**rp, 'assets/minecraft/textures/a.png': 'other'}))


def test_rename_references():
    files = {'config/global_packs.toml': b'"resourcepacks/P(FA).zip",\n"resourcepacks/XP(FA).zip"',
             'options.txt': b'resourcePacks:["file/P(FA).zip"]', 'resourcepacks/P(FA).zip': b'P(FA).zip'}
    out = rename_references(files, {'P(FA).zip': 'P(FA)-FIX.zip'})
    assert out['config/global_packs.toml'] == b'"resourcepacks/P(FA)-FIX.zip",\n"resourcepacks/XP(FA).zip"'
    assert out['options.txt'] == b'resourcePacks:["file/P(FA)-FIX.zip"]'
    assert out['resourcepacks/P(FA).zip'] == b'P(FA).zip'
    assert rename_references(files, {}) is files


def test_curseforge_zip_has_no_directory_entries(tmp):
    # The audit must accept archives without an explicit 'overrides/' entry (zip does not need one).
    out = tmp / 'cf.zip'
    pack = {'name': 'p', 'version': '1', 'versions': {'minecraft': '1.20.1', 'fabric': '0.1'}}
    build_curseforge(out, pack, {}, {'config/a.txt': b'x'})
    with zipfile.ZipFile(out) as z:
        names = z.namelist()
    assert 'overrides/' not in names and any(n.startswith('overrides/') for n in names)
    assert read_zip(out, 'overrides/') == {'config/a.txt': b'x'}


def test_split_download_only():
    index = {'files': [{'path': 'mods/embersatlas-fabric-1.20.1-1.2.1.jar', 'downloads': ['https://cdn.modrinth.com/a.jar']},
                       {'path': 'mods/create.jar', 'downloads': ['https://cdn.modrinth.com/c.jar']}]}
    files = {'mods/embersatlas-fabric-1.20.1-1.2.1.jar': b'e', 'mods/create.jar': b'c'}
    out = split_download_only(index, files)
    assert set(out) == {'mods/create.jar', DOWNLOAD_NOTE}
    assert b'curl -L -o "mods/embersatlas-fabric-1.20.1-1.2.1.jar" "https://cdn.modrinth.com/a.jar"' in out[DOWNLOAD_NOTE]
    assert split_download_only(index, {'mods/create.jar': b'c'}) == {'mods/create.jar': b'c'}


if __name__ == '__main__':
    import tempfile
    test_override_target()
    test_same_content()
    test_rename_references()
    test_split_download_only()
    with tempfile.TemporaryDirectory() as d:
        test_curseforge_zip_has_no_directory_entries(Path(d))
    print('ok')
