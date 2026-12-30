"""Build the standalone CET release without reading a game or another checkout."""
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parent
VERSION = '0.1.1'
NAME = f'Silverhand-Performance-Handling-{VERSION}.zip'
PREFIX = 'bin/x64/plugins/cyber_engine_tweaks/mods/SilverhandHandling/'
FILES = ('init.lua', 'silverhand_response.lua', 'README.md', 'CHANGELOG.md', 'ORIGIN.md')


def build(out=ROOT / 'dist'):
    out.mkdir(parents=True, exist_ok=True)
    target = out / NAME
    with ZipFile(target, 'w') as archive:
        for name in FILES:
            if name.endswith('.lua'):
                source = ROOT / 'SilverhandHandling' / name
            elif name == 'README.md':
                # Preserve the published player guide independently of the GitHub landing page.
                source = ROOT / 'distribution' / name
            else:
                source = ROOT / name
            data = source.read_bytes()
            if name in {'init.lua', 'README.md', 'CHANGELOG.md'} and VERSION.encode() not in data:
                raise ValueError(f'Check version in {name}')
            entry = ZipInfo(PREFIX + name, date_time=(2026, 12, 29, 0, 0, 0))
            entry.create_system = 3
            entry.external_attr = 0o100644 << 16
            archive.writestr(entry, data)
    digest = sha256(target.read_bytes()).hexdigest()
    (out / (NAME + '.sha256')).write_bytes(f'{digest}  {NAME}\n'.encode())
    return target


if __name__ == '__main__':
    print(build())
