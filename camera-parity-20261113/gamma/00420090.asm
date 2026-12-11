00420090: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
00420094: add.w        fp, sp, #0x18
00420098: ldr          r4, [r0, #0x10]
0042009a: mov          r5, r3
0042009c: mov          r6, r2
0042009e: mov          r7, r1
004200a0: cbnz         r4, #0x4200a6
004200a2: ldr          r0, [pc, #0x34] ; 0xfffffefe
004200a4: b            #0x4200d2
004200a6: movs         r3, #0
004200a8: strd         r3, r3, [sp]
004200ac: ldr          r3, [r4]
004200ae: add          r2, sp, #4
004200b0: mov          r1, sp
004200b2: ldr.w        r3, [r3, #0x680]
004200b6: mov          r0, r4
004200b8: blx          r3
004200ba: cbz          r0, #0x4200c2
004200bc: mvn          r0, #0x106
004200c0: b            #0x4200d2
004200c2: ldr          r3, [sp]
004200c4: movs         r0, #0
004200c6: str          r3, [r7]
004200c8: ldr          r3, [sp, #4]
004200ca: str          r3, [r6]
004200cc: mov.w        r3, #0x20000
004200d0: str          r3, [r5]
004200d2: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
