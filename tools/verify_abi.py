#!/usr/bin/env python3
"""Compare C and C3 struct layouts (size, field offset, field size)."""
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import cparse
import gen

ROOT = Path(__file__).resolve().parent.parent
WORK = ROOT / 'tools' / 'abi_check'
HEADER = ROOT / 'third_party' / 'joltc' / 'include' / 'joltc.h'
OUT = ROOT / 'lib' / 'joltc3.c3l' / 'src'
VCVARS = r'C:\Program Files\Microsoft Visual Studio\18\Professional\VC\Auxiliary\Build\vcvars64.bat'
CL = r'C:\Program Files\Microsoft Visual Studio\18\Professional\VC\Tools\MSVC'


def c3_field_name(name):
    n = gen.snake(name)
    return n + '_' if n in gen.C3_KEYWORDS else n


def main():
    model = cparse.parse_header(str(HEADER))
    structs = [(cname, st) for cname, st in model['structs'].items() if not st.opaque]
    WORK.mkdir(parents=True, exist_ok=True)

    c_lines = ['#include <stdio.h>', '#include <stddef.h>', '#include "joltc.h"', 'int main(void) {']
    c3_lines = ['module abi_check;', 'import std::io;']
    for mod in sorted(gen_mod_names()):
        c3_lines.append(f'import {mod};')
    c3_lines.append('fn void main() {')

    for cname, st in structs:
        short = gen.strip_jph(cname)
        c_lines.append(f'  printf("{short} size %zu\\n", sizeof({cname}));')
        c3_lines.append(f'  io::printfn("{short} size %d", {short}::size);')
        for f in st.fields:
            fname = c3_field_name(f.name)
            c_lines.append(f'  printf("{short}.{fname} offset %zu size %zu\\n", offsetof({cname}, {f.name}), sizeof((({cname}*)0)->{f.name}));')
            c3_lines.append(f'  io::printfn("{short}.{fname} offset %d size %d", $reflect({short}.{fname}).offset, $reflect({short}.{fname}).size);')

    c_lines.append('  return 0;')
    c_lines.append('}')
    c3_lines.append('}')
    (WORK / 'abi_check.c').write_text('\n'.join(c_lines) + '\n', encoding='utf-8')
    src = WORK / 'src'
    src.mkdir(exist_ok=True)
    (src / 'main.c3').write_text('\n'.join(c3_lines) + '\n', encoding='utf-8')
    (WORK / 'project.json').write_text(
        '{\n'
        '  "langrev": "1",\n'
        '  "dependency-search-paths": [ "../../lib" ],\n'
        '  "dependencies": [ "joltc3" ],\n'
        '  "sources": [ "src/**" ],\n'
        '  "output": "build",\n'
        '  "targets": { "abi_check": { "type": "executable" } }\n'
        '}\n', encoding='utf-8')

    bat = WORK / 'run_cl.bat'
    bat.write_text(
        f'@call "{VCVARS}" >nul\r\n'
        f'@cl /nologo /Fe:"{WORK / "abi_c.exe"}" /Fo:"{WORK}\\\\" '
        f'/I"{HEADER.parent}" "{WORK / "abi_check.c"}"\r\n', encoding='utf-8')
    r = subprocess.run(['cmd', '/c', str(bat)], capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stdout)
        print(r.stderr)
        sys.exit('C compile failed')

    r = subprocess.run(['c3c', 'build'], cwd=WORK, capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stdout[-4000:])
        print(r.stderr[-2000:])
        sys.exit('C3 compile failed')

    c_out = subprocess.run([str(WORK / 'abi_c.exe')], capture_output=True, text=True).stdout.splitlines()
    c3_out = subprocess.run([str(WORK / 'build' / 'abi_check.exe')], capture_output=True, text=True).stdout.splitlines()
    if c_out == c3_out:
        print(f'ABI OK: {len(structs)} structs, {len(c_out) - len(structs)} fields verified')
        return
    c_map = {line.rsplit(' ', 1)[0]: line for line in c_out}
    for line in c3_out:
        key = line.rsplit(' ', 1)[0]
        if c_map.get(key) != line:
            print('MISMATCH C3:', line, '| C:', c_map.get(key))
    missing = [line for line in c_out if line not in c3_out]
    print('extra C lines:', len(missing))
    sys.exit(1)


def gen_mod_names():
    mods = set()
    for p in OUT.rglob('*.c3'):
        for line in p.read_text(encoding='utf-8').splitlines():
            if line.startswith('module '):
                mods.add(line[len('module '):].rstrip(';').strip())
                break
    return mods


if __name__ == '__main__':
    main()
