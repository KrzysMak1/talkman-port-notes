0048beb4: push.w       {r4, r5, fp, lr}
0048beb8: add.w        fp, sp, #8
0048bebc: movw         r3, #0xa0ec
0048bec0: movt         r3, #0x5e
0048bec4: mov          r4, r0
0048bec6: ldr.w        r0, [r0, #0x1d4]
0048beca: str          r3, [r4]
0048becc: cbz          r0, #0x48bedc
0048bece: movw         r3, #0x2148
0048bed2: movt         r3, #0x5a
0048bed6: ldr          r1, [pc, #0x80] ; literal 0x7370694e
0048bed8: ldr          r3, [r3]
0048beda: blx          r3
0048bedc: ldr.w        r0, [r4, #0x1dc]
0048bee0: movs         r5, #0
0048bee2: str.w        r5, [r4, #0x1d4]
0048bee6: cbz          r0, #0x48bef6
0048bee8: movw         r3, #0x2148
0048beec: movt         r3, #0x5a
0048bef0: ldr          r1, [pc, #0x64] ; literal 0x7370694e
0048bef2: ldr          r3, [r3]
0048bef4: blx          r3
0048bef6: movw         r3, #0x8768
0048befa: movt         r3, #0x5e
0048befe: str.w        r5, [r4, #0x1dc]
0048bf02: str.w        r3, [r4, #0x354]
0048bf06: str.w        r3, [r4, #0x334]
0048bf0a: str.w        r3, [r4, #0x2f0]
0048bf0e: str.w        r3, [r4, #0x298]
0048bf12: str.w        r3, [r4, #0x284]
0048bf16: str.w        r3, [r4, #0x264]
0048bf1a: str.w        r3, [r4, #0x244]
0048bf1e: str.w        r3, [r4, #0x224]
0048bf22: str.w        r3, [r4, #0x204]
0048bf26: str.w        r3, [r4, #0x1e4]
0048bf2a: str.w        r3, [r4, #0x1b8]
0048bf2e: str.w        r3, [r4, #0x178]
0048bf32: str.w        r3, [r4, #0x160]
0048bf36: str.w        r3, [r4, #0x10c]
0048bf3a: str.w        r3, [r4, #0xf0]
0048bf3e: str.w        r3, [r4, #0xd0]
0048bf42: str.w        r3, [r4, #0x88]
0048bf46: str          r3, [r4, #0x70]
0048bf48: movw         r3, #0xa104
0048bf4c: movt         r3, #0x5e
0048bf50: str          r3, [r4]
0048bf52: pop.w        {r4, r5, fp, pc}
