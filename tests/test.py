#!/usr/bin/env python3
"""Testet clipi: tests/test.py PROGRAMM [SHELL-SKRIPT]"""
import base64
import os
import pty
import subprocess
import sys

failed = False


def run(prog, args=(), data=b''):
    # Eigene Sitzung ohne Terminal, damit nichts in der echten Zwischenablage landet
    return subprocess.run([os.path.abspath(prog), *args], input=data,
                          capture_output=True, start_new_session=True, timeout=20)


def osc(data):
    return b'\x1b]52;c;' + base64.b64encode(data) + b'\x07'


def check(name, ok):
    global failed
    print('ok    ' if ok else 'FEHLER', name)
    failed |= not ok


prog = sys.argv[1]
check('Laengen 1 bis 200', all(run(prog, data=d).stdout == osc(d)
                               for d in map(os.urandom, range(1, 201))))
for size in (4095, 4096, 4097, 1000003):
    blob = os.urandom(size)
    check(f'{size} Bytes', run(prog, data=blob).stdout == osc(blob))
check('Zeilenende bleibt', run(prog, data='äöü €\n'.encode()).stdout == osc('äöü €\n'.encode()))

for p in sys.argv[1:]:
    n = os.path.basename(p)
    check(f'{n}: Argumente', run(p, ['Hallo', 'schöne', 'Welt']).stdout == osc('Hallo schöne Welt'.encode()))
    check(f'{n}: 10000 Zeichen', run(p, data=b'a' * 10000).stdout == osc(b'a' * 10000))
    r = run(p)
    check(f'{n}: leer kopiert nichts', r.returncode == 1 and b'\x1b' not in r.stdout)
    r = run(p, ['--help'])
    check(f'{n}: --help', r.returncode == 0 and b'Usage' in r.stdout)

pid, fd = pty.fork()
if pid == 0:
    os.execv(prog, [prog])
out = b''
try:
    while chunk := os.read(fd, 4096):
        out += chunk
except OSError:
    pass
check('im Terminal ohne Text: Hilfe', b'Usage' in out and os.WEXITSTATUS(os.waitpid(pid, 0)[1]) == 1)
sys.exit(failed)
