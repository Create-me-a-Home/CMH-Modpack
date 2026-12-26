#!/usr/bin/env python3
"""Client FPS benchmark: same world, same spot, same time and weather; one pack variant per pass.

Profile and server: CMH_TEST_PROFILE, CMH_TEST_SERVER (ports read from its server.properties).
Prerequisite: the test server runs with RCON (run-client-server-smoke.ps1 -EnableBenchmarkRcon -KeepRunning)
and the test profile was synced from the pack. Variants only touch the test profile and are reverted after
each pass. A KubeJS client probe logs the FPS every second; optionally spark saves a local profile.
--scene selects a gameplay workload; --mspt records server tick durations via spark.
"""
import argparse
import json
import os
import re
import shutil
import socket
import statistics
import struct
import subprocess
import sys
import time
from datetime import datetime, timedelta
from pathlib import Path

PACK = Path(__file__).resolve().parents[1]
PROFILE = Path(os.environ.get('CMH_TEST_PROFILE', Path(os.environ['APPDATA']) / 'ModrinthApp' / 'profiles' / 'cmh-benchmark-smoke'))
SERVER = Path(os.environ.get('CMH_TEST_SERVER', PACK / 'test-profiles' / 'server-current'))
PROPS = dict(l.split('=', 1) for l in (SERVER / 'server.properties').read_text(encoding='utf-8').splitlines()
             if '=' in l and not l.startswith('#')) if (SERVER / 'server.properties').exists() else {}
SERVER_PORT = int(PROPS.get('server-port', 25565))
RCON_PORT = int(PROPS.get('rcon.port', 25575))
PLAYER = os.environ.get('CMH_PLAYER', 'Peyrlac')  # Minecraft name of the test account
PROBE = PROFILE / 'kubejs' / 'client_scripts' / 'zz_cmh_perf_probe.js'
DISABLED = '.cmhbench-disabled'
LAST_FLIGHT_X = 0

# Mods that change behaviour when the window is unfocused or idle: always off while benchmarking.
ALWAYS_OFF = ['dynamic-fps', 'dynamic_fps', 'AFKcamera']
AMBIENCE = ['BiomeParticleWeather', 'AmbientEnvironment', 'wakes', 'wavify', 'Windy_', 'puddleflood',
            'mc2_interactivefoliage', 'make_bubbles_pop', 'Boids', 'Chroma Lights', 'particlerain', 'coolrain']
ENTITY_MODELS = ['entity_model_features', 'entity_texture_features']
# Client-only ambience mods: the "both" ones register content, so dropping them client-side breaks the join.
AMBIENCE_CLIENT = ['AmbientEnvironment', 'wakes', 'wavify', 'Windy_', 'mc2_interactivefoliage', 'make_bubbles_pop']
FA_EXTRAS = ['FA+All_Extensions', 'FA+Player']
EMF_TUNED = {'animationLODDistance': 12, 'retainDetailOnLowFps': False, 'retainDetailOnLargerMobs': False,
             'modelUpdateFrequency': 'Low'}

SHADER_MEDIUM = {'SHADOW_QUALITY': '2', 'shadowDistance': '128.0', 'LIGHTSHAFT_QUALI_DEFINE': '1',
                 'BLOCK_REFLECT_QUALITY': '1', 'ENTITY_SHADOW': '-1'}

VARIANTS = {
    'baseline': {},
    'shaders_off': {'shaders': False},
    'makeup': {'shader_pack': 'MakeUp-UltraFast-9.6b.zip'},
    'no_rp': {'shaders': False, 'resource_packs': False},
    'no_emf': {'shaders': False, 'disable': ENTITY_MODELS},
    'no_ambience': {'shaders': False, 'disable': AMBIENCE},
    'lean': {'shaders': False, 'resource_packs': False, 'disable': ENTITY_MODELS + AMBIENCE},
    'ambience_client': {'shaders': False, 'disable': AMBIENCE_CLIENT},
    # Interactive Foliage costs about 7 % of FPS with shaders, mostly on the GPU (spark, 2026-12-24/25).
    'no_foliage': {'disable': ['mc2_interactivefoliage']},
    # Its "adaptive" distance moves foliage of 5 chunks around (render distance 12); "performance" only 2.
    # The pack ships "performance" in config/yosbr since 1.2.0-beta.4.
    'foliage_performance': {'json': {'config/mc2_interactivefoliage.json': {'gpuDistance': 'performance'}}},
    'fa_core': {'shaders': False, 'drop_packs': FA_EXTRAS},
    # CIT Resewn attaches a cache to every ItemStack (about 1.6 GB of a 6 GB heap in this pack).
    'no_cit': {'disable': ['citresewn']},
    # Tips makes Aether reload every resource once more right after startup.
    'no_cit_tips': {'disable': ['citresewn', 'Tips-']},
    # A/B for the CMH Tweaks addon (Gliders and Aether patches).
    'no_tweaks': {'disable': ['cmh-tweaks']},
    'emf_tuned': {'shaders': False, 'json': {'config/entity_model_features.json': EMF_TUNED}},
    'emf_tuned_core': {'shaders': False, 'drop_packs': FA_EXTRAS,
                       'json': {'config/entity_model_features.json': EMF_TUNED}},
    # Complementary "MEDIUM" profile (the shader default is HIGH), with and without entity shadows.
    'shader_medium': {'shader_opts': SHADER_MEDIUM},
    'shader_medium_entity_shadow': {'shader_opts': {**SHADER_MEDIUM, 'ENTITY_SHADOW': '1'}},
}


def rcon(cmd, password, port=RCON_PORT):
    with socket.create_connection(('127.0.0.1', port), timeout=15) as s:
        def send(req_id, kind, body):
            data = struct.pack('<ii', req_id, kind) + body.encode('utf-8') + b'\x00\x00'
            s.sendall(struct.pack('<i', len(data)) + data)

        def recv():
            size = struct.unpack('<i', s.recv(4))[0]
            buf = b''
            while len(buf) < size:
                buf += s.recv(size - len(buf))
            return struct.unpack('<ii', buf[:8])[0], buf[8:-2].decode('utf-8', 'replace')

        send(1, 3, password)
        if recv()[0] == -1:
            raise SystemExit('RCON: mot de passe refuse')
        send(2, 2, cmd)
        return recv()[1]


def backup(path, saved):
    if path.exists() and path not in saved:
        saved[path] = path.read_bytes()


def set_option(text, key, value):
    pattern = re.compile(rf'(?m)^{re.escape(key)}:.*$')
    return pattern.sub(f'{key}:{value}', text) if pattern.search(text) else text.rstrip('\n') + f'\n{key}:{value}\n'


def apply_variant(v, args, saved, renamed):
    opts = PROFILE / 'options.txt'
    backup(opts, saved)
    text = opts.read_text(encoding='utf-8')
    for key, value in [('maxFps', '260'), ('enableVsync', 'false'), ('fullscreen', str(args.borderless).lower()),
                       ('renderDistance', str(args.render_distance)), ('pauseOnLostFocus', 'false')]:
        text = set_option(text, key, value)
    opts.write_text(text, encoding='utf-8')

    iris = PROFILE / 'config' / 'iris.properties'
    backup(iris, saved)
    if iris.exists():
        t = iris.read_text(encoding='utf-8')
        t = re.sub(r'(?m)^enableShaders=.*$', f'enableShaders={str(v.get("shaders", True)).lower()}', t)
        if v.get('shader_pack'):
            t = re.sub(r'(?m)^shaderPack=.*$', f'shaderPack={v["shader_pack"]}', t)
        iris.write_text(t, encoding='utf-8')

    if v.get('resource_packs') is False:
        gp = PROFILE / 'config' / 'global_packs.toml'
        backup(gp, saved)
        # The list ends on a line holding only "]" (file names contain brackets, e.g. "[Let's Do] Seashells").
        gp.write_text(re.sub(r'(?ms)^required = \[\n.*?^\]', 'required = []', gp.read_text(encoding='utf-8'), count=1),
                      encoding='utf-8')
        backup(opts, saved)
        opts.write_text(set_option(opts.read_text(encoding='utf-8'), 'resourcePacks', '["vanilla","fabric"]'), encoding='utf-8')

    if v.get('drop_packs'):
        gp = PROFILE / 'config' / 'global_packs.toml'
        backup(gp, saved)
        lines = gp.read_text(encoding='utf-8').splitlines(keepends=True)
        gp.write_text(''.join(l for l in lines if not any(d in l for d in v['drop_packs'])), encoding='utf-8')
        opts.write_text(re.sub('|'.join(r'"file/' + re.escape(d) + r'[^"]*",?' for d in v['drop_packs']), '',
                               opts.read_text(encoding='utf-8')), encoding='utf-8')

    if v.get('shader_opts'):
        pack = re.search(r'(?m)^shaderPack=(.*)$', iris.read_text(encoding='utf-8'))[1].strip()
        path = PROFILE / 'shaderpacks' / f'{pack}.txt'
        if path.exists():
            backup(path, saved)
        else:
            saved[path] = None  # created by the variant: deleted on restore
        path.write_text(''.join(f'{k}={val}\n' for k, val in v['shader_opts'].items()), encoding='utf-8')

    for rel, values in v.get('json', {}).items():
        path = PROFILE / rel
        backup(path, saved)
        data = json.loads(path.read_text(encoding='utf-8'))
        data.update(values)
        path.write_text(json.dumps(data, indent=2), encoding='utf-8')

    for prefix in ALWAYS_OFF + v.get('disable', []):
        for jar in (PROFILE / 'mods').glob(f'{prefix}*.jar'):
            target = jar.with_name(jar.name + DISABLED)
            jar.rename(target)
            renamed.append((target, jar))


def restore(saved, renamed):
    for target, jar in renamed:
        if target.exists():
            target.rename(jar)
    for path, data in saved.items():
        if data is None:
            path.unlink(missing_ok=True)
        else:
            path.write_bytes(data)
    PROBE.unlink(missing_ok=True)


def write_probe(spark_after_seconds, spark_seconds, spark_command=None):
    spark = ''
    if spark_after_seconds:
        # Wall clock, not ticks: loading freezes slow client ticks and would start the profile late.
        spark = f'''
  if (!cmhPerfFirst) cmhPerfFirst = Date.now()
  if (!cmhPerfSpark && Date.now() - cmhPerfFirst >= {spark_after_seconds * 1000}) {{
    cmhPerfSpark = true
    Client.player.connection.sendCommand('{spark_command or f"sparkc profiler start --timeout {spark_seconds} --save-to-file"}')
    console.info('CMHPERF spark start')
  }}'''
    PROBE.parent.mkdir(parents=True, exist_ok=True)
    PROBE.write_text(f'''// Test-only probe written by tools/perf_bench.py; never shipped.
let cmhPerfTicks = 0
let cmhPerfFirst = 0
let cmhPerfSpark = false
ClientEvents.tick(event => {{
  if (!Client.player) return
  cmhPerfTicks++
  if (cmhPerfTicks % 20 === 0) console.info(`CMHPERF fps=${{Client.getFps()}} focus=${{Client.isWindowActive()}}`){spark}
}})
''', encoding='utf-8')


def client_alive():
    pid_path = PROFILE / 'direct-client.pid'
    if not pid_path.exists():
        return False
    out = subprocess.run(['tasklist', '/FI', f'PID eq {pid_path.read_text().strip()}'], capture_output=True, text=True)
    return pid_path.read_text().strip() in out.stdout


def stop_client(password):
    pid_path = PROFILE / 'direct-client.pid'
    if pid_path.exists():
        subprocess.run(['taskkill', '/F', '/T', '/PID', pid_path.read_text().strip()], capture_output=True)
        pid_path.unlink(missing_ok=True)
    # A killed client stays listed on the server for ~30 s and would fake the next pass's join.
    rcon(f'kick {PLAYER}', password)
    for _ in range(30):
        if PLAYER not in rcon('list', password):
            break
        time.sleep(2)
    time.sleep(3)


def probe_samples(since):
    log = PROFILE / 'logs' / 'kubejs' / 'client.log'
    if not log.exists():
        return []
    out = []
    for line in log.read_text(encoding='utf-8', errors='replace').splitlines():
        m = re.match(r'\[(\d\d):(\d\d):(\d\d)\].*CMHPERF fps=(\d+)(?: focus=(\w+))?', line)
        if m:
            t = since.replace(hour=int(m[1]), minute=int(m[2]), second=int(m[3]), microsecond=0)
            if t >= since:
                out.append((t, int(m[4]), m[5] != 'false'))
    return out


def clean_text(text):
    return re.sub(r'§.', '', text)


def parse_locate(text):
    m = re.search(r'The nearest minecraft:village_plains is at \[(-?\d+),\s*~,\s*(-?\d+)\]', clean_text(text))
    return (int(m[1]), int(m[2])) if m else None


def parse_spark(text):
    clean = clean_text(text)
    number = r'\*?(\d+(?:\.\d+)?)'
    tps = re.search(r'TPS from last 5s,\s*10s,\s*1m,\s*5m,\s*15m:\s*' +
                    r'\s*,\s*'.join([number] * 5), clean)
    durations = re.search(r'Tick durations \(min/med/95%ile/max ms\) from last 10s,\s*1m:\s*' +
                          r'\s*/\s*'.join([number] * 4) + r'\s*;\s*' +
                          r'\s*/\s*'.join([number] * 4), clean)
    if not tps or not durations:
        return {'mspt_raw': text[:500]}
    values = list(map(float, durations.groups()))
    return {'tps': list(map(float, tps.groups())),
            'mspt': {period: dict(zip(('min', 'med', 'p95', 'max'), values[i:i + 4]))
                     for period, i in [('10s', 0), ('1m', 4)]}}


def scene_setup(scene, password, state, flight_speed):
    global LAST_FLIGHT_X
    for cmd in ['gamerule doDaylightCycle false', 'gamerule doWeatherCycle false', 'time set 6000',
                'weather clear', f'tp {PLAYER} ~ ~ ~ 0 10']:
        rcon(cmd, password)
    if scene == 'flight':
        x = max(200000 + 8192 * (int(time.time() // 60) % 3000), LAST_FLIGHT_X + 8192)
        LAST_FLIGHT_X = x
        state.update(start=[x, 180, 0], flight_speed=flight_speed)
        rcon(f'tp {PLAYER} {x} 180 0 -90 15', password)
    elif scene == 'storm':
        rcon('weather thunder', password)
    elif scene == 'village_night':
        pos = parse_locate(rcon('locate structure minecraft:village_plains', password))
        if pos is None:
            raise ValueError('village introuvable')
        difficulty = re.search(r'The difficulty is\s+(peaceful|easy|normal|hard)',
                               clean_text(rcon('difficulty', password)), re.I)
        if not difficulty:
            raise ValueError('difficulte illisible')
        state.update(start=[pos[0], 110, pos[1]], difficulty=difficulty[1].lower())
        rcon(f'tp {PLAYER} {pos[0]} 110 {pos[1]} 0 30', password)
        rcon('time set 18000', password)
        rcon('difficulty normal', password)
        time.sleep(5)  # the heightmap below needs the village chunks loaded
        for mob, count in [('zombie', 6), ('skeleton', 4), ('spider', 4)]:
            for i in range(count):
                rcon(f'execute positioned {pos[0] + i - count // 2} 0 {pos[1] + 4} '
                     'positioned over motion_blocking_no_leaves run summon '
                     f'minecraft:{mob} ~ ~ ~ ' '{Tags:["cmhbench"],PersistenceRequired:1b}', password)
    elif scene == 'create_factory':
        state['start'] = [-2984, 130, -2916]
        state['built'] = True
        rcon(f'tp {PLAYER} -2984 130 -2916 0 50', password)
        time.sleep(5)
        rcon('fill -3000 99 -3000 -2968 99 -2832 minecraft:stone', password)
        for row in range(8):
            z = -3000 + 24 * row
            # Blockstates match Create 6.0.8 assets; the drive train itself is untested in game.
            rcon(f'setblock -3000 100 {z} create:creative_motor[facing=east]', password)
            rcon(f'fill -2999 100 {z} -2968 100 {z} create:shaft[axis=x]', password)
            for n in range(4, 33, 4):
                rcon(f'setblock {-3000 + n} 100 {z} create:cogwheel[axis=x]', password)
            # Presses sit in the shaft line (axis along facing), between cogwheels.
            for n in range(6, 33, 8):
                rcon(f'setblock {-3000 + n} 100 {z} create:mechanical_press[facing=east]', password)


def scene_step(state, password, elapsed):
    x, y, z = state['start']
    rcon(f'tp {PLAYER} {x + state["flight_speed"] * elapsed:.2f} {y} {z} -90 15', password)


def scene_teardown(scene, password, state):
    if scene == 'village_night' and 'difficulty' in state:
        try:
            rcon('kill @e[tag=cmhbench]', password)
        finally:
            rcon(f'difficulty {state["difficulty"]}', password)
    elif scene == 'create_factory' and state.get('built'):
        rcon('fill -3000 99 -3000 -2968 101 -2832 minecraft:air', password)


def run_variant(name, args):
    v = VARIANTS[name]
    saved, renamed = {}, []
    spark_jar = None
    result = {'variant': name, 'scene': args.scene, 'scene_parameters': {}}
    try:
        apply_variant(v, args, saved, renamed)
        spark_ticks = 0
        if args.spark or args.heap:
            src = next(SERVER.glob('mods/spark-*.jar'))
            spark_jar = PROFILE / 'mods' / src.name
            shutil.copy(src, spark_jar)
            spark_ticks = args.warmup + 5
        write_probe(spark_ticks, args.measure, 'sparkc heapsummary --save-to-file' if args.heap else None)
        (PROFILE / 'logs' / 'kubejs' / 'client.log').unlink(missing_ok=True)
        start = datetime.now()
        subprocess.run(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File',
                        str(PACK / 'scripts' / 'launch-client-direct.ps1'), '-ProfileName', PROFILE.name,
                        '-Server', f'127.0.0.1:{SERVER_PORT}', '-Width', str(args.width), '-Height', str(args.height),
                        '-MemoryMb', str(args.client_memory)],
                       capture_output=True, text=True, timeout=120,
                       env={**os.environ, 'CMH_JVM_ARGS': args.client_jvm_args,
                            'CMH_GAME_ARGS': '--borderless' if args.borderless else ''})
        deadline = time.time() + args.join_timeout
        while time.time() < deadline and PLAYER not in rcon('list', args.rcon_password):
            if not client_alive():
                result['error'] = 'client arrete avant le join'
                return result
            time.sleep(5)
        if PLAYER not in rcon('list', args.rcon_password):
            result['error'] = 'pas de join avant le timeout'
            return result
        time.sleep(5)
        joined = datetime.now()
        try:
            scene_setup(args.scene, args.rcon_password, result['scene_parameters'], args.flight_speed)
        except ValueError as exc:
            result['error'] = str(exc)
            return result
        scene_ready = datetime.now() if args.scene != 'default' else joined
        if args.scene == 'flight':
            measure_start = time.monotonic() + args.warmup
            for step in range(1, args.measure * 2 + 1):
                target = measure_start + step * 0.5
                time.sleep(max(0, target - time.monotonic()))
                scene_step(result['scene_parameters'], args.rcon_password, step * 0.5)
            if args.mspt:
                result.update(parse_spark(rcon('spark tps', args.rcon_password)))
            time.sleep(5)
        else:
            if args.mspt:
                time.sleep(args.warmup + args.measure)
                result.update(parse_spark(rcon('spark tps', args.rcon_password)))
                time.sleep(5)
            else:
                time.sleep(args.warmup + args.measure + 5)
        t0 = scene_ready + timedelta(seconds=args.warmup)
        t1 = t0 + timedelta(seconds=args.measure)
        window = [(f, focus) for t, f, focus in probe_samples(start) if t0 <= t < t1]
        fps = [f for f, _ in window]
        # In borderless or windowed mode the window can lose focus to other apps (drivers may cap background FPS).
        focused = [f for f, focus in window if focus]
        if args.spark or args.heap:
            deadline = time.time() + 180
            pattern = '*.sparkheap' if args.heap else '*.sparkprofile'
            while time.time() < deadline and not any(f.stat().st_mtime > start.timestamp()
                                                     for f in PROFILE.rglob(pattern)):
                time.sleep(5)
        if not fps:
            result['error'] = 'fenetre de mesure vide'
            return result
        fps_sorted = sorted(fps)
        result.update({'samples': len(fps), 'avg': round(statistics.mean(fps), 1),
                'median': statistics.median(fps), 'p5': fps_sorted[max(0, len(fps) // 20 - 1)],
                'min': fps_sorted[0], 'focused_share': round(len(focused) / len(fps), 2),
                'focused_avg': round(statistics.mean(focused), 1) if focused else None, 'series': fps})
        return result
    finally:
        try:
            scene_teardown(args.scene, args.rcon_password, result['scene_parameters'])
        except BaseException as exc:
            result['teardown_error'] = str(exc)
        stop_client(args.rcon_password)
        restore(saved, renamed)
        if spark_jar:
            spark_jar.unlink(missing_ok=True)


JAVA = Path(os.environ['APPDATA']) / 'ModrinthApp/meta/java_versions/zulu17.68.203-ca-jre17.0.20.1-win_x64/bin/java.exe'


def start_server(args):
    """Server stdout goes straight to a file: a pipe left unread blocks the server thread (watchdog crash)."""
    try:
        rcon('list', args.rcon_password)
        return
    except OSError:
        pass
    jar = sorted(SERVER.glob('fabric-server-*.jar'), key=lambda p: p.stat().st_mtime)[-1]
    stamp = datetime.now().strftime('%Y%m%d-%H%M%S')
    out = open(SERVER / 'logs' / f'server-bench-{stamp}.out.log', 'wb')
    proc = subprocess.Popen([str(JAVA), '-Xms1024M', f'-Xmx{args.server_memory}M', '-jar', jar.name, 'nogui'],
                            cwd=SERVER, stdout=out, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL,
                            creationflags=subprocess.CREATE_NO_WINDOW)
    (SERVER / 'server.pid').write_text(str(proc.pid))
    deadline = time.time() + 900
    while time.time() < deadline:
        if proc.poll() is not None:
            raise SystemExit(f'serveur arrete (code {proc.returncode})')
        try:
            rcon('list', args.rcon_password)
            return
        except OSError:
            time.sleep(10)
    raise SystemExit('serveur pas pret apres 900 s')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('variants', nargs='+', choices=sorted(VARIANTS))
    ap.add_argument('--repeat', type=int, default=1)
    ap.add_argument("--warmup", type=int, default=90)
    ap.add_argument('--measure', type=int, default=60)
    ap.add_argument('--scene', choices=['default', 'flight', 'village_night', 'storm', 'create_factory'], default='default')
    ap.add_argument('--flight-speed', type=float, default=20)
    ap.add_argument('--mspt', action='store_true')
    ap.add_argument('--width', type=int, default=1920)
    ap.add_argument('--height', type=int, default=1080)
    ap.add_argument('--render-distance', type=int, default=12)
    ap.add_argument('--borderless', action='store_true',
                    help='borderless fullscreen (Cubes Without Borders) instead of a --width x --height window')
    ap.add_argument('--join-timeout', type=int, default=420)
    ap.add_argument('--rcon-password', default='cmh-local-benchmark')
    ap.add_argument('--spark', action='store_true', help='save a local spark client profile of the measure window')
    ap.add_argument('--heap', action='store_true', help='save a spark heap summary after the warmup')
    ap.add_argument('--server-memory', type=int, default=6144)
    # Modrinth App defaults (app.db settings: 6144 MB, no extra args, so Java 17's G1 collector).
    ap.add_argument('--client-memory', type=int, default=6144)
    ap.add_argument('--client-jvm-args', default='')
    ap.add_argument('--out', type=Path, default=PACK / 'test-reports' / 'perf-bench.jsonl')
    args = ap.parse_args()
    args.out.parent.mkdir(parents=True, exist_ok=True)
    start_server(args)
    for i in range(args.repeat):
        for name in args.variants:
            result = run_variant(name, args)
            result.update(run=i + 1, at=datetime.now().isoformat(timespec='seconds'), spark=args.spark,
                          width=args.width, height=args.height, borderless=args.borderless, render_distance=args.render_distance,
                          client_memory=args.client_memory, client_jvm_args=args.client_jvm_args)
            print(json.dumps(result, ensure_ascii=False), flush=True)
            with args.out.open('a', encoding='utf-8') as f:
                f.write(json.dumps(result, ensure_ascii=False) + '\n')


if __name__ == '__main__':
    main()
