004b4244: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004b4248: add.w        fp, sp, #0x1c
004b424c: sub.w        sp, sp, #0x29c
004b4250: mov          r5, r2
004b4252: mov          r4, r1
004b4254: mov          r8, r0
004b4256: add          r0, sp, #8
004b4258: strd         r4, r5, [sp]
004b425c: mov          sb, r3
004b425e: bl           #0x4ad4c0
004b4262: cmp          r4, #0
004b4264: beq.w        #0x4b43a0
004b4268: ldr.w        sl, [sp, #0x2c4]
004b426c: cmp.w        sl, #0
004b4270: beq.w        #0x4b43a0
004b4274: cmp          r5, #0
004b4276: beq.w        #0x4b43a0
004b427a: mov          r3, r4
004b427c: ldm          r3!, {r4, r5, r6, r7}
004b427e: add.w        lr, sp, #8
004b4282: stm.w        lr!, {r4, r5, r6, r7}
004b4286: ldr          r5, [sp]
004b4288: ldr.w        r6, [r8, #0x2d8]
004b428c: adds         r5, #0x10
004b428e: ldm          r5!, {r1, r2, r3, r4}
004b4290: stm.w        lr!, {r1, r2, r3, r4}
004b4294: add.w        r4, r6, #0x48
004b4298: ldm          r5!, {r0, r1, r2, r3}
004b429a: stm.w        lr!, {r0, r1, r2, r3}
004b429e: ldm          r5!, {r0, r1, r2, r3}
004b42a0: add.w        r5, r8, #0x2a4
004b42a4: stm.w        lr, {r0, r1, r2, r3}
004b42a8: ldrh         r3, [r6, #4]
004b42aa: strh.w       r3, [r8, #0x2a0]
004b42ae: ldrh         r3, [r6, #0x2c]
004b42b0: strh.w       r3, [r8, #0x2a2]
004b42b4: ldm          r4!, {r0, r1, r2, r3}
004b42b6: stm          r5!, {r0, r1, r2, r3}
004b42b8: ldm          r4!, {r0, r1, r2, r3}
004b42ba: stm          r5!, {r0, r1, r2, r3}
004b42bc: ldm          r4!, {r2, r3}
004b42be: stm          r5!, {r2, r3}
004b42c0: add          r2, sp, #0x48
004b42c2: ldr          r3, [r6, #0x70]
004b42c4: ldr          r1, [sp, #4]
004b42c6: str.w        r3, [r8, #0x2cc]
004b42ca: ldr          r3, [r6, #0x74]
004b42cc: str.w        r3, [r8, #0x2d0]
004b42d0: ldrh.w       r3, [r6, #0x78]
004b42d4: strh.w       r3, [r8, #0x2d4]
004b42d8: movs         r3, #1
004b42da: strb.w       r3, [r8, #0x2d6]
004b42de: bl           #0x4b49a0
004b42e2: mov          r7, r0
004b42e4: cmp          r7, #0
004b42e6: bne          #0x4b43a2
004b42e8: ldr          r6, [sp, #0x2cc]
004b42ea: cbz          r6, #0x4b4306
004b42ec: ldm          r6!, {r1, r2, r3, r4}
004b42ee: add          r5, sp, #0x218
004b42f0: stm          r5!, {r1, r2, r3, r4}
004b42f2: ldm          r6!, {r1, r2, r3, r4}
004b42f4: stm          r5!, {r1, r2, r3, r4}
004b42f6: ldm          r6!, {r0, r1, r2, r3}
004b42f8: stm          r5!, {r0, r1, r2, r3}
004b42fa: ldm.w        r6, {r0, r2, r3, r4}
004b42fe: stm.w        r5, {r0, r2, r3, r4}
004b4302: ldr          r3, [r6, #0x10]
004b4304: str          r3, [r5, #0x10]
004b4306: cmp.w        sb, #0
004b430a: beq          #0x4b431a
004b430c: ldm.w        sb!, {r0, r2, r3, r4}
004b4310: add          r5, sp, #0x1a4
004b4312: stm          r5!, {r0, r2, r3, r4}
004b4314: ldm.w        sb, {r2, r3}
004b4318: stm          r5!, {r2, r3}
004b431a: add          r0, sp, #0x1bc
004b431c: mov          r1, sl
004b431e: bl           #0x4ac8c4
004b4322: ldr          r5, [sp, #0x2c8]
004b4324: cbz          r5, #0x4b4330
004b4326: ldm          r5!, {r0, r1, r2, r3}
004b4328: add          r4, sp, #0x1e8
004b432a: stm          r4!, {r0, r1, r2, r3}
004b432c: ldm          r5!, {r2, r3}
004b432e: stm          r4!, {r2, r3}
004b4330: ldr          r5, [sp, #0x2c0]
004b4332: cbz          r5, #0x4b433e
004b4334: ldm          r5!, {r0, r1, r2, r3}
004b4336: add          r4, sp, #0x25c
004b4338: stm          r4!, {r0, r1, r2, r3}
004b433a: ldm          r5!, {r2, r3}
004b433c: stm          r4!, {r2, r3}
004b433e: ldr          r5, [sp, #0x2d0]
004b4340: cbz          r5, #0x4b4350
004b4342: ldm.w        r5, {r0, r1, r2, r3}
004b4346: add          r4, sp, #0x274
004b4348: stm.w        r4, {r0, r1, r2, r3}
004b434c: ldr          r3, [r5, #0x10]
004b434e: str          r3, [r4, #0x10]
004b4350: ldr          r5, [sp, #0x2d4]
004b4352: cbz          r5, #0x4b4362
004b4354: ldm.w        r5, {r0, r1, r2, r3}
004b4358: add          r4, sp, #0x288
004b435a: stm.w        r4, {r0, r1, r2, r3}
004b435e: ldr          r3, [r5, #0x10]
004b4360: str          r3, [r4, #0x10]
004b4362: add.w        r0, r8, #0xc
004b4366: add          r1, sp, #8
004b4368: mov.w        r2, #0x294
004b436c: bl           #0x4010e0
004b4370: ldrb.w       r3, [r8, #0x2f]
004b4374: cbnz         r3, #0x4b438e
004b4376: ldr          r3, [sp, #0x1f0]
004b4378: cmp          r3, #1
004b437a: bgt          #0x4b438e
004b437c: ldr.w        r3, [r8, #0x39c]
004b4380: str.w        r3, [r8, #0x5d0]
004b4384: ldr.w        r3, [r8, #0x40]
004b4388: str.w        r3, [r8, #0x5d4]
004b438c: b            #0x4b43a2
004b438e: ldr.w        r3, [r8, #0x39c]
004b4392: str.w        r3, [r8, #0x694]
004b4396: ldr.w        r3, [r8, #0x40]
004b439a: str.w        r3, [r8, #0x698]
004b439e: b            #0x4b43a2
004b43a0: ldr          r7, [pc, #0x74] ; literal 0xfffffefa
004b43a2: ldr.w        r3, [r8, #0x1fc]
004b43a6: cmp          r3, #0
004b43a8: bge          #0x4b43d0
004b43aa: ldrb.w       r3, [r8, #0x1f9]
004b43ae: movs         r2, #2
004b43b0: cmp          r3, #0
004b43b2: ldr.w        r3, [r8, #0x1ec]
004b43b6: it           ne
004b43b8: movne        r2, #1
004b43ba: cmp.w        r3, #0x100
004b43be: ldrb.w       r3, [r8, #0x1f8]
004b43c2: it           eq
004b43c4: moveq        r2, #1
004b43c6: cmp          r3, #0
004b43c8: it           ne
004b43ca: movne        r2, #0x19
004b43cc: str.w        r2, [r8, #0x1fc]
004b43d0: ldr.w        r3, [r8, #0x14]
004b43d4: ldrsh.w      r1, [r8, #0x2d4]
004b43d8: add.w        r2, r8, #0x2cc
004b43dc: cmp          r3, #1
004b43de: it           eq
004b43e0: moveq        r3, #1
004b43e2: it           ne
004b43e4: movne        r3, #0
004b43e6: add.w        r0, r8, #0x1a8
004b43ea: bl           #0x4e3b28
004b43ee: orrs         r0, r7
004b43f0: bne          #0x4b440e
004b43f2: ldrb.w       r3, [r8, #8]
004b43f6: cbnz         r3, #0x4b4406
004b43f8: mov          r0, r8
004b43fa: add.w        sp, sp, #0x29c
004b43fe: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004b4402: b.w          #0x4ad7d0
004b4406: add.w        sp, sp, #0x29c
004b440a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004b440e: add.w        sp, sp, #0x29c
004b4412: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
