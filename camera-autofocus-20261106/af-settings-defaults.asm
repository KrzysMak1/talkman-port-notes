0048bd64: push.w       {r3, r4, fp, lr}
0048bd68: add.w        fp, sp, #8
0048bd6c: movw         r3, #0x8b8c
0048bd70: movt         r3, #0x5e
0048bd74: vldr         s1, [pc, #0x94]
0048bd78: vldr         s0, [pc, #0x8c]
0048bd7c: mvn          r1, #0
0048bd80: movw         r2, #0x8a70
0048bd84: movt         r2, #0x5e
0048bd88: movs         r4, #0
0048bd8a: strd         r4, r4, [r0]
0048bd8e: strd         r4, r4, [r0, #8]
0048bd92: strd         r1, r3, [r0, #0x10]
0048bd96: movw         r3, #0x9264
0048bd9a: movt         r3, #0x5e
0048bd9e: vstr         s1, [r0, #0x18]
0048bda2: vstr         s1, [r0, #0x1c]
0048bda6: vstr         s1, [r0, #0x20]
0048bdaa: vstr         s1, [r0, #0x24]
0048bdae: vstr         s1, [r0, #0x2c]
0048bdb2: str          r4, [r0, #0x28]
0048bdb4: strb.w       r4, [r0, #0x30]
0048bdb8: str          r2, [r0, #0x34]
0048bdba: vstr         s1, [r0, #0x38]
0048bdbe: vstr         s1, [r0, #0x3c]
0048bdc2: vstr         s0, [r0, #0x40]
0048bdc6: vstr         s0, [r0, #0x44]
0048bdca: vstr         s0, [r0, #0x48]
0048bdce: strd         r4, r3, [r0, #0x4c]
0048bdd2: strb.w       r4, [r0, #0x54]
0048bdd6: vstr         s1, [r0, #0x58]
0048bdda: vstr         s1, [r0, #0x5c]
0048bdde: vstr         s1, [r0, #0x60]
0048bde2: strb.w       r4, [r0, #0x64]
0048bde6: vstr         s1, [r0, #0x68]
0048bdea: vstr         s1, [r0, #0x6c]
0048bdee: vstr         s1, [r0, #0x70]
0048bdf2: strb.w       r4, [r0, #0x74]
0048bdf6: vstr         s1, [r0, #0x78]
0048bdfa: vstr         s1, [r0, #0x7c]
0048bdfe: vstr         s1, [r0, #0x80]
0048be02: pop.w        {r3, r4, fp, pc}
