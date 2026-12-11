00459c94: push.w       {r4, r5, fp, lr}
00459c98: add.w        fp, sp, #8
00459c9c: mov          r5, r1
00459c9e: ldr          r3, [r5]
00459ca0: mov          r4, r0
00459ca2: movs         r2, #4
00459ca4: ldr          r3, [r3]
00459ca6: adds         r1, r4, #4
00459ca8: mov          r0, r5
00459caa: blx          r3
00459cac: ldr          r3, [r5]
00459cae: movs         r2, #4
00459cb0: add.w        r1, r4, #8
00459cb4: ldr          r3, [r3]
00459cb6: mov          r0, r5
00459cb8: blx          r3
00459cba: ldr          r3, [r5]
00459cbc: movs         r2, #4
00459cbe: add.w        r1, r4, #0xc
00459cc2: ldr          r3, [r3]
00459cc4: mov          r0, r5
00459cc6: blx          r3
00459cc8: ldr          r3, [r5]
00459cca: movs         r2, #4
00459ccc: add.w        r1, r4, #0x10
00459cd0: ldr          r3, [r3]
00459cd2: mov          r0, r5
00459cd4: blx          r3
00459cd6: ldr          r3, [r5]
00459cd8: movs         r2, #4
00459cda: add.w        r1, r4, #0x14
00459cde: ldr          r3, [r3]
00459ce0: mov          r0, r5
00459ce2: blx          r3
00459ce4: ldr          r3, [r5]
00459ce6: movs         r2, #4
00459ce8: add.w        r1, r4, #0x18
00459cec: ldr          r3, [r3]
00459cee: mov          r0, r5
00459cf0: blx          r3
00459cf2: ldr          r3, [r5]
00459cf4: mov          r0, r5
00459cf6: ldr          r3, [r3, #0x10]
00459cf8: blx          r3
00459cfa: pop.w        {r4, r5, fp, pc}
