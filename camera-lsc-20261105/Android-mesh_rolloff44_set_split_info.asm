000028dc: push         {r4, r5, r6, lr}
000028de: sub          sp, #0x10
000028e0: mov          r5, r0
000028e2: cbz          r5, #0x2920
000028e4: cbz          r1, #0x2920
000028e6: add.w        r4, r5, #0x10
000028ea: ldr          r6, [r1, #4]
000028ec: mov          r0, r4
000028ee: blx          #0x1794
000028f2: movw         r0, #0x312c
000028f6: ldr          r0, [r5, r0]
000028f8: cbz          r0, #0x2942
000028fa: movw         r1, #0xc4c4
000028fe: vld1.32      {d16, d17}, [r6]!
00002902: add          r1, r0
00002904: vst1.32      {d16, d17}, [r1]
00002908: movw         r1, #0xc4d4
0000290c: add          r0, r1
0000290e: vldr         d16, [r6]
00002912: vstr         d16, [r0]
00002916: mov          r0, r4
00002918: blx          #0x17a0
0000291c: movs         r5, #1
0000291e: b            #0x2964
00002920: ldr          r4, [pc, #0x48]
00002922: movw         r0, #0x67e
00002926: ldr          r2, [pc, #0x48]
00002928: ldr          r3, [pc, #0x48]
0000292a: add          r4, pc
0000292c: add          r2, pc
0000292e: strd         r0, r5, [sp]
00002932: add          r3, pc
00002934: str          r1, [sp, #8]
00002936: movs         r0, #6
00002938: mov          r1, r4
0000293a: blx          #0x1614
0000293e: movs         r5, #0
00002940: b            #0x2964
00002942: ldr          r1, [pc, #0x34]
00002944: movs         r5, #0
00002946: ldr          r2, [pc, #0x34]
00002948: movw         r0, #0x689
0000294c: ldr          r3, [pc, #0x30]
0000294e: add          r1, pc
00002950: add          r2, pc
00002952: strd         r0, r5, [sp]
00002956: add          r3, pc
00002958: movs         r0, #6
0000295a: blx          #0x1614
0000295e: mov          r0, r4
00002960: blx          #0x17a0
00002964: mov          r0, r5
00002966: add          sp, #0x10
00002968: pop          {r4, r5, r6, pc}
0000296a: nop          
0000296c: strb         r6, [r5, r2]
0000296e: movs         r0, r0
00002970: strb         r6, [r3, r6]
00002972: movs         r0, r0
00002974: ldrh         r7, [r4, r2]
00002976: movs         r0, r0
00002978: strb         r2, [r1, r2]
0000297a: movs         r0, r0
0000297c: ldr          r4, [r2, r6]
0000297e: movs         r0, r0
00002980: ldrh         r3, [r0, r2]
00002982: movs         r0, r0
