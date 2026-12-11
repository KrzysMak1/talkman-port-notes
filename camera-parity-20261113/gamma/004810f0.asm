004810f0: push.w       {r4, r5, fp, lr}
004810f4: add.w        fp, sp, #8
004810f8: ldr          r4, [r3, #0x48]
004810fa: mov          r0, r1
004810fc: cbnz         r4, #0x481104
004810fe: ldr          r0, [pc, #0x54] ; 0xfffffefa
00481100: pop.w        {r4, r5, fp, pc}
00481104: ldr          r2, [pc, #0x48] ; 0x1050000e
00481106: ldr          r1, [pc, #0x44] ; 0x1040001a
00481108: mov.w        r3, #0xc00
0048110c: bl           #0x46bcb4
00481110: cbnz         r0, #0x48111a
00481112: mvn          r0, #0x106
00481116: pop.w        {r4, r5, fp, pc}
0048111a: movs         r1, #0
0048111c: movs         r5, #0
0048111e: add.w        r3, r4, r1, lsl #1
00481122: ldrh.w       r3, [r3, #0x21e]
00481126: lsrs         r2, r3, #4
00481128: add.w        r3, r0, r1, lsl #1
0048112c: strh.w       r2, [r3, #0x400]
00481130: strh.w       r2, [r3, #0x800]
00481134: adds         r3, r5, #1
00481136: strh.w       r2, [r0, r1, lsl #1]
0048113a: uxth         r1, r3
0048113c: mov          r5, r1
0048113e: cmp.w        r1, #0x100
00481142: blo          #0x48111e
00481144: movs         r0, #0
00481146: pop.w        {r4, r5, fp, pc}
