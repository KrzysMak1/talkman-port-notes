#!/usr/bin/env python3
"""Compares the constants/order of hill_nvm.c with the Windows disassembly (evidence/dis-nvm-windows.txt, local only).
Exit 0 = every item matches; prints one PASS/FAIL line per item."""
import re, sys
EV, SRC = sys.argv[1], sys.argv[2]
ev = open(EV).read()
src = open(SRC).read()
fail = 0
def sect(a):
    m = re.search(r'### disassembly %s\.\..*?\n(.*?)(?=\n### |\Z)' % a, ev, re.S)
    return m.group(1).splitlines()
def ins(lines): return [re.sub(r'\s+', ' ', l.strip()) for l in lines]
def chk(name, ok):
    global fail
    print(("PASS " if ok else "FAIL ") + name); fail |= (not ok)

nvm = ins(sect('0x408878'))
# --- page ranges passed to 0x408944 ----------------------------------------------------------------
pages = []
for i, l in enumerate(nvm):
    if l.endswith('bl #0x408944'):
        r0 = r1 = None
        for p in nvm[max(0, i - 4):i]:
            m = re.match(r'[0-9a-f]+ movs (r[01]), #(0x[0-9a-f]+)$', p)
            if m: (r0 if m.group(1) == 'r0' else r1)  # noqa
            if m and m.group(1) == 'r0': r0 = int(m.group(2), 16)
            if m and m.group(1) == 'r1': r1 = int(m.group(2), 16)
        pages.append((r0, r1))
chk("Windows 0x408878: 4 pages, ranges (0x10,0x1f)(0x20,0x2f)(0x30,0x3f)(0x40,0x4f) == %s" % pages,
    pages == [(0x10, 0x1f), (0x20, 0x2f), (0x30, 0x3f), (0x40, 0x4f)])
chk("source: first = 0x10*(page+1), last = first+0x0f over 4 pages",
    'first = 0x10 * (page + 1), last = first + 0x0f' in src and 'HILL_NVM_PAGES\t\t4' in src)
# --- settle delay 7000 us between command and poll ---------------------------------------------------
d7000 = sum(1 for l in nvm if re.search(r'movw r0, #0x1b58$', l))
chk("Windows: 4 x delay(0x1b58 = 7000 us) before polling", d7000 == 4)
chk("source: HILL_NVM_SETTLE_US 7000, usleep_range after the 0x0d write",
    re.search(r'HILL_NVM_SETTLE_US\t7000', src) is not None and 'usleep_range(HILL_NVM_SETTLE_US' in src)
# --- 16 single-byte reads from reg 0x10 (0x405958) into 4 consecutive 16-byte slots ----------------
rd = [l for l in nvm if l.endswith('bl #0x405958')]
offs = []
for i, l in enumerate(nvm):
    if l.endswith('bl #0x405958'):
        blk = nvm[max(0, i - 7):i]
        reg = [re.match(r'[0-9a-f]+ movs r1, #(0x[0-9a-f]+)$', p) for p in blk]
        cnt = [re.match(r'[0-9a-f]+ movs r3, #(0x[0-9a-f]+)$', p) for p in blk]
        add = [re.match(r'[0-9a-f]+ add.w r2, r4, #(0x[0-9a-f]+)$', p) for p in blk]
        offs.append((int([m for m in reg if m][-1].group(1), 16), int([m for m in cnt if m][-1].group(1), 16),
                     int([m for m in add if m][-1].group(1), 16) if any(add) else 0))
chk("Windows: 4 x read16 from reg 0x10 into slots +0,+0x10,+0x20,+0x30 == %s" % offs,
    offs == [(0x10, 0x10, 0), (0x10, 0x10, 0x10), (0x10, 0x10, 0x20), (0x10, 0x10, 0x30)])
chk("source: data bytes read one register at a time from 0x10 + i, i < 16",
    'hill_nvm_rd(f, 0x10 + i, &out[i])' in src and 'HILL_NVM_PAGE_BYTES\t16' in src)
# --- command writes (0x408944) ---------------------------------------------------------------------
cmd = ins(sect('0x408878'))   # contains 0x408944 body too (range up to 0x4089f0)
body = []
on = False
for l in cmd:
    if l.startswith('00408944'): on = True
    if l.startswith('00408988'): on = False
    if on: body.append(l)
wr = []
for i, l in enumerate(body):
    if l.endswith('bl #0x4059c8'):
        r1 = r2 = None
        for p in body[max(0, i - 4):i]:
            m = re.match(r'[0-9a-f]+ (?:movs|mov) (r[12]), #(0x[0-9a-f]+|\d+)$', p)
            if m and m.group(1) == 'r1': r1 = int(m.group(2), 0)
            if m and m.group(1) == 'r2': r2 = int(m.group(2), 0)
            m = re.match(r'[0-9a-f]+ mov (r2), (r5|r6)$', p)
            if m: r2 = m.group(2)
        wr.append((r1, r2))
chk("Windows 0x408944: writes 08=5, 0a=first(r5), 0b=last(r6), 0d=0xa7 in this order == %s" % wr,
    wr == [(8, 5), (0xa, 'r5'), (0xb, 'r6'), (0xd, 0xa7)])
order = [m.group(1) for m in re.finditer(r'hill_nvm_wr\(f, (0x[0-9a-f]+), (0x[0-9a-f]+|first|last)\)', src)]
calls = re.findall(r'hill_nvm_wr\(f, (0x[0-9a-f]+), (0x[0-9a-f]+|first|last)\)', src)
chk("source: hill_nvm_wr call sites == 08=05, 0a=first, 0b=last, 0d=a7, 08=03 (== %s)" % calls,
    calls == [('0x08', '0x05'), ('0x0a', 'first'), ('0x0b', 'last'), ('0x0d', '0xa7'), ('0x08', '0x03')])
# --- poll loop 0x408988 -------------------------------------------------------------------------------
poll = ins(open(EV).read().split('### disassembly 0x409f44')[0].split('00408988')[1].splitlines()[0:0]) if False else None
txt = ev.split('00408988', 1)[1].split('\n004089e2', 1)[0]
chk("Windows poll: reg 0x0e, error bits (v&7) before busy (v&8), 500 us (0x1f4) between, 20 (0x14) iterations",
    'movs r1, #0xe' in re.sub(r'\s+', ' ', txt) and 'tst.w r2, #7' in re.sub(r'\s+', ' ', txt) and 'tst.w r2, #8' in re.sub(r'\s+', ' ', txt)
    and 'mov.w r0, #0x1f4' in re.sub(r'\s+', ' ', txt) and 'cmp r6, #0x14' in re.sub(r'\s+', ' ', txt)
    and re.sub(r'\s+', ' ', txt).index('tst.w r2, #7') < re.sub(r'\s+', ' ', txt).index('tst.w r2, #8'))
chk("source: poll 0x0e, (v & 7) error first, (v & 8) busy, HILL_NVM_POLLS 20, HILL_NVM_POLL_US 500",
    'hill_nvm_rd(f, 0x0e, &v)' in src and re.search(r'if \(v & 7\)', src) and re.search(r'if \(!\(v & 8\)\)', src)
    and 'HILL_NVM_POLLS\t\t20' in src and 'HILL_NVM_POLL_US\t500' in src
    and src.index('if (v & 7)') < src.index('if (!(v & 8))'))
# --- I2C retry policy 0x4059c8 / 0x405888 -------------------------------------------------------------
a = re.sub(r'\s+', ' ', ev.split('### disassembly 0x4059c8')[1].split('### disassembly 0x405888')[0])
b = re.sub(r'\s+', ' ', ev.split('### disassembly 0x405888')[1].split('### disassembly 0x405958')[0])
chk("Windows: register write/read = 1 try + 3 retries, 1000 us (0x3e8) apart",
    all('mov.w r0, #0x3e8' in x and 'cmp r4, #3' in x for x in (a, b)))
chk("source: HILL_NVM_I2C_TRIES 4, HILL_NVM_I2C_RETRY_US 1000",
    'HILL_NVM_I2C_TRIES\t4' in src and 'HILL_NVM_I2C_RETRY_US\t1000' in src)
# --- final standby after read, also when the read failed ----------------------------------------------
def noaddr(t): return re.sub(r'\s+', ' ', re.sub(r'(?m)^[0-9a-f]{8}\s+', '', t))
f = noaddr(ev.split('### disassembly 0x409f44')[1].split('### disassembly 0x4059c8')[0])
chk("Windows 0x409f44: after the read (also if it failed: default NVM) writes 08=3 (movs r2,#3; movs r1,#8)",
    'bl #0x408878 cbnz r0, #0x409f6a' in f and 'bl #0x408dec' in f and 'movs r2, #3 movs r1, #8' in f)
chk("source: 08=0x03 written on every path after the first write attempt (out: label, 3 tries, read-back)",
    'out:' in src and 'for (t = 0; t < 3 && sbrc; t++)' in src and 'if (wrote) {' in src)
# --- the Windows NVM read runs in power-up state: 0x4082ac before 05=0 in 0x409904 -------------------
p = noaddr(ev.split('### disassembly 0x409904')[1].split('### disassembly 0x4082ac')[0])
chk("Windows 0x409904 (power on): calls 0x4082ac (08=5 commands) BEFORE writing reg 5 = 0 (power-off writes 08=3 then 05=4)",
    ('bl #0x4082ac' in p and 'movs r2, #0 movs r1, #5' in p and p.index('bl #0x4082ac') < p.index('movs r2, #0 movs r1, #5')))
sys.exit(1 if fail else 0)
