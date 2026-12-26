import importlib.util
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

tmp = tempfile.TemporaryDirectory()
root = Path(tmp.name)
(root / 'server.properties').write_text('server-port=25565\nrcon.port=25575\n', encoding='utf-8')
os.environ['CMH_TEST_SERVER'] = str(root)
os.environ['CMH_TEST_PROFILE'] = str(root)
os.environ.setdefault('APPDATA', str(root))
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location('perf_bench', Path(__file__).with_name('perf_bench.py'))
bench = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bench)

BASE = ['gamerule doDaylightCycle false', 'gamerule doWeatherCycle false', 'time set 6000',
        'weather clear', f'tp {bench.PLAYER} ~ ~ ~ 0 10']
SPARK = '''TPS from last 5s, 10s, 1m, 5m, 15m:
 *20.0, *20.0, *20.0, *20.0, *20.0
Tick durations (min/med/95%ile/max ms) from last 10s, 1m:
 1.1/2.3/4.5/12.0;  1.0/2.2/4.8/30.1'''
LOCATE = 'The nearest minecraft:village_plains is at [-123, ~, 456] (500 blocks away)'


class Tests(unittest.TestCase):
    def setUp(self):
        self.commands = []
        def fake(cmd, password):
            self.commands.append(cmd)
            return { 'locate structure minecraft:village_plains': LOCATE,
                     'difficulty': 'The difficulty is Hard' }.get(cmd, '')
        self.rcon = patch.object(bench, 'rcon', fake)
        self.rcon.start()
        self.addCleanup(self.rcon.stop)

    def test_parsers(self):
        for text in (SPARK, '§a' + SPARK.replace('*20.0', '§b*20.0')):
            result = bench.parse_spark(text)
            self.assertEqual(result['tps'], [20.0] * 5)
            self.assertEqual(result['mspt']['10s'], dict(min=1.1, med=2.3, p95=4.5, max=12.0))
            self.assertEqual(result['mspt']['1m']['max'], 30.1)
        self.assertEqual(bench.parse_spark('x' * 600), {'mspt_raw': 'x' * 500})
        self.assertEqual(bench.parse_locate(LOCATE), (-123, 456))
        self.assertEqual(bench.parse_locate('§a' + LOCATE.replace('456', '§b456')), (-123, 456))
        self.assertIsNone(bench.parse_locate('not found'))

    def test_default_and_storm(self):
        bench.scene_setup('default', 'pw', {}, 20)
        bench.scene_teardown('default', 'pw', {})
        self.assertEqual(self.commands, BASE)
        self.commands.clear()
        bench.scene_setup('storm', 'pw', {}, 20)
        bench.scene_teardown('storm', 'pw', {})
        self.assertEqual(self.commands, BASE + ['weather thunder'])

    def test_flight(self):
        state = {}
        bench.LAST_FLIGHT_X = 0
        with patch.object(bench.time, 'time', return_value=600):
            bench.scene_setup('flight', 'pw', state, 20)
            bench.scene_step(state, 'pw', .5)
            bench.scene_step(state, 'pw', 1)
            other = {}
            bench.scene_setup('flight', 'pw', other, 20)
        x = 200000 + 8192 * 10
        self.assertEqual(state['start'], [x, 180, 0])
        self.assertEqual(self.commands[:8], BASE + [f'tp {bench.PLAYER} {x} 180 0 -90 15',
                         f'tp {bench.PLAYER} {x + 10}.00 180 0 -90 15', f'tp {bench.PLAYER} {x + 20}.00 180 0 -90 15'])
        self.assertEqual(other['start'][0], x + 8192)
        before = len(self.commands)
        bench.scene_teardown('flight', 'pw', state)
        self.assertEqual(len(self.commands), before)
        # Far starts must stay plain decimals: tp rejects 2.47678e+07.
        bench.LAST_FLIGHT_X = 0
        with patch.object(bench.time, 'time', return_value=2999 * 60):
            far = {}
            bench.scene_setup('flight', 'pw', far, 20)
            bench.scene_step(far, 'pw', .5)
        self.assertEqual(far['start'][0], 200000 + 8192 * 2999)
        self.assertEqual(self.commands[-1], f'tp {bench.PLAYER} {200000 + 8192 * 2999 + 10}.00 180 0 -90 15')

    def test_village(self):
        state = {}
        with patch.object(bench.time, 'sleep'):
            bench.scene_setup('village_night', 'pw', state, 20)
        bench.scene_teardown('village_night', 'pw', state)
        expected = BASE + ['locate structure minecraft:village_plains', 'difficulty',
                           f'tp {bench.PLAYER} -123 110 456 0 30', 'time set 18000', 'difficulty normal']
        for mob, count in [('zombie', 6), ('skeleton', 4), ('spider', 4)]:
            expected += [f'execute positioned {-123 + i - count // 2} 0 460 positioned over motion_blocking_no_leaves '
                         f'run summon minecraft:{mob} ~ ~ ~ ' '{Tags:["cmhbench"],PersistenceRequired:1b}'
                         for i in range(count)]
        self.assertEqual(self.commands, expected + ['kill @e[tag=cmhbench]', 'difficulty hard'])
        with patch.object(bench, 'rcon', return_value='not found'):
            with self.assertRaises(ValueError):
                bench.scene_setup('village_night', 'pw', {}, 20)

    def test_factory(self):
        state = {}
        with patch.object(bench.time, 'sleep'):
            bench.scene_setup('create_factory', 'pw', state, 20)
        bench.scene_teardown('create_factory', 'pw', state)
        expected = BASE + [f'tp {bench.PLAYER} -2984 130 -2916 0 50',
                           'fill -3000 99 -3000 -2968 99 -2832 minecraft:stone']
        for row in range(8):
            z = -3000 + 24 * row
            expected += [f'setblock -3000 100 {z} create:creative_motor[facing=east]',
                         f'fill -2999 100 {z} -2968 100 {z} create:shaft[axis=x]']
            expected += [f'setblock {-3000+n} 100 {z} create:cogwheel[axis=x]' for n in range(4, 33, 4)]
            expected += [f'setblock {-3000+n} 100 {z} create:mechanical_press[facing=east]' for n in (6, 14, 22, 30)]
        expected += ['fill -3000 99 -3000 -2968 101 -2832 minecraft:air']
        self.assertEqual(self.commands, expected)
        for cmd in self.commands:
            if cmd.startswith('fill '):
                a = list(map(int, cmd.split()[1:7]))
                volume = (abs(a[3]-a[0])+1) * (abs(a[4]-a[1])+1) * (abs(a[5]-a[2])+1)
                self.assertLess(volume, 32768)

    def test_cli(self):
        with patch.object(sys, 'argv', ['perf_bench.py', 'baseline', '--scene', 'flight',
                                      '--flight-speed', '25', '--mspt', '--repeat', '0', '--out', str(root / 'out')]), \
             patch.object(bench, 'start_server') as start:
            bench.main()
        args = start.call_args.args[0]
        self.assertEqual((args.scene, args.flight_speed, args.mspt), ('flight', 25, True))


if __name__ == '__main__':
    unittest.main()
