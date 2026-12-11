004204b8: push.w       {r4, r5, r6, fp, lr}
004204bc: add.w        fp, sp, #0xc
004204c0: bl           #0x4018dc
004204c4: sub          sp, #0x20
004204c6: mov          r5, r0
004204c8: ldr          r3, [r5, #0x10]
004204ca: mov          r4, r1
004204cc: cbnz         r3, #0x4204d2
004204ce: ldr          r0, [pc, #0x6c] ; 0xfffffefe
004204d0: b            #0x420532
004204d2: movs         r2, #0x28
004204d4: movs         r1, #0
004204d6: mov          r0, r4
004204d8: bl           #0x401040
004204dc: movs         r6, #1
004204de: mov          r0, sp
004204e0: movs         r2, #0x20
004204e2: movs         r1, #0
004204e4: str          r6, [r4]
004204e6: bl           #0x401040
004204ea: ldr          r3, [r5, #0x10]
004204ec: mov          r1, sp
004204ee: mov          r0, r3
004204f0: ldr          r3, [r3]
004204f2: ldr.w        r3, [r3, #0x6b4]
004204f6: blx          r3
004204f8: cbnz         r0, #0x420530
004204fa: ldrh.w       r3, [sp]
004204fe: add.w        r1, sp, #5
00420502: add.w        r0, r4, #0xb
00420506: strh         r3, [r4, #6]
00420508: ldrb.w       r3, [sp, #2]
0042050c: movs         r2, #0x11
0042050e: strb         r6, [r4, #4]
00420510: strb         r3, [r4, #8]
00420512: ldrb.w       r3, [sp, #3]
00420516: strb         r3, [r4, #9]
00420518: ldrb.w       r3, [sp, #4]
0042051c: strb         r3, [r4, #0xa]
0042051e: bl           #0x55ab80
00420522: add.w        r1, sp, #0x16
00420526: movs         r2, #9
00420528: add.w        r0, r4, #0x1d
0042052c: bl           #0x55ab80
00420530: movs         r0, #0
00420532: add          sp, #0x20
00420534: bl           #0x4018f4
00420538: pop.w        {r4, r5, r6, fp, pc}
