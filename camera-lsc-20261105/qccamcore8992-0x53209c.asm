0053209c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
005320a0: add.w        fp, sp, #0x1c
005320a4: vpush        {d8}
005320a8: bl           #0x4018dc
005320ac: sub          sp, #0xf8
005320ae: movs         r3, #0
005320b0: strb.w       r3, [sp, #0x20]
005320b4: ldr          r3, [r0, #4]
005320b6: movw         sb, #0x4fd0
005320ba: mov          r8, r0
005320bc: ldr.w        r2, [r3, sb]
005320c0: ldr.w        r0, [pc, #0x47c]
005320c4: add          r1, sp, #0x20
005320c6: bl           #0x43c318
005320ca: mov          r7, r0
005320cc: cbz          r7, #0x5320de
005320ce: ldr.w        r1, [pc, #0x46c]
005320d2: ldr.w        r0, [pc, #0x464]
005320d6: mov          r2, r7
005320d8: bl           #0x426700
005320dc: b            #0x5324b0
005320de: ldrb.w       r3, [sp, #0x20]
005320e2: cmp          r3, #0
005320e4: bne.w        #0x5324b0
005320e8: ldr.w        r3, [r8, #4]
005320ec: movw         r6, #0x4fcc
005320f0: movw         r5, #0x4738
005320f4: ldr          r3, [r3, r6]
005320f6: ldr          r3, [r3, #0x20]
005320f8: adds         r0, r3, r5
005320fa: bl           #0x501934
005320fe: ldr.w        r3, [r8, #4]
00532102: mov          r4, r0
00532104: ldr          r3, [r3, r6]
00532106: ldr          r3, [r3, #0x20]
00532108: adds         r0, r3, r5
0053210a: bl           #0x501a68
0053210e: mov          r1, r4
00532110: cbnz         r0, #0x532114
