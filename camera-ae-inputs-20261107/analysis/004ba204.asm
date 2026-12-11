004ba204: push.w       {r4, r5, r6, r7, fp, lr}
004ba208: add.w        fp, sp, #0x10
004ba20c: sub          sp, #0x18
004ba20e: mov          r5, r1
004ba210: ldr          r3, [r5]
004ba212: mov          r4, r0
004ba214: movs         r7, #0
004ba216: str          r3, [r4]
004ba218: ldr          r3, [r5, #4]
004ba21a: str          r3, [r4, #4]
004ba21c: ldr          r3, [r5, #8]
004ba21e: str          r3, [r4, #8]
004ba220: ldrb         r3, [r5, #0xc]
004ba222: strb         r3, [r4, #0xc]
004ba224: ldrh         r3, [r5, #0xe]
004ba226: strh         r3, [r4, #0xe]
004ba228: ldrh         r3, [r5, #0x10]
004ba22a: strh         r3, [r4, #0x10]
004ba22c: ldrh         r3, [r5, #0x12]
004ba22e: strh         r3, [r4, #0x12]
004ba230: ldrh         r3, [r5, #0x14]
004ba232: strh         r3, [r4, #0x14]
004ba234: ldrh         r3, [r5, #0x16]
004ba236: strh         r3, [r4, #0x16]
004ba238: ldrd         r3, r2, [r5, #0x6c]
004ba23c: ldrd         r1, r0, [r5, #0x74]
004ba240: mov          r6, r3
004ba242: cmp          r3, r0
004ba244: it           gt
004ba246: movgt        r6, r0
004ba248: cmp          r2, r1
004ba24a: mov          lr, r2
004ba24c: it           gt
004ba24e: movgt        lr, r1
004ba250: cmp          r6, lr
004ba252: bgt          #0x4ba25c
004ba254: cmp          r3, r0
004ba256: ble          #0x4ba264
004ba258: mov          r3, r0
004ba25a: b            #0x4ba264
004ba25c: cmp          r2, r1
004ba25e: mov          r3, r2
004ba260: it           gt
004ba262: movgt        r3, r1
004ba264: str          r3, [r4, #0x60]
004ba266: asrs         r3, r3, #2
004ba268: str          r3, [r4, #0x64]
004ba26a: ldrh.w       r3, [r5, #0x7c]
004ba26e: strh.w       r3, [r4, #0x6c]
004ba272: ldr.w        r3, [r5, #0x7e]
004ba276: str          r3, [r4, #0x68]
004ba278: mov.w        r3, #0x700
004ba27c: str          r3, [r4, #0x70]
004ba27e: ldrsh.w      r3, [r4, #0x68]
004ba282: cmp          r3, #0
004ba284: ble          #0x4ba2c6
004ba286: ldrsh.w      r3, [r4, #0x6a]
004ba28a: cmp          r3, #0
004ba28c: ble          #0x4ba2c6
004ba28e: ldrsh.w      r1, [r4, #0x12]
004ba292: cmp.w        r1, #0x100
004ba296: bne          #0x4ba2a2
004ba298: ldrsh.w      r3, [r4, #0x14]
004ba29c: cmp.w        r3, #0x100
004ba2a0: beq          #0x4ba2c6
004ba2a2: ldrsh.w      r3, [r4, #0x68]
004ba2a6: ldrsh.w      r2, [r4, #0x14]
004ba2aa: mul          r3, r3, r1
004ba2ae: adds         r3, #0x80
004ba2b0: asrs         r3, r3, #8
004ba2b2: strh.w       r3, [r4, #0x68]
004ba2b6: ldrsh.w      r3, [r4, #0x6a]
004ba2ba: mul          r3, r3, r2
004ba2be: adds         r3, #0x80
004ba2c0: asrs         r3, r3, #8
004ba2c2: strh.w       r3, [r4, #0x6a]
004ba2c6: ldr          r5, [r4, #0x78]
004ba2c8: cmp          r5, #0
004ba2ca: bne          #0x4ba350
004ba2cc: ldr          r3, [r4]
004ba2ce: cbz          r3, #0x4ba34c
004ba2d0: ldr          r3, [r4, #4]
004ba2d2: cbz          r3, #0x4ba34c
004ba2d4: ldr          r3, [r4, #8]
004ba2d6: cbz          r3, #0x4ba34c
004ba2d8: ldrsb.w      r1, [r4, #0xc]
004ba2dc: cmp          r1, #0
004ba2de: ble          #0x4ba34c
004ba2e0: add.w        r5, r4, #0x74
004ba2e4: mov          r0, r5
004ba2e6: bl           #0x4bbd78
004ba2ea: mov          r7, r0
004ba2ec: cbnz         r7, #0x4ba34c
004ba2ee: ldrsh.w      r3, [r4, #0x14]
004ba2f2: ldrd         r1, r2, [r4, #4]
004ba2f6: ldr          r0, [r4]
004ba2f8: str          r3, [sp, #0xc]
004ba2fa: ldrsh.w      r3, [r4, #0x12]
004ba2fe: str          r5, [sp, #0x10]
004ba300: str          r3, [sp, #8]
004ba302: ldrsh.w      r3, [r4, #0x10]
004ba306: str          r3, [sp, #4]
004ba308: ldrsh.w      r3, [r4, #0xe]
004ba30c: str          r3, [sp]
004ba30e: ldrsb.w      r3, [r4, #0xc]
004ba312: bl           #0x4bbe50
004ba316: mov          r7, r0
004ba318: cbnz         r7, #0x4ba34c
004ba31a: movw         r6, #0x5350
004ba31e: movt         r6, #0x5a
004ba322: movs         r5, #0
004ba324: ldr          r2, [r6], #4
004ba328: ldrsb.w      r1, [r4, #0x74]
004ba32c: ldr          r0, [r4, #0x78]
004ba32e: bl           #0x4a8468
004ba332: cmp          r0, #0
004ba334: blt          #0x4ba34a
004ba336: add.w        r3, r0, #0x80
004ba33a: asrs         r2, r3, #8
004ba33c: adds         r3, r5, r4
004ba33e: adds         r5, r5, #1
004ba340: cmp          r5, #0x18
004ba342: strb.w       r2, [r3, #0x84]
004ba346: blt          #0x4ba324
004ba348: b            #0x4ba34c
004ba34a: ldr          r7, [pc, #0x44] ; 0xfffffefc f32=nan
004ba34c: ldr          r5, [r4, #0x78]
004ba34e: cbz          r5, #0x4ba37e
004ba350: ldrsb.w      r1, [r4, #0x74]
004ba354: cmp          r1, #0
004ba356: ble          #0x4ba386
004ba358: movw         r2, #0xed8
004ba35c: mov          r0, r5
004ba35e: bl           #0x4a8468
004ba362: add.w        r3, r0, #0x80
004ba366: asrs         r3, r3, #8
004ba368: add.w        r3, r3, r3, lsl #1
004ba36c: add.w        r2, r5, r3, lsl #1
004ba370: ldr.w        r3, [r5, r3, lsl #1]
004ba374: str.w        r3, [r4, #0x9c]
004ba378: ldrh         r3, [r2, #4]
004ba37a: strh.w       r3, [r4, #0xa0]
004ba37e: mov          r0, r7
004ba380: add          sp, #0x18
004ba382: pop.w        {r4, r5, r6, r7, fp, pc}
004ba386: mov          r0, r7
004ba388: add          sp, #0x18
004ba38a: pop.w        {r4, r5, r6, r7, fp, pc}
