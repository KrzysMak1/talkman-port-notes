00499524: push.w       {r4, r5, fp, lr}
00499528: add.w        fp, sp, #8
0049952c: ldrsh.w      r3, [r1, #0xa]
00499530: ldrsh.w      r2, [r0, #0x35e]
00499534: str          r3, [r0, #0x34]
00499536: ldrsh.w      r3, [r1, #0xc]
0049953a: str          r3, [r0, #0x38]
0049953c: ldrsh.w      r3, [r1, #0xe]
00499540: str          r3, [r0, #0x3c]
00499542: ldrsh.w      r3, [r1]
00499546: str          r3, [r0, #0x24]
00499548: ldrsh.w      r3, [r1, #2]
0049954c: str          r3, [r0, #0x28]
0049954e: ldrsh.w      r3, [r1, #4]
00499552: str          r3, [r0, #0x2c]
00499554: ldrsh.w      r3, [r1, #6]
00499558: str          r3, [r0, #0x30]
0049955a: ldrsh.w      r3, [r1, #8]
0049955e: str          r3, [r0, #0x20]
00499560: ldr          r3, [r1, #0x44]
00499562: str          r3, [r0, #0x54]
00499564: ldr          r3, [r1, #0x48]
00499566: str          r3, [r0, #0x58]
00499568: ldrsh.w      r3, [r1, #0x4c]
0049956c: str          r3, [r0, #0x40]
0049956e: ldrsh.w      r3, [r1, #0x4e]
00499572: str          r3, [r0, #0x44]
00499574: ldrsh.w      r3, [r1, #0x50]
00499578: str          r3, [r0, #0x48]
0049957a: ldrsh.w      r3, [r1, #0x52]
0049957e: str          r3, [r0, #8]
00499580: ldrsh.w      r3, [r1, #0x54]
00499584: str          r3, [r0, #0xc]
00499586: ldrsh.w      r3, [r1, #0x56]
0049958a: str          r3, [r0, #0x10]
0049958c: mov.w        r3, #0x100
00499590: str          r3, [r0, #0x4c]
00499592: movs         r3, #0
00499594: strd         r3, r3, [r0, #0x14]
00499598: str          r3, [r0, #0x1c]
0049959a: cmp          r2, #0
0049959c: ble          #0x4995aa
0049959e: ldrsh.w      r3, [r0, #0x360]
004995a2: cmp          r3, #0
004995a4: ble          #0x4995aa
004995a6: strd         r2, r3, [r0, #0x5c]
004995aa: ldr          r3, [r1, #0x40]
004995ac: add.w        r4, r1, #0x58
004995b0: add.w        r5, r0, #0x64
004995b4: str          r3, [r0, #0x50]
004995b6: ldm.w        r4, {r0, r1, r2, r3}
004995ba: stm.w        r5, {r0, r1, r2, r3}
004995be: ldr          r3, [r4, #0x10]
004995c0: str          r3, [r5, #0x10]
004995c2: pop.w        {r4, r5, fp, pc}
