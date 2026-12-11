00420568: push.w       {r4, r5, r6, r7, fp, lr}
0042056c: add.w        fp, sp, #0x10
00420570: sub          sp, #0x18
00420572: mov          r4, r0
00420574: ldr          r3, [r4, #0x10]
00420576: mov          r5, r1
00420578: cbnz         r3, #0x42057e
0042057a: ldr          r0, [pc, #0x84] ; 0xfffffefe
0042057c: b            #0x4205fa
0042057e: movs         r2, #0x20
00420580: movs         r1, #0
00420582: mov          r0, r5
00420584: bl           #0x401040
00420588: movs         r6, #1
0042058a: movs         r3, #0
0042058c: str          r6, [r5]
0042058e: strb         r6, [r5, #4]
00420590: strb.w       r3, [sp]
00420594: ldr          r3, [r4, #0x10]
00420596: mov          r1, sp
00420598: mov          r0, r3
0042059a: ldr          r3, [r3]
0042059c: ldr.w        r3, [r3, #0x6bc]
004205a0: blx          r3
004205a2: ldrb.w       r3, [sp]
004205a6: movs         r7, #0
004205a8: str          r7, [r5, #8]
004205aa: strb         r3, [r5, #0xc]
004205ac: ldr          r3, [r4, #0x10]
004205ae: add          r1, sp, #4
004205b0: mov          r0, r3
004205b2: ldr          r3, [r3]
004205b4: ldr.w        r3, [r3, #0x7a4]
004205b8: blx          r3
004205ba: cbnz         r0, #0x4205d4
004205bc: ldr          r3, [sp, #4]
004205be: cbz          r3, #0x4205d2
004205c0: cmp          r3, #1
004205c2: beq          #0x4205ce
004205c4: cmp          r3, #2
004205c6: bne          #0x4205d4
004205c8: movs         r3, #2
004205ca: str          r3, [r5, #8]
004205cc: b            #0x4205d4
004205ce: str          r6, [r5, #8]
004205d0: b            #0x4205d4
004205d2: str          r7, [r5, #8]
004205d4: ldr          r4, [r4, #0x10]
004205d6: movs         r3, #0
004205d8: add          r2, sp, #8
004205da: mov          r0, r4
004205dc: ldr          r4, [r4]
004205de: movs         r1, #0xa
004205e0: ldr.w        r4, [r4, #0x3d8]
004205e4: blx          r4
004205e6: cbnz         r0, #0x4205f8
004205e8: ldr          r3, [sp, #8]
004205ea: str          r3, [r5, #0x10]
004205ec: ldr          r3, [sp, #0xc]
004205ee: str          r3, [r5, #0x14]
004205f0: ldr          r3, [sp, #0x10]
004205f2: str          r3, [r5, #0x18]
004205f4: ldr          r3, [sp, #0x14]
004205f6: str          r3, [r5, #0x1c]
004205f8: movs         r0, #0
004205fa: add          sp, #0x18
004205fc: pop.w        {r4, r5, r6, r7, fp, pc}
