0048b200: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0048b204: add.w        fp, sp, #0x20
0048b208: movw         r3, #0xa0e4
0048b20c: movt         r3, #0x5e
0048b210: mov.w        sl, #0
0048b214: mov          lr, r1
0048b216: strd         r3, sl, [r0]
0048b21a: strd         sl, sl, [r0, #8]
0048b21e: ldm.w        lr!, {r3, r4, r5, r6}
0048b222: add.w        r7, r0, #0x10
0048b226: stm          r7!, {r3, r4, r5, r6}
0048b228: mov          r8, r2
0048b22a: mov          sb, r0
0048b22c: ldm.w        lr!, {r3, r4, r5, r6}
0048b230: stm          r7!, {r3, r4, r5, r6}
0048b232: ldm.w        lr!, {r2, r3, r4, r5}
0048b236: stm          r7!, {r2, r3, r4, r5}
0048b238: ldm.w        lr!, {r0, r1, r2, r3}
0048b23c: stm          r7!, {r0, r1, r2, r3}
0048b23e: ldm.w        lr!, {r0, r1, r2, r3}
0048b242: stm          r7!, {r0, r1, r2, r3}
0048b244: mov          r0, sb
0048b246: ldm.w        lr, {r2, r3}
0048b24a: stm          r7!, {r2, r3}
0048b24c: movs         r2, #1
0048b24e: movw         r3, #0x8a98
0048b252: movt         r3, #0x5e
0048b256: vldr         s0, [pc, #0x8c]
0048b25a: str.w        r3, [sb, #0x68]
0048b25e: ldrh.w       r3, [r8, #4]
0048b262: strh.w       r3, [sb, #0x6c]
0048b266: ldrh.w       r3, [r8, #6]
0048b26a: strh.w       r3, [sb, #0x6e]
0048b26e: ldrh.w       r3, [r8, #8]
0048b272: strh.w       r3, [sb, #0x70]
0048b276: ldrh.w       r3, [r8, #0xa]
0048b27a: strh.w       r3, [sb, #0x72]
0048b27e: ldr.w        r3, [r8, #0xc]
0048b282: strd         r3, sl, [sb, #0x74]
0048b286: vstr         s0, [sb, #0x90]
0048b28a: vldr         s0, [pc, #0x54]
0048b28e: mvn.w        r3, sl
0048b292: strd         sl, sl, [sb, #0x7c]
0048b296: strd         sl, sl, [sb, #0x84]
0048b29a: strb.w       r2, [sb, #0x8c]
0048b29e: strd         r3, r3, [sb, #0x94]
0048b2a2: vstr         s0, [sb, #0x9c]
0048b2a6: vstr         s0, [sb, #0xa0]
0048b2aa: vstr         s0, [sb, #0xa4]
0048b2ae: vstr         s0, [sb, #0xa8]
0048b2b2: strd         r2, r2, [sb, #0xac]
0048b2b6: str.w        sl, [sb, #0xb4]
0048b2ba: vstr         s0, [sb, #0xb8]
0048b2be: vstr         s0, [sb, #0xbc]
0048b2c2: vstr         s0, [sb, #0xc0]
0048b2c6: vstr         s0, [sb, #0xc4]
0048b2ca: strd         r2, r2, [sb, #0xc8]
0048b2ce: str.w        sl, [sb, #0xd0]
0048b2d2: strb.w       sl, [sb, #0xd4]
0048b2d6: str.w        sl, [sb, #0xd8]
0048b2da: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
