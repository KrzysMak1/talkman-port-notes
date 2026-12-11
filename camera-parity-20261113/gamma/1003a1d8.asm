1003a1d8: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
1003a1dc: add.w        fp, sp, #0x18
1003a1e0: ldrb         r3, [r3]
1003a1e2: mov          r6, r1
1003a1e4: mov          r5, r0
1003a1e6: ldr          r0, [r6]
1003a1e8: strb.w       r3, [sp]
1003a1ec: ldr          r3, [r5, #8]
1003a1ee: mov          r7, r2
1003a1f0: subs         r3, r0, r3
1003a1f2: adds         r4, r3, #1
1003a1f4: ldr          r3, [r5, #0xc]
1003a1f6: cmp          r4, r3
1003a1f8: it           hi
1003a1fa: movhi        r3, #0
1003a1fc: bhi          #0x1003a216
1003a1fe: movw         r3, #0x60bc
1003a202: movt         r3, #0x1024
1003a206: movs         r2, #1
1003a208: mov          r1, sp
1003a20a: ldr          r3, [r3]
1003a20c: blx          r3
1003a20e: ldr          r3, [r6]
1003a210: adds         r3, r3, #1
1003a212: str          r3, [r6]
1003a214: movs         r3, #1
1003a216: and          r4, r3, #1
1003a21a: movw         r3, #0xffff
1003a21e: ldr          r0, [r6]
1003a220: strh.w       r3, [sp]
1003a224: ldr          r3, [r5, #8]
1003a226: str          r0, [r7]
1003a228: subs         r3, r0, r3
1003a22a: adds         r2, r3, #2
1003a22c: ldr          r3, [r5, #0xc]
1003a22e: cmp          r2, r3
1003a230: it           hi
1003a232: movhi        r3, #0
1003a234: bhi          #0x1003a24e
1003a236: movw         r3, #0x60bc
1003a23a: movt         r3, #0x1024
1003a23e: movs         r2, #2
1003a240: mov          r1, sp
1003a242: ldr          r3, [r3]
1003a244: blx          r3
1003a246: ldr          r3, [r6]
1003a248: adds         r3, r3, #2
1003a24a: str          r3, [r6]
1003a24c: movs         r3, #1
1003a24e: ldr          r0, [sp, #0x24]
1003a250: ands         r4, r3
1003a252: bl           #0x102454ac
1003a256: mov          r7, r0
1003a258: ldr.w        r3, [r5, #0x164]
1003a25c: cmp          r7, #0xf0
1003a25e: it           gt
1003a260: movgt        r7, #0xf0
1003a262: cmp          r3, r7
1003a264: bne          #0x1003a294
1003a266: ldr          r1, [sp, #0x24]
1003a268: add.w        r0, r5, #0x74
1003a26c: mov          r2, r7
1003a26e: bl           #0x10245a0c
1003a272: cbnz         r0, #0x1003a294
1003a274: movs         r2, #0xfe
1003a276: mov          r1, r6
1003a278: mov          r0, r5
1003a27a: bl           #0x1003a0b8
1003a27e: ldr          r2, [sp, #0x20]
1003a280: and.w        r8, r0, r4
1003a284: mov          r0, r5
1003a286: mov          r1, r6
1003a288: bl           #0x1003a148
1003a28c: and.w        r0, r0, r8
1003a290: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
1003a294: ldr          r2, [sp, #0x24]
1003a296: mov          r1, r6
1003a298: mov          r0, r5
1003a29a: bl           #0x1003a148
1003a29e: and.w        r8, r0, r4
1003a2a2: movw         r4, #0x60c4
1003a2a6: movt         r4, #0x1024
1003a2aa: ldr          r2, [sp, #0x24]
1003a2ac: mov          r3, r7
1003a2ae: ldr          r4, [r4]
1003a2b0: movs         r1, #0xf0
1003a2b2: add.w        r0, r5, #0x74
1003a2b6: blx          r4
1003a2b8: ldr          r2, [sp, #0x20]
1003a2ba: mov          r1, r6
1003a2bc: mov          r0, r5
1003a2be: str.w        r7, [r5, #0x164]
1003a2c2: bl           #0x1003a148
1003a2c6: and.w        r0, r0, r8
1003a2ca: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
