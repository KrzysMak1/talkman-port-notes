000052b0: push         {r7, lr}
000052b2: sub          sp, #0x10
000052b4: cbz          r0, #0x52d2
000052b6: cbz          r1, #0x52d2
000052b8: ldr          r1, [r1, #0x14]
000052ba: cbz          r1, #0x52f0
000052bc: ldr          r1, [r1, #4]
000052be: cbz          r1, #0x5302
000052c0: ldr          r1, [r1]
000052c2: movw         r2, #0x3128
000052c6: cmp          r1, #1
000052c8: it           ne
000052ca: movne        r1, #0
000052cc: str          r1, [r0, r2]
000052ce: movs         r0, #1
000052d0: b            #0x531c
000052d2: ldr.w        ip, [pc, #0x4c]
000052d6: movw         lr, #0xda7
000052da: ldr          r2, [pc, #0x48]
000052dc: ldr          r3, [pc, #0x48]
000052de: add          ip, pc
000052e0: strd         lr, r0, [sp]
000052e4: add          r2, pc
000052e6: str          r1, [sp, #8]
000052e8: add          r3, pc
000052ea: movs         r0, #6
000052ec: mov          r1, ip
000052ee: b            #0x5316
000052f0: ldr          r1, [pc, #0x44]
000052f2: movw         r0, #0xdac
000052f6: ldr          r2, [pc, #0x44]
000052f8: ldr          r3, [pc, #0x44]
000052fa: add          r1, pc
000052fc: add          r2, pc
000052fe: add          r3, pc
00005300: b            #0x5312
00005302: ldr          r1, [pc, #0x28]
00005304: movw         r0, #0xdad
00005308: ldr          r2, [pc, #0x24]
0000530a: ldr          r3, [pc, #0x28]
0000530c: add          r1, pc
0000530e: add          r2, pc
00005310: add          r3, pc
00005312: str          r0, [sp]
00005314: movs         r0, #6
00005316: blx          #0x1614
0000531a: movs         r0, #0
0000531c: add          sp, #0x10
0000531e: pop          {r7, pc}
00005320: cmp          r2, #0xfa
00005322: movs         r0, r0
00005324: adds         r3, #0xc1
00005326: movs         r0, r0
00005328: adds         r4, #0x7d
0000532a: movs         r0, r0
0000532c: cmp          r2, #0xcc
0000532e: movs         r0, r0
00005330: adds         r4, #0x73
00005332: movs         r0, r0
00005334: adds         r4, #0x55
00005336: movs         r0, r0
00005338: cmp          r2, #0xde
0000533a: movs         r0, r0
0000533c: adds         r4, #0x85
0000533e: movs         r0, r0
00005340: adds         r4, #0x67
00005342: movs         r0, r0
