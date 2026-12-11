000220d0: push.w       {r4, r5, r6, r7, r8, sb, lr}
000220d4: mov          r7, r1
000220d6: sub          sp, #0x14
000220d8: mov          r8, r0
000220da: cbz          r0, #0x220de
000220dc: cbnz         r1, #0x220f6
000220de: ldr          r3, [pc, #0x1c4] ; 0x17e2c
000220e0: movw         r2, #0x12fa
000220e4: ldr          r1, [pc, #0x1c0] ; 0xcbd1
000220e6: movs         r0, #6
000220e8: add          r3, pc
000220ea: stm.w        sp, {r2, r3}
000220ee: ldr          r2, [pc, #0x1bc] ; 0x1431c
000220f0: add          r1, pc
000220f2: add          r2, pc
000220f4: b            #0x221a8
000220f6: ldr          r6, [pc, #0x1b8] ; 0x1aa3e
000220f8: ldr          r5, [pc, #0x1b8] ; 0x1aa3e
000220fa: add          r6, pc
000220fc: ldr          r6, [r6]
000220fe: add          r5, pc
00022100: ldr          r5, [r5]
00022102: ldr          r2, [r6]
00022104: ldr          r3, [r5]
00022106: ubfx         r0, r3, #4, #2
0002210a: cmp          r2, r0
0002210c: itet         ls
0002210e: ldrls        r0, [r5]
00022110: ldrhi        r0, [r6]
00022112: ubfxls       r0, r0, #4, #2
00022116: cmp          r0, #1
00022118: ite          ls
0002211a: movls        r0, #0
0002211c: movhi        r0, #1
0002211e: cbz          r0, #0x22142
00022120: ldr          r3, [pc, #0x194] ; 0x17dec
00022122: movw         r2, #0x12ff
00022126: movs         r0, #6
00022128: add          r3, pc
0002212a: stm.w        sp, {r2, r3}
0002212e: ldr          r1, [r1]
00022130: ldr          r2, [pc, #0x188] ; 0x142ed
00022132: str          r1, [sp, #8]
00022134: ldr          r4, [r7, #8]
00022136: ldr          r1, [pc, #0x188] ; 0xcb87
00022138: str          r4, [sp, #0xc]
0002213a: add          r1, pc
0002213c: add          r2, pc
0002213e: blx          #0x4f08
00022142: ldr.w        r4, [r8, #0x3c]
00022146: cbnz         r4, #0x22164
00022148: ldr          r3, [pc, #0x178] ; 0x17dc2
0002214a: movw         r2, #0x1303
0002214e: ldr          r1, [pc, #0x178] ; 0xcb67
00022150: movs         r0, #6
00022152: add          r3, pc
00022154: stm.w        sp, {r2, r3}
00022158: ldr          r2, [pc, #0x170] ; 0x14302
0002215a: add          r1, pc
0002215c: add          r2, pc
0002215e: blx          #0x4f08
00022162: b            #0x2229a
00022164: ldr          r2, [r7, #4]
00022166: ldr          r3, [r4]
00022168: eors         r3, r2
0002216a: lsrs         r0, r3, #0x10
0002216c: lsls         r1, r0, #0x10
0002216e: cbz          r1, #0x221b0
00022170: ldr          r0, [r6]
00022172: ldr          r1, [r5]
00022174: ubfx         r2, r1, #4, #2
00022178: cmp          r0, r2
0002217a: itet         ls
0002217c: ldrls        r4, [r5]
0002217e: ldrhi        r4, [r6]
00022180: ubfxls       r4, r4, #4, #2
00022184: cmp          r4, #1
00022186: ite          ls
00022188: movls        r4, #0
0002218a: movhi        r4, #1
0002218c: cmp          r4, #0
0002218e: beq.w        #0x2229a
00022192: ldr          r3, [pc, #0x13c] ; 0x17d78
00022194: movw         r2, #0x1309
00022198: ldr          r1, [pc, #0x138] ; 0xcb1d
0002219a: movs         r0, #6
0002219c: add          r3, pc
0002219e: stm.w        sp, {r2, r3}
000221a2: ldr          r2, [pc, #0x134] ; 0x142d6
000221a4: add          r1, pc
000221a6: add          r2, pc
000221a8: blx          #0x4f08
000221ac: movs         r0, #0
000221ae: b            #0x2229c
000221b0: ldr          r4, [r7, #8]
000221b2: cbz          r4, #0x221e0
000221b4: cmp          r4, #1
000221b6: bne          #0x2225c
000221b8: ldr.w        sb, [r7]
000221bc: cmp.w        sb, #1
000221c0: beq          #0x221d4
000221c2: cmp.w        sb, #2
000221c6: bne          #0x22262
000221c8: mov          r0, r8
000221ca: add.w        r1, r7, #0xc
000221ce: bl           #0x200d8
000221d2: b            #0x22262
000221d4: mov          r0, r8
000221d6: add.w        r1, r7, #0xc
000221da: bl           #0x1f630
000221de: b            #0x22260
000221e0: ldr          r4, [r6]
000221e2: ldr          r2, [r5]
000221e4: ubfx         r3, r2, #4, #2
000221e8: cmp          r4, r3
000221ea: itet         ls
000221ec: ldrls        r3, [r5]
000221ee: ldrhi        r3, [r6]
000221f0: ubfxls       r3, r3, #4, #2
000221f4: cmp          r3, #1
000221f6: ite          ls
000221f8: movls        r3, #0
000221fa: movhi        r3, #1
000221fc: cbz          r3, #0x22218
000221fe: ldr          r3, [pc, #0xdc] ; 0x17d0c
00022200: movw         r2, #0x1325
00022204: ldr          r1, [pc, #0xd8] ; 0xcab1
00022206: movs         r0, #6
00022208: add          r3, pc
0002220a: stm.w        sp, {r2, r3}
0002220e: ldr          r2, [pc, #0xd4] ; 0x1428d
00022210: add          r1, pc
00022212: add          r2, pc
00022214: blx          #0x4f08
00022218: ldr.w        r0, [r8, #0x38]
0002221c: mov          r1, r7
0002221e: ldr          r4, [r0, #0x40]
00022220: blx          r4
00022222: ldr          r7, [r6]
00022224: ldr          r0, [r5]
00022226: ubfx         r1, r0, #4, #2
0002222a: cmp          r7, r1
0002222c: itet         ls
0002222e: ldrls        r1, [r5]
00022230: ldrhi        r1, [r6]
00022232: ubfxls       r1, r1, #4, #2
00022236: cmp          r1, #1
00022238: ite          ls
0002223a: movls        r1, #0
0002223c: movhi        r1, #1
0002223e: cbz          r1, #0x22260
00022240: ldr          r3, [pc, #0xa4] ; 0x17cca
00022242: movw         r2, #0x1328
00022246: ldr          r1, [pc, #0xa4] ; 0xca6f
00022248: movs         r0, #6
0002224a: add          r3, pc
0002224c: stm.w        sp, {r2, r3}
00022250: ldr          r2, [pc, #0x9c] ; 0x1426d
00022252: add          r1, pc
00022254: add          r2, pc
00022256: blx          #0x4f08
0002225a: b            #0x22260
0002225c: mov          r4, r1
0002225e: b            #0x22262
00022260: movs         r4, #1
00022262: ldr          r2, [r6]
00022264: ldr          r3, [r5]
00022266: ubfx         r7, r3, #4, #2
0002226a: cmp          r2, r7
0002226c: itet         ls
0002226e: ldrls        r7, [r5]
00022270: ldrhi        r7, [r6]
00022272: ubfxls       r7, r7, #4, #2
00022276: cmp          r7, #1
00022278: ite          ls
0002227a: movls        r7, #0
0002227c: movhi        r7, #1
0002227e: cbz          r7, #0x2229a
00022280: ldr          r3, [pc, #0x70] ; 0x17c8a
00022282: movw         r2, #0x1331
00022286: ldr          r1, [pc, #0x70] ; 0xca2f
00022288: movs         r0, #6
0002228a: add          r3, pc
0002228c: stm.w        sp, {r2, r3, r4}
00022290: ldr          r2, [pc, #0x68] ; 0x14247
00022292: add          r1, pc
00022294: add          r2, pc
00022296: blx          #0x4f08
0002229a: mov          r0, r4
0002229c: add          sp, #0x14
0002229e: pop.w        {r4, r5, r6, r7, r8, sb, pc}
000222a2: nop          
000222a4: ldrb         r4, [r5, #0x18]
000222a6: movs         r1, r0
000222a8: ldm          r3!, {r0, r4, r6, r7}
000222aa: movs         r0, r0
000222ac: orrs         r4, r3
000222ae: movs         r1, r0
000222b0: add          r2, sp, #0xf8
000222b2: movs         r1, r0
000222b4: add          r2, sp, #0xf8
000222b6: movs         r1, r0
000222b8: ldrb         r4, [r5, #0x17]
000222ba: movs         r1, r0
000222bc: cmn          r5, r5
000222be: movs         r1, r0
000222c0: ldm          r3!, {r0, r1, r2, r7}
000222c2: movs         r0, r0
000222c4: ldrb         r2, [r0, #0x17]
000222c6: movs         r1, r0
000222c8: ldm          r3!, {r0, r1, r2, r5, r6}
000222ca: movs         r0, r0
000222cc: orrs         r2, r0
000222ce: movs         r1, r0
000222d0: ldrb         r0, [r7, #0x15]
000222d2: movs         r1, r0
000222d4: ldm          r3, {r0, r2, r3, r4}
000222d6: movs         r0, r0
000222d8: cmn          r6, r2
000222da: movs         r1, r0
000222dc: ldrb         r4, [r1, #0x14]
000222de: movs         r1, r0
000222e0: ldm          r2!, {r0, r4, r5, r7}
000222e2: movs         r0, r0
000222e4: cmp          r5, r1
000222e6: movs         r1, r0
000222e8: ldrb         r2, [r1, #0x13]
000222ea: movs         r1, r0
000222ec: ldm          r2, {r0, r1, r2, r3, r5, r6}
000222ee: movs         r0, r0
000222f0: rsbs         r5, r5, #0
000222f2: movs         r1, r0
000222f4: ldrb         r2, [r1, #0x12]
000222f6: movs         r1, r0
000222f8: ldm          r2, {r0, r1, r2, r3, r5}
000222fa: movs         r0, r0
000222fc: rsbs         r7, r0, #0
000222fe: movs         r1, r0
