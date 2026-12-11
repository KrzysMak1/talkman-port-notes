004b699c: push.w       {r4, r5, r6, r7, fp, lr}
004b69a0: add.w        fp, sp, #0x10
004b69a4: mov          r5, r1
004b69a6: ldrh         r4, [r5]
004b69a8: mov          r6, r3
004b69aa: mov          lr, r2
004b69ac: cmp          r6, r4
004b69ae: bgt          #0x4b69b6
004b69b0: ldrb         r0, [r2]
004b69b2: pop.w        {r4, r5, r6, r7, fp, pc}
004b69b6: add.w        r3, r5, r0, lsl #1
004b69ba: ldrh         r3, [r3, #-0x2]
004b69be: cmp          r6, r3
004b69c0: blt          #0x4b69ce
004b69c2: add.w        r3, r0, lr
004b69c6: ldrb         r0, [r3, #-0x1]
004b69ca: pop.w        {r4, r5, r6, r7, fp, pc}
004b69ce: subs         r1, r0, #2
004b69d0: movs         r2, #0
004b69d2: cmp          r1, #0
004b69d4: ble          #0x4b69ec
004b69d6: movs         r3, #0
004b69d8: add.w        r3, r5, r3, lsl #1
004b69dc: ldrh         r3, [r3, #2]
004b69de: cmp          r3, r6
004b69e0: bgt          #0x4b69ec
004b69e2: adds         r3, r2, #1
004b69e4: uxtb         r2, r3
004b69e6: mov          r3, r2
004b69e8: cmp          r2, r1
004b69ea: blt          #0x4b69d8
004b69ec: subs         r1, r0, #1
004b69ee: cmp          r2, r1
004b69f0: ble          #0x4b69f8
004b69f2: add.w        r3, r0, #0xff
004b69f6: uxtb         r2, r3
004b69f8: adds         r3, r2, #1
004b69fa: uxtb         r7, r3
004b69fc: cmp          r7, r1
004b69fe: ble          #0x4b6a06
004b6a00: add.w        r3, r0, #0xff
004b6a04: uxtb         r7, r3
004b6a06: ldrb.w       r4, [r2, lr]
004b6a0a: ldrb.w       r3, [r7, lr]
004b6a0e: ldrh.w       r0, [r5, r2, lsl #1]
004b6a12: subs         r1, r3, r4
004b6a14: ldrh.w       r3, [r5, r7, lsl #1]
004b6a18: subs         r2, r6, r0
004b6a1a: mul          r1, r1, r2
004b6a1e: subs         r0, r3, r0
004b6a20: cbnz         r0, #0x4b6a24
004b6a22: .byte        0xf9, 0xde
004b6a24: bl           #0x4015ec
004b6a28: add          r0, r4
004b6a2a: pop.w        {r4, r5, r6, r7, fp, pc}
