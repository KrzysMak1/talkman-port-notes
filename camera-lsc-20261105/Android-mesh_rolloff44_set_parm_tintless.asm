000050a4: push         {r4, r5, r7, lr}
000050a6: sub          sp, #0x10
000050a8: mov          r4, r0
000050aa: cbz          r4, #0x510e
000050ac: cbz          r1, #0x510e
000050ae: ldr          r0, [r1]
000050b0: cmp          r0, #0x59
000050b2: bne          #0x512c
000050b4: ldr          r5, [r1, #4]
000050b6: cmp          r5, #0
000050b8: beq          #0x5146
000050ba: ldr          r1, [pc, #0xe4]
000050bc: movw         r0, #0xd7f
000050c0: ldr          r2, [pc, #0xe0]
000050c2: ldr.w        ip, [r5]
000050c6: add          r1, pc
000050c8: ldr          r3, [pc, #0xdc]
000050ca: add          r2, pc
000050cc: add          r3, pc
000050ce: strd         r0, ip, [sp]
000050d2: movs         r0, #6
000050d4: blx          #0x1614
000050d8: ldr          r0, [r5]
000050da: cmp          r0, #0
000050dc: mov          r1, r0
000050de: it           ne
000050e0: movne        r1, #1
000050e2: str          r1, [r4, #0x68]
000050e4: movw         r1, #0x312c
000050e8: ldr          r1, [r4, r1]
000050ea: cbz          r1, #0x5166
000050ec: cmp          r0, #0
000050ee: beq          #0x5184
000050f0: mov          r0, r4
000050f2: bl           #0x51d0
000050f6: mov          r4, r0
000050f8: cbnz         r4, #0x5160
000050fa: ldr          r1, [pc, #0xb0]
000050fc: movs         r4, #0
000050fe: ldr          r2, [pc, #0xb0]
00005100: movw         r0, #0xd8f
00005104: ldr          r3, [pc, #0xac]
00005106: add          r1, pc
00005108: add          r2, pc
0000510a: add          r3, pc
0000510c: b            #0x5178
0000510e: ldr.w        ip, [pc, #0x78]
00005112: movw         r0, #0xd69
00005116: ldr          r2, [pc, #0x74]
00005118: ldr          r3, [pc, #0x74]
0000511a: add          ip, pc
0000511c: strd         r0, r4, [sp]
00005120: add          r2, pc
00005122: str          r1, [sp, #8]
00005124: add          r3, pc
00005126: movs         r0, #6
00005128: mov          r1, ip
0000512a: b            #0x515a
0000512c: ldr          r1, [pc, #0x64]
0000512e: movw         r4, #0xd75
00005132: ldr          r2, [pc, #0x64]
00005134: movs         r5, #0x59
00005136: ldr          r3, [pc, #0x64]
00005138: add          r1, pc
0000513a: strd         r4, r0, [sp]
0000513e: add          r2, pc
00005140: add          r3, pc
00005142: str          r5, [sp, #8]
00005144: b            #0x5158
00005146: ldr          r1, [pc, #0x7c]
00005148: movw         r0, #0xd7b
0000514c: ldr          r2, [pc, #0x78]
0000514e: ldr          r3, [pc, #0x7c]
00005150: add          r1, pc
00005152: add          r2, pc
00005154: str          r0, [sp]
00005156: add          r3, pc
00005158: movs         r0, #6
0000515a: blx          #0x1614
0000515e: movs         r4, #0
00005160: mov          r0, r4
00005162: add          sp, #0x10
00005164: pop          {r4, r5, r7, pc}
00005166: ldr          r1, [pc, #0x50]
00005168: movs         r4, #0
0000516a: ldr          r2, [pc, #0x50]
0000516c: movw         r0, #0xd88
00005170: ldr          r3, [pc, #0x4c]
00005172: add          r1, pc
00005174: add          r2, pc
00005176: add          r3, pc
00005178: strd         r0, r4, [sp]
0000517c: movs         r0, #6
0000517e: blx          #0x1614
00005182: b            #0x5160
00005184: movs         r4, #1
00005186: b            #0x5160
00005188: cmp          r4, #0xbe
0000518a: movs         r0, r0
0000518c: adds         r5, #0x85
0000518e: movs         r0, r0
00005190: adds         r5, #0xaa
00005192: movs         r0, r0
00005194: cmp          r4, #0xa0
00005196: movs         r0, r0
00005198: adds         r5, #0xb1
0000519a: movs         r0, r0
0000519c: adds         r5, #0x8e
0000519e: movs         r0, r0
000051a0: cmp          r5, #0x12
000051a2: movs         r0, r0
000051a4: adds         r6, #0x82
000051a6: movs         r0, r0
000051a8: adds         r6, #2
000051aa: movs         r0, r0
000051ac: cmp          r4, #0xd2
000051ae: movs         r0, r0
000051b0: adds         r4, #0xde
000051b2: movs         r0, r0
000051b4: adds         r5, #0xc4
000051b6: movs         r0, r0
000051b8: cmp          r4, #0x66
000051ba: movs         r0, r0
000051bc: adds         r1, #0x70
000051be: movs         r0, r0
000051c0: adds         r5, #0x58
000051c2: movs         r0, r0
000051c4: cmp          r4, #0x88
000051c6: movs         r0, r0
000051c8: adds         r5, #0xd1
000051ca: movs         r0, r0
000051cc: adds         r5, #0x78
000051ce: movs         r0, r0
