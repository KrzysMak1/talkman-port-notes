004e52b8: push         {r0, r1, r2, r3}
004e52ba: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004e52be: add.w        fp, sp, #0x1c
004e52c2: sub          sp, #0x2c
004e52c4: mov          r5, r1
004e52c6: ldr          r4, [r5, #8]
004e52c8: mov          r8, r3
004e52ca: mov          sb, r2
004e52cc: ldrb.w       r4, [r4, #0x2d]
004e52d0: mov          r6, r0
004e52d2: mov.w        sl, #0
004e52d6: cbz          r4, #0x4e52e4
004e52d8: strb.w       sl, [r0, #0x4c]
004e52dc: str.w        sl, [r0, #0x30]
004e52e0: strd         sl, sl, [r0, #0x44]
004e52e4: ldr          r4, [r6, #0x1c]
004e52e6: ldr          r1, [sp, #0x64]
004e52e8: cmp          r1, r4
004e52ea: beq          #0x4e52f8
004e52ec: strb.w       sl, [r6, #0x4c]
004e52f0: str.w        sl, [r6, #0x30]
004e52f4: strd         sl, sl, [r6, #0x44]
004e52f8: ldr          r3, [sp, #0x68]
004e52fa: adds         r4, r6, #4
004e52fc: add          r0, sp, #0x6c
004e52fe: strd         r1, r3, [r6, #0x1c]
004e5302: ldm          r0!, {r1, r2, r3}
004e5304: stm          r4!, {r1, r2, r3}
004e5306: add          r0, sp, #0x78
004e5308: ldm          r0!, {r1, r2, r3}
004e530a: add.w        r4, r6, #0x10
004e530e: stm          r4!, {r1, r2, r3}
004e5310: ldr          r3, [sp, #0x8c]
004e5312: ldr          r7, [sp, #0x84]
004e5314: str          r3, [r6, #0x2c]
004e5316: ldr          r3, [r5, #0x38]
004e5318: cmp          r7, #1
004e531a: bne          #0x4e5342
004e531c: movs         r4, #0
004e531e: cmp          r3, #0
004e5320: ble          #0x4e5362
004e5322: mov.w        sl, #1
004e5326: ldr          r3, [r5, #0x34]
004e5328: mov          r1, r4
004e532a: mov          r0, r3
004e532c: ldr          r3, [r3]
004e532e: ldr          r2, [r3, #8]
004e5330: blx          r2
004e5332: ldr          r3, [r0]
004e5334: adds         r4, r4, #1
004e5336: strb.w       sl, [r3, #0x59]
004e533a: ldr          r2, [r5, #0x38]
004e533c: cmp          r4, r2
004e533e: blt          #0x4e5326
004e5340: b            #0x4e5362
004e5342: movs         r4, #0
004e5344: cmp          r3, #0
004e5346: ble          #0x4e5362
004e5348: ldr          r3, [r5, #0x34]
004e534a: mov          r1, r4
004e534c: mov          r0, r3
004e534e: ldr          r3, [r3]
004e5350: ldr          r2, [r3, #8]
004e5352: blx          r2
004e5354: ldr          r3, [r0]
004e5356: adds         r4, r4, #1
004e5358: strb.w       sl, [r3, #0x59]
004e535c: ldr          r2, [r5, #0x38]
004e535e: cmp          r4, r2
004e5360: blt          #0x4e5348
004e5362: ldrb.w       r3, [sp, #0xa8]
004e5366: mov          r2, sb
004e5368: mov          r1, r5
004e536a: str          r3, [sp, #0x24]
004e536c: ldrsh.w      r3, [sp, #0xa4]
004e5370: mov          r0, r6
004e5372: str          r7, [sp]
004e5374: str          r3, [sp, #0x20]
004e5376: ldrb.w       r3, [sp, #0xa0]
004e537a: str          r3, [sp, #0x1c]
004e537c: ldr          r3, [r6, #0x1c]
004e537e: str          r3, [sp, #0x18]
004e5380: ldr          r3, [sp, #0x9c]
004e5382: str          r3, [sp, #0x14]
004e5384: ldrb.w       r3, [sp, #0x98]
004e5388: str          r3, [sp, #0x10]
004e538a: ldrb.w       r3, [sp, #0x94]
004e538e: str          r3, [sp, #0xc]
004e5390: ldrb.w       r3, [sp, #0x90]
004e5394: str          r3, [sp, #8]
004e5396: ldr          r3, [sp, #0x88]
004e5398: str          r3, [sp, #4]
004e539a: mov          r3, r8
004e539c: bl           #0x4e53bc
004e53a0: add.w        r4, r6, #0x58
004e53a4: ldm.w        r4, {r0, r1, r2, r3}
004e53a8: ldr          r5, [sp, #0x60]
004e53aa: stm.w        r5, {r0, r1, r2, r3}
004e53ae: ldr          r3, [r4, #0x10]
004e53b0: str          r3, [r5, #0x10]
004e53b2: add          sp, #0x2c
004e53b4: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp}
004e53b8: ldr          pc, [sp], #0x14
