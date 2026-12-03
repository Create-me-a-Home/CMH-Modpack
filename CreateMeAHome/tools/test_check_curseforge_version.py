import importlib.util, io, json, unittest
from pathlib import Path
from unittest import mock
spec = importlib.util.spec_from_file_location('check', Path(__file__).with_name('check_curseforge_version.py'))
check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check)

class Response(io.BytesIO):
    pass

class Check(unittest.TestCase):
    def test_pagination_finds_exact_filename(self):
        pages = [
            {'data': [{'fileName': 'other.zip'}], 'pagination': {'resultCount': 1, 'totalCount': 2}},
            {'data': [{'fileName': 'Create-Me-a-Home-1.2.0-curseforge.zip'}], 'pagination': {'resultCount': 1, 'totalCount': 2}},
        ]
        with mock.patch.object(check.urllib.request, 'urlopen', side_effect=[Response(json.dumps(p).encode()) for p in pages]) as call:
            self.assertTrue(check.exists('123', '1.2.0', 'key'))
            self.assertIn('index=1', call.call_args.args[0].full_url)

    def test_version_prefix_does_not_match(self):
        page = {'data': [{'displayName': 'Create Me a Home 1.2.0-beta.2'}], 'pagination': {'resultCount': 1, 'totalCount': 1}}
        with mock.patch.object(check.urllib.request, 'urlopen', return_value=Response(json.dumps(page).encode())):
            self.assertFalse(check.exists('123', '1.2.0', 'key'))

    def test_incomplete_pagination_fails(self):
        page = {'data': [], 'pagination': {'resultCount': 0, 'totalCount': 1}}
        with mock.patch.object(check.urllib.request, 'urlopen', return_value=Response(json.dumps(page).encode())):
            with self.assertRaises(ValueError):
                check.exists('123', '1.2.0', 'key')

if __name__ == '__main__':
    unittest.main()
