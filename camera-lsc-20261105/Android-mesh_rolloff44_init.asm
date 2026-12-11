00005880: push         {r4, r5, r6, lr}
00005882: sub          sp, #8
00005884: mov          r5, r0
00005886: cbz          r5, #0x58e6
00005888: movw         r0, #0xee1c
0000588c: blx          #0x1884
00005890: mov          r6, r0
00005892: cbz          r6, #0x58fa
00005894: mov          r0, r6
00005896: movw         r1, #0xee1c
0000589a: blx          #0x18e4
0000589e: adr          r1, #0x80
000058a0: movs         r4, #1
000058a2: vld1.64      {d16, d17}, [r1:0x80]
000058a6: movw         r1, #0xcb5c
000058aa: mov.w        r2, #0x3f800000
000058ae: str          r4, [r6, r1]
000058b0: movw         r1, #0xc55c
000058b4: str          r2, [r6, r1]
000058b6: movw         r1, #0x2000
000058ba: movt         r1, #0x4580
000058be: str          r1, [r6]
000058c0: movw         r1, #0xedf8
000058c4: movs         r2, #0
000058c6: ldr          r0, [pc, #0x68]
000058c8: str          r2, [r6, r1]
000058ca: movw         r1, #0x312c
000058ce: add          r0, pc
000058d0: str          r6, [r5, r1]
000058d2: movs         r1, #2
000058d4: str          r1, [r5, #0x70]
000058d6: add.w        r1, r5, #0x7c
000058da: vst1.32      {d16, d17}, [r1]
000058de: movw         r1, #0xee14
000058e2: str          r0, [r6, r1]
000058e4: b            #0x5916
000058e6: ldr          r1, [pc, #0x58]
000058e8: movs         r4, #0
000058ea: ldr          r2, [pc, #0x58]
000058ec: movw         r0, #0xe87
000058f0: ldr          r3, [pc, #0x54]
000058f2: add          r1, pc
000058f4: add          r2, pc
000058f6: add          r3, pc
000058f8: b            #0x590c
000058fa: ldr          r1, [pc, #0x38]
000058fc: movs         r4, #0
000058fe: ldr          r2, [pc, #0x38]
00005900: movw         r0, #0xe8d
00005904: ldr          r3, [pc, #0x34]
00005906: add          r1, pc
00005908: add          r2, pc
0000590a: add          r3, pc
0000590c: strd         r0, r4, [sp]
00005910: movs         r0, #6
00005912: blx          #0x1614
00005916: mov          r0, r4
00005918: add          sp, #8
0000591a: pop          {r4, r5, r6, pc}
0000591c: nop          
0000591e: nop          
00005920: movs         r1, r0
00005922: movs         r0, r0
00005924: movs         r0, r0
00005926: movs         r0, r0
00005928: movs         r0, r0
0000592a: movs         r0, r0
0000592c: movs         r1, r0
0000592e: movs         r0, r0
00005930: ldr          r2, [r4, r2]
00005932: movs         r0, r0
00005934: movs         r4, #0xd2
00005936: movs         r0, r0
00005938: cmp          r1, #0xdc
0000593a: movs         r0, r0
0000593c: cmp          r7, #0x8e
0000593e: movs         r0, r0
00005940: movs         r4, #0xe6
00005942: movs         r0, r0
00005944: cmp          r7, #0x83
00005946: movs         r0, r0
00005948: cmp          r7, #0xa2
0000594a: movs         r0, r0
