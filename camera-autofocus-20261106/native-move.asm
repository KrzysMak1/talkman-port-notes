000082b0: push         {r4, r5, r7, lr}
000082b2: sub          sp, #0x10
000082b4: mov          r4, r0
000082b6: ldr          r0, [pc, #0x70] ; 0x367a8
000082b8: ldr          r3, [pc, #0x74] ; 0x26e04
000082ba: mov          r5, r1
000082bc: add          r0, pc
000082be: ldr          r1, [pc, #0x6c] ; 0x26de6
000082c0: add          r3, pc
000082c2: ldr          r0, [r0]
000082c4: add          r1, pc
000082c6: ldr          r0, [r0]
000082c8: str          r0, [sp, #0xc]
000082ca: movs         r0, #4
000082cc: str          r2, [sp, #8]
000082ce: str          r2, [sp]
000082d0: mov          r2, r3
000082d2: mov          r3, r5
000082d4: blx          #0x5e58
000082d8: add          r2, sp, #8
000082da: mov          r0, r4
000082dc: mov          r1, r5
000082de: blx          #0x5f48
000082e2: mov          r0, r4
000082e4: blx          #0x5f54
000082e8: movw         r0, #0x34f0
000082ec: movs         r1, #1
000082ee: str          r1, [r4, r0]
000082f0: movw         r1, #0x34f4
000082f4: movw         r2, #0x34f8
000082f8: str          r5, [r4, r1]
000082fa: ldr          r1, [sp, #8]
000082fc: str          r1, [r4, r2]
000082fe: mov.w        r1, #0x3500
00008302: movs         r2, #0
00008304: str          r2, [r4, r1]
00008306: ldr          r1, [pc, #0x2c] ; 0x3675a
00008308: ldr          r2, [sp, #0xc]
0000830a: add          r1, pc
0000830c: ldr          r1, [r1]
0000830e: ldr          r1, [r1]
00008310: subs         r1, r1, r2
00008312: it           ne
00008314: blxne        #0x5e34
00008318: adds         r2, r4, r0
0000831a: mov          r0, r4
0000831c: movs         r1, #0x10
0000831e: add          sp, #0x10
00008320: pop.w        {r4, r5, r7, lr}
00008324: b.w          #0x2df88
00008328: str          r0, [r5, #0x78]
0000832a: movs         r3, r0
0000832c: ldr          r6, [r4, #0x5c]
0000832e: movs         r2, r0
00008330: ldr          r4, [r0, #0x60]
00008332: movs         r2, r0
00008334: str          r2, [r3, #0x74]
00008336: movs         r3, r0
