#!/usr/bin/env python3
"""Minimal read-only Windows registry hive (regf) dumper.

  python3 -I regdump.py HIVE 'Path\\To\\Key' [--json out.json]

Walks nk/lf/lh/li/ri cells from the root and prints every value under the key (recursively)
as type and decoded data (REG_SZ/EXPAND_SZ/MULTI_SZ/DWORD/QWORD/BINARY hex). Never writes the hive.
"""
import json
import struct
import sys

BASE = 0x1000
TYPES = {0: 'NONE', 1: 'SZ', 2: 'EXPAND_SZ', 3: 'BINARY', 4: 'DWORD', 7: 'MULTI_SZ', 11: 'QWORD'}


class Hive:
    def __init__(self, path):
        self.d = open(path, 'rb').read()
        if self.d[:4] != b'regf':
            sys.exit('not a regf hive')
        self.root = struct.unpack_from('<I', self.d, 0x24)[0]

    def cell(self, off):
        p = BASE + off
        size = struct.unpack_from('<i', self.d, p)[0]
        return self.d[p + 4:p + abs(size)]

    def nk(self, off):
        c = self.cell(off)
        if c[:2] != b'nk':
            raise ValueError('not nk at 0x%x' % off)
        flags, = struct.unpack_from('<H', c, 2)
        nsub, = struct.unpack_from('<I', c, 0x14)
        sublist, = struct.unpack_from('<I', c, 0x1c)
        nval, valist = struct.unpack_from('<II', c, 0x24)
        nlen, = struct.unpack_from('<H', c, 0x48)
        raw = c[0x4c:0x4c + nlen]
        name = raw.decode('latin-1') if flags & 0x20 else raw.decode('utf-16-le', 'replace')
        return dict(name=name, nsub=nsub, sublist=sublist, nval=nval, valist=valist)

    def subkeys(self, k):
        if not k['nsub'] or k['sublist'] in (0, 0xffffffff):
            return []
        return [self.nk(o) for o in self._list(k['sublist'])]

    def _list(self, off):
        c = self.cell(off)
        sig, n = c[:2], struct.unpack_from('<H', c, 2)[0]
        if sig in (b'lf', b'lh'):
            return [struct.unpack_from('<I', c, 4 + 8 * i)[0] for i in range(n)]
        if sig == b'li':
            return [struct.unpack_from('<I', c, 4 + 4 * i)[0] for i in range(n)]
        if sig == b'ri':
            out = []
            for i in range(n):
                out += self._list(struct.unpack_from('<I', c, 4 + 4 * i)[0])
            return out
        raise ValueError('unknown list %r' % sig)

    def values(self, k):
        out = []
        if not k['nval'] or k['valist'] in (0, 0xffffffff):
            return out
        lst = self.cell(k['valist'])
        for i in range(k['nval']):
            vo, = struct.unpack_from('<I', lst, 4 * i)
            v = self.cell(vo)
            if v[:2] != b'vk':
                continue
            nlen, dlen, doff, typ, flags = struct.unpack_from('<HIIIH', v, 2)
            raw = v[0x14:0x14 + nlen]
            name = raw.decode('latin-1') if flags & 1 else raw.decode('utf-16-le', 'replace')
            if dlen & 0x80000000:
                data = struct.pack('<I', doff)[:dlen & 0x7fffffff]
            else:
                data = self.cell(doff)[:dlen] if dlen <= 16344 else b''
            out.append((name or '(default)', typ, data))
        return out


def decode(typ, data):
    if typ in (1, 2):
        return data.decode('utf-16-le', 'replace').rstrip('\0')
    if typ == 7:
        return [s for s in data.decode('utf-16-le', 'replace').split('\0') if s]
    if typ == 4 and len(data) >= 4:
        return struct.unpack('<I', data[:4])[0]
    if typ == 11 and len(data) >= 8:
        return struct.unpack('<Q', data[:8])[0]
    return data.hex()


def main():
    h = Hive(sys.argv[1])
    path = [p for p in sys.argv[2].split('\\') if p]
    k = h.nk(h.root)
    for part in path:
        nxt = [s for s in h.subkeys(k) if s['name'].lower() == part.lower()]
        if not nxt:
            sys.exit('key not found: ' + part)
        k = nxt[0]
    result = {}

    def walk(key, prefix):
        for name, typ, data in h.values(key):
            val = decode(typ, data)
            result[prefix + '\\' + name] = dict(type=TYPES.get(typ, typ), value=val)
            print('%s\\%s [%s] = %s' % (prefix, name, TYPES.get(typ, typ), val))
        for s in h.subkeys(key):
            walk(s, prefix + '\\' + s['name'])

    walk(k, sys.argv[2])
    if '--json' in sys.argv:
        json.dump(result, open(sys.argv[sys.argv.index('--json') + 1], 'w'), indent=1, ensure_ascii=False)


if __name__ == '__main__':
    main()
