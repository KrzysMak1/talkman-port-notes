00004420: push         {r4, r5, r6, r7, lr}
00004422: sub          sp, #0xc
00004424: mov          r6, r0
00004426: mov          r4, r1
00004428: cmp          r6, #0
0000442a: beq          #0x44d0
0000442c: cmp          r4, #0
0000442e: beq          #0x44d0
00004430: movw         r0, #0x312c
00004434: ldr          r7, [r6, r0]
00004436: cmp          r7, #0
00004438: beq          #0x44f0
0000443a: add.w        r5, r6, #0x10
0000443e: mov          r0, r5
00004440: blx          #0x1794
00004444: ldr          r0, [r6, #0x48]
00004446: cbnz         r0, #0x4498
00004448: movw         r0, #0xc51c
0000444c: vldr         s0, [r4, #0x40]
00004450: add          r0, r7
00004452: vldr         d16, [pc, #0xc4]
00004456: vldr         s2, [r0]
0000445a: vsub.f32     s0, s2, s0
0000445e: vabs.f32     s0, s0
00004462: vcvt.f64.f32 d17, s0
00004466: vcmpe.f64    d17, d16
0000446a: vmrs         apsr_nzcv, fpscr
0000446e: bpl          #0x4494
00004470: movw         r0, #0xc4e0
00004474: vldr         s0, [r4, #4]
00004478: add          r0, r7
0000447a: vldr         s2, [r0]
0000447e: vsub.f32     s0, s2, s0
00004482: vabs.f32     s0, s0
00004486: vcvt.f64.f32 d17, s0
0000448a: vcmpe.f64    d17, d16
0000448e: vmrs         apsr_nzcv, fpscr
00004492: bmi          #0x4498
00004494: movs         r0, #1
00004496: str          r0, [r6, #0x48]
00004498: movw         r0, #0xc4dc
0000449c: mov          r1, r4
0000449e: add          r0, r7
000044a0: movw         r2, #0x58c
000044a4: blx          #0x17f4
000044a8: ldr          r0, [r7, #4]
000044aa: cbnz         r0, #0x44c6
000044ac: movw         r0, #0xee18
000044b0: ldr          r0, [r7, r0]
000044b2: cmp          r0, #1
000044b4: beq          #0x44c6
000044b6: movw         r0, #0xedf8
000044ba: movw         r1, #0xc51c
000044be: add          r0, r7
000044c0: add          r1, r7
000044c2: blx          #0x18a8
000044c6: mov          r0, r5
000044c8: blx          #0x17a0
000044cc: movs         r4, #1
000044ce: b            #0x450c
000044d0: ldr          r1, [pc, #0x4c]
000044d2: movw         r0, #0xb9d
000044d6: ldr          r2, [pc, #0x4c]
000044d8: ldr          r3, [pc, #0x4c]
000044da: add          r1, pc
000044dc: add          r2, pc
000044de: strd         r0, r6, [sp]
000044e2: add          r3, pc
000044e4: movs         r0, #6
000044e6: str          r4, [sp, #8]
000044e8: blx          #0x1614
000044ec: movs         r4, #0
000044ee: b            #0x450c
000044f0: ldr          r1, [pc, #0x38]
000044f2: movs         r4, #0
000044f4: ldr          r2, [pc, #0x38]
000044f6: movw         r0, #0xba3
000044fa: ldr          r3, [pc, #0x38]
000044fc: add          r1, pc
000044fe: add          r2, pc
00004500: strd         r0, r4, [sp]
00004504: add          r3, pc
00004506: movs         r0, #6
00004508: blx          #0x1614
0000450c: mov          r0, r4
0000450e: add          sp, #0xc
00004510: pop          {r4, r5, r6, r7, pc}
00004512: nop          
00004514: nop          
00004516: nop          
00004518: orrs         r5, r5
0000451a: adds.w       r6, ip, r2, asr #15
0000451e: subs         r7, #0x1a
00004520: subs         r0, #0xfe
00004522: movs         r0, r0
00004524: subs         r1, #0xee
00004526: movs         r0, r0
00004528: ands         r2, r6
0000452a: movs         r0, r0
0000452c: subs         r0, #0xdc
0000452e: movs         r0, r0
00004530: subs         r5, #0xe6
00004532: movs         r0, r0
00004534: ands         r0, r2
00004536: movs         r0, r0
