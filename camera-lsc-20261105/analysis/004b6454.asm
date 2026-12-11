004b6454: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
004b6458: add.w        fp, sp, #0x18
004b645c: mov          r6, r0
004b645e: mov          r5, r2
004b6460: ldr          r2, [r6, #4]
004b6462: mov          r7, r1
004b6464: ldr          r3, [r2, #0xc]
004b6466: cmp          r3, #1
004b6468: bhs          #0x4b646c
004b646a: udf          #0xfc
004b646c: ldr          r3, [r2, #0x10]
004b646e: mov.w        r8, #1
004b6472: mov.w        sb, #0
004b6476: cmp          r3, r7
004b6478: bne          #0x4b648a
004b647a: ldr          r4, [r6, #4]
004b647c: ldr          r3, [r4, #0xc]
004b647e: cmp          r3, #2
004b6480: bhs          #0x4b6484
004b6482: udf          #0xfc
004b6484: ldr          r3, [r4, #0x14]
004b6486: cmp          r3, r5
004b6488: beq          #0x4b64c6
004b648a: movs         r4, #1
004b648c: cmp          r5, #0
004b648e: mov          r2, r5
004b6490: ldr          r0, [r6, #4]
004b6492: it           ne
004b6494: movne        r4, #2
004b6496: it           eq
004b6498: moveq        r2, #1
004b649a: cbnz         r7, #0x4b649e
004b649c: udf          #0xfc
004b649e: cbnz         r2, #0x4b64a2
004b64a0: udf          #0xfc
004b64a2: ldr          r3, [r0, #8]
004b64a4: mul          r1, r2, r7
004b64a8: cmp          r1, r3
004b64aa: bls          #0x4b64ae
004b64ac: udf          #0xfc
004b64ae: strd         r7, r2, [r0, #0x10]
004b64b2: strd         r8, r8, [r0, #0x18]
004b64b6: str.w        r8, [r0, #0x20]
004b64ba: str          r1, [r0, #4]
004b64bc: str          r4, [r0, #0xc]
004b64be: bl           #0x495d80
004b64c2: strb.w       sb, [r6, #0x14]
004b64c6: ldr          r2, [r6, #8]
004b64c8: ldr          r3, [r2, #0xc]
004b64ca: cmp          r3, #1
004b64cc: bhs          #0x4b64d0
004b64ce: udf          #0xfc
004b64d0: ldr          r3, [r2, #0x10]
004b64d2: cmp          r3, r7
004b64d4: bne          #0x4b64ec
004b64d6: ldr          r2, [r6, #8]
004b64d8: ldr          r3, [r2, #0xc]
004b64da: cmp          r3, #2
004b64dc: bhs          #0x4b64e0
004b64de: udf          #0xfc
004b64e0: ldr          r3, [r2, #0x14]
004b64e2: cmp          r3, r5
004b64e4: bne          #0x4b64ec
004b64e6: movs         r0, #0
004b64e8: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
004b64ec: ldr          r0, [r6, #8]
004b64ee: movs         r1, #1
004b64f0: cbz          r5, #0x4b64f6
004b64f2: movs         r1, #2
004b64f4: b            #0x4b64f8
004b64f6: movs         r5, #1
004b64f8: cbnz         r7, #0x4b64fc
004b64fa: udf          #0xfc
004b64fc: cbnz         r5, #0x4b6500
004b64fe: udf          #0xfc
004b6500: ldr          r3, [r0, #8]
004b6502: mul          r2, r5, r7
004b6506: cmp          r2, r3
004b6508: bls          #0x4b650c
004b650a: udf          #0xfc
004b650c: strd         r7, r5, [r0, #0x10]
004b6510: strd         r8, r8, [r0, #0x18]
004b6514: str.w        r8, [r0, #0x20]
004b6518: str          r2, [r0, #4]
004b651a: str          r1, [r0, #0xc]
004b651c: bl           #0x495d80
004b6520: strb.w       sb, [r6, #0x14]
004b6524: movs         r0, #0
004b6526: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
