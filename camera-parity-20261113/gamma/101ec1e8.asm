101ec1e8: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
101ec1ec: add.w        fp, sp, #0x18
101ec1f0: ldr          r4, [r0, #0xc]
101ec1f2: mov          r6, r3
101ec1f4: mov          r5, r2
101ec1f6: mov          r7, r1
101ec1f8: cbnz         r4, #0x101ec200
101ec1fa: ldr          r0, [pc, #0x58] ; 0xfffffefe
101ec1fc: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
101ec200: cmp          r4, #1
101ec202: bne          #0x101ec23e
101ec204: ldr          r0, [r0, #4]
101ec206: movs         r3, #0
101ec208: mov          r2, sp
101ec20a: add          r1, sp, #4
101ec20c: strd         r3, r3, [sp]
101ec210: bl           #0x101ac054
101ec214: cmp          r0, #0
101ec216: bne          #0x101ec1fc
101ec218: ldr          r4, [sp]
101ec21a: cmp          r5, r4
101ec21c: bhs          #0x101ec224
101ec21e: ldr          r0, [pc, #0x30] ; 0xfffffefa
101ec220: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
101ec224: movw         r3, #0x60bc
101ec228: movt         r3, #0x1024
101ec22c: ldr          r1, [sp, #4]
101ec22e: mov          r2, r4
101ec230: ldr          r3, [r3]
101ec232: mov          r0, r7
101ec234: blx          r3
101ec236: str          r4, [r6]
101ec238: movs         r0, #0
101ec23a: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
101ec23e: ldr          r0, [r0, #8]
101ec240: mov          r3, r6
101ec242: mov          r2, r5
101ec244: mov          r1, r7
101ec246: bl           #0x10203dc8
101ec24a: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
