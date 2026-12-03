"""Check published CurseForge files before uploading; exit 10 when the exact pack version exists."""
import json
import os
import sys
import urllib.error
import urllib.request


def exists(project, version, key):
    index = 0
    while True:
        url = f'https://api.curseforge.com/v1/mods/{project}/files?index={index}&pageSize=50'
        request = urllib.request.Request(url, headers={'x-api-key': key, 'Accept': 'application/json'})
        with urllib.request.urlopen(request, timeout=30) as response:
            result = json.load(response)
        files = result['data']
        pagination = result['pagination']
        for item in files:
            if (item.get('fileName') == f'Create-Me-a-Home-{version}-curseforge.zip'
                    or item.get('displayName') == f'Create Me a Home {version}'):
                return True
        count = pagination['resultCount']
        if index + count >= pagination['totalCount']:
            return False
        if count <= 0:
            raise ValueError('CurseForge pagination returned no files before the last page')
        index += count


def main():
    project, version = sys.argv[1:]
    key = os.environ['CURSEFORGE_API_KEY']
    if not project.isdecimal() or not key:
        raise ValueError('CURSEFORGE_PROJECT_ID ou CURSEFORGE_API_KEY invalide')
    return 10 if exists(project, version, key) else 0


if __name__ == '__main__':
    try:
        sys.exit(main())
    except (KeyError, ValueError, OSError, json.JSONDecodeError) as error:
        print(f'::error::Verification CurseForge impossible: {error}', file=sys.stderr)
        sys.exit(1)
