00447164: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
00447168: add.w        fp, sp, #0x18
0044716c: ldrb.w       r4, [r0, #0x344]
00447170: mov          r6, r3
00447172: mov          r5, r2
00447174: mov          r7, r1
00447176: cbnz         r4, #0x44717e
00447178: ldr          r0, [pc, #0x5c]
0044717a: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
0044717e: ldr          r0, [r0, #8]
00447180: ldr          r3, [r0, #0xc]
00447182: cmp          r3, #0
00447184: beq          #0x447178
00447186: cmp          r3, #1
00447188: bne          #0x4471bc
0044718a: ldr          r0, [r0, #4]
0044718c: movs         r3, #0
0044718e: mov          r2, sp
00447190: add          r1, sp, #4
00447192: strd         r3, r3, [sp]
00447196: bl           #0x4a0108
0044719a: cmp          r0, #0
0044719c: bne          #0x44717a
0044719e: ldr          r4, [sp]
004471a0: cmp          r5, r4
004471a2: bhs          #0x4471aa
004471a4: ldr          r0, [pc, #0x2c]
004471a6: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
004471aa: ldr          r1, [sp, #4]
004471ac: mov          r2, r4
004471ae: mov          r0, r7
004471b0: bl           #0x4010e0
004471b4: str          r4, [r6]
004471b6: movs         r0, #0
004471b8: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
004471bc: ldr          r0, [r0, #8]
004471be: mov          r3, r6
004471c0: mov          r2, r5
004471c2: mov          r1, r7
004471c4: bl           #0x4a2d70
004471c8: cmp          r0, #0
004471ca: bne          #0x44717a
004471cc: movs         r0, #0
004471ce: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
