"""Run the real packaged Lua with fake CET events in an isolated temporary tree."""
import ctypes
from ctypes.util import find_library
from hashlib import sha256
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import build


def run_lua(script, cwd):
    for exe in ('luajit', 'lua5.4', 'lua5.3', 'lua'):
        if shutil.which(exe):
            subprocess.run([exe, script], cwd=cwd, check=True)
            return
    # Use a subprocess to keep CET-style relative paths inside the fixture.
    subprocess.run([sys.executable, Path(__file__).resolve(), '--embedded', script],
                   cwd=cwd, check=True)


def embedded(script):
    path = find_library('lua5.4') or find_library('lua5.3')
    if not path:
        sys.exit('Install LuaJIT, Lua 5.4 or liblua5.4')
    lib = ctypes.CDLL(path)
    state = ctypes.c_void_p
    string = ctypes.c_char_p
    integer = ctypes.c_int
    lib.luaL_newstate.restype = state
    lib.luaL_openlibs.argtypes = [state]
    lib.luaL_loadfilex.argtypes = [state, string, string]
    lib.lua_pcallk.argtypes = [state, integer, integer, integer, ctypes.c_ssize_t, state]
    lib.lua_tolstring.argtypes = [state, integer, state]
    lib.lua_tolstring.restype = string
    lib.lua_close.argtypes = [state]
    vm = lib.luaL_newstate()
    if not vm:
        raise MemoryError()
    try:
        lib.luaL_openlibs(vm)
        if lib.luaL_loadfilex(vm, str(script).encode(), None) or lib.lua_pcallk(vm, 0, 0, 0, 0, None):
            sys.exit(lib.lua_tolstring(vm, -1, None).decode())
    finally:
        lib.lua_close(vm)


def main():
    with TemporaryDirectory() as work:
        root = Path(work)
        first = build.build(root / 'a')
        second = build.build(root / 'b')
        assert first.read_bytes() == second.read_bytes()
        checksum = first.with_name(first.name + '.sha256').read_text()
        assert checksum == f'{sha256(first.read_bytes()).hexdigest()}  {first.name}\n'
        prefix = 'bin/x64/plugins/cyber_engine_tweaks/mods/SilverhandHandling/'
        with ZipFile(first) as archive:
            assert sorted(archive.namelist()) == sorted(prefix + path for path in (
                'README.md', 'CHANGELOG.md', 'ORIGIN.md', 'init.lua', 'silverhand_response.lua'))
            assert archive.testzip() is None
            archive.extractall(root / 'fixture')
        cwd = root / 'fixture' / prefix
        scripts = sorted((build.ROOT / 'tests').glob('*.lua'))
        assert len(scripts) >= 2
        for script in scripts:
            run_lua(script, cwd)
        assert {p for p in cwd.iterdir() if p.suffix == '.txt'} == {cwd / 'preferences.txt'}
        print('Packaged runtime, independent deterministic rebuild and SHA-256 passed.')


if __name__ == '__main__':
    if sys.argv[1:2] == ['--embedded']:
        embedded(sys.argv[2])
    else:
        main()
