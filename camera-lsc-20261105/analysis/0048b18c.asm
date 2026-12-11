0048b18c: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
0048b190: add.w        fp, sp, #0x18
0048b194: vpush        {d8}
0048b198: mov          sb, r1
0048b19a: ldr          r1, [r1]
0048b19c: vmov.f32     s16, s0
0048b1a0: mov          r6, r3
0048b1a2: mov          r5, r2
0048b1a4: mov          r7, r0
0048b1a6: bl           #0x4b5724
0048b1aa: movs         r3, #2
0048b1ac: str          r3, [r7, #4]
0048b1ae: ldr.w        r4, [sb, #4]
0048b1b2: mov          r8, r0
0048b1b4: str          r4, [r7, #8]
0048b1b6: ldrb.w       r4, [sb, #0x10]
0048b1ba: strb         r4, [r7, #0x10]
0048b1bc: ldr.w        r4, [sb, #8]
0048b1c0: str          r4, [r7, #0x18]
0048b1c2: ldr          r4, [sp, #0x28]
0048b1c4: adds         r2, r5, r4
0048b1c6: subs         r3, r6, r2
0048b1c8: subs         r0, r3, r4
0048b1ca: cmp          r0, #0
0048b1cc: ble          #0x48b1f0
0048b1ce: ldr.w        r3, [sb, #0xc]
0048b1d2: mov.w        r4, #0x3e8
0048b1d6: subs         r2, r2, r3
0048b1d8: ldr          r3, [r7, #8]
0048b1da: subs         r3, r2, r3
0048b1dc: mul          r1, r3, r4
0048b1e0: cbnz         r0, #0x48b1e4
0048b1e2: .byte        0xf9, 0xde
0048b1e4: bl           #0x4015ec
0048b1e8: adds         r3, r0, r4
0048b1ea: cmp          r3, #0
0048b1ec: blt          #0x48b1f0
0048b1ee: str          r3, [r7, #0x1c]
0048b1f0: vstr         s16, [r7, #0x14]
0048b1f4: mov          r0, r8
0048b1f6: vpop         {d8}
0048b1fa: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
