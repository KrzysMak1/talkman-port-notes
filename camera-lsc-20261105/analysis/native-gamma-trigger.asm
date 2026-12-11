00002f28: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00002f2c: sub.w        sp, sp, #0x618
00002f30: sub          sp, #4
00002f32: mov          r4, r0
00002f34: ldr.w        r0, [pc, #0x490] ; 0x4fb0
00002f38: mov          r7, r2
00002f3a: mov          r6, r1
00002f3c: add          r0, pc
00002f3e: cmp          r4, #0
00002f40: ldr          r0, [r0]
00002f42: ldr          r0, [r0]
00002f44: str.w        r0, [sp, #0x618]
00002f48: beq          #0x2fd4
00002f4a: cmp          r6, #0
00002f4c: beq          #0x2fd4
00002f4e: cmp          r7, #0
00002f50: beq          #0x2fd4
00002f52: ldr          r0, [r4, #0x20]
00002f54: cmp          r0, #0
00002f56: beq          #0x2ff8
00002f58: ldr          r0, [r7, #0x14]
00002f5a: cmp          r0, #0
00002f5c: beq          #0x3012
00002f5e: ldr          r5, [r0, #4]
00002f60: cmp          r5, #0
00002f62: beq          #0x302c
00002f64: add.w        r8, r6, #0x10
00002f68: mov          r0, r8
00002f6a: blx          #0x12e4
00002f6e: movw         r0, #0x312c
00002f72: ldr.w        sb, [r6, r0]
00002f76: cmp.w        sb, #0
00002f7a: beq          #0x3050
00002f7c: ldr          r0, [r6, #0x50]
00002f7e: cmp          r0, #0
00002f80: beq          #0x3074
00002f82: movw         r0, #0x311c
00002f86: ldrb         r1, [r6, r0]
00002f88: cmp          r1, #0
00002f8a: beq.w        #0x309a
00002f8e: ldr          r1, [r6, #0x4c]
00002f90: cmp          r1, #0
00002f92: bne.w        #0x309a
00002f96: adds         r1, r6, r0
00002f98: movs         r0, #0
00002f9a: strb         r0, [r1]
00002f9c: movw         r1, #0x3114
00002fa0: ldr          r1, [r6, r1]
00002fa2: cmp          r1, #0
00002fa4: beq          #0x307e
00002fa6: movs         r0, #1
00002fa8: str          r0, [r6, #0x5c]
00002faa: ldrb.w       r0, [r6, #0x10d]
00002fae: cmp          r0, #0
00002fb0: beq          #0x309a
00002fb2: ldr.w        r1, [pc, #0x424] ; 0x1ff6
00002fb6: movw         r0, #0x79f
00002fba: ldr.w        r2, [pc, #0x420] ; 0x2594
00002fbe: ldr.w        r3, [pc, #0x420] ; 0x2553
00002fc2: add          r1, pc
00002fc4: add          r2, pc
00002fc6: str          r0, [sp]
00002fc8: add          r3, pc
00002fca: movs         r0, #6
00002fcc: blx          #0x11c4
00002fd0: movs         r7, #1
00002fd2: b            #0x3118
00002fd4: ldr.w        r1, [pc, #0x3f4] ; 0x1fd4
00002fd8: movw         r0, #0x766
00002fdc: ldr.w        r2, [pc, #0x3f0] ; 0x20fa
00002fe0: ldr.w        r3, [pc, #0x3f0] ; 0x252f
00002fe4: add          r1, pc
00002fe6: add          r2, pc
00002fe8: stm.w        sp, {r0, r4, r6, r7}
00002fec: add          r3, pc
00002fee: movs         r0, #6
00002ff0: blx          #0x11c4
00002ff4: movs         r7, #0
00002ff6: b            #0x3392
00002ff8: ldr.w        r1, [pc, #0x444] ; 0x1fae
00002ffc: movs         r7, #0
00002ffe: ldr.w        r2, [pc, #0x444] ; 0x2526
00003002: movw         r0, #0x76c
00003006: ldr.w        r3, [pc, #0x440] ; 0x250d
0000300a: add          r1, pc
0000300c: add          r2, pc
0000300e: add          r3, pc
00003010: b            #0x3044
00003012: ldr.w        r1, [pc, #0x420] ; 0x1f94
00003016: movs         r7, #0
00003018: ldr.w        r2, [pc, #0x41c] ; 0x245a
0000301c: movw         r0, #0x773
00003020: ldr.w        r3, [pc, #0x418] ; 0x24f3
00003024: add          r1, pc
00003026: add          r2, pc
00003028: add          r3, pc
0000302a: b            #0x3044
0000302c: ldr.w        r1, [pc, #0x3f8] ; 0x1f7a
00003030: movs         r7, #0
00003032: ldr.w        r2, [pc, #0x3f8] ; 0x2460
00003036: movw         r0, #0x779
0000303a: ldr.w        r3, [pc, #0x3f4] ; 0x24d9
0000303e: add          r1, pc
00003040: add          r2, pc
00003042: add          r3, pc
00003044: strd         r0, r7, [sp]
00003048: movs         r0, #6
0000304a: blx          #0x11c4
0000304e: b            #0x3392
00003050: ldr.w        r1, [pc, #0x3c8] ; 0x1f56
00003054: movs         r7, #0
00003056: ldr.w        r2, [pc, #0x3c8] ; 0x2325
0000305a: movw         r0, #0x781
0000305e: ldr.w        r3, [pc, #0x3c4] ; 0x24b1
00003062: add          r1, pc
00003064: add          r2, pc
00003066: strd         r0, r7, [sp]
0000306a: add          r3, pc
0000306c: movs         r0, #6
0000306e: blx          #0x11c4
00003072: b            #0x338c
00003074: mov          r0, r8
00003076: blx          #0x1308
0000307a: movs         r7, #1
0000307c: b            #0x3392
0000307e: str          r0, [r6, #0x5c]
00003080: ldrb.w       r0, [r6, #0x10d]
00003084: cbz          r0, #0x309a
00003086: mov          r0, r4
00003088: mov          r1, r6
0000308a: mov          r2, r7
0000308c: blx          #0x13d4
00003090: mov          r7, r0
00003092: movs         r0, #0
00003094: strb.w       r0, [r6, #0x10d]
00003098: b            #0x3118
0000309a: movs         r0, #0
0000309c: str          r0, [r6, #0x4c]
0000309e: movw         r0, #0x3ec8
000030a2: ldrh.w       r0, [sb, r0]
000030a6: tst.w        r0, #0xff
000030aa: beq.w        #0x32dc
000030ae: lsrs         r0, r0, #8
000030b0: cmp          r0, #2
000030b2: bhi.w        #0x332a
000030b6: add.w        sl, sb, #0x2080
000030ba: addw         r7, sb, #0x39a
000030be: adds         r0, #1
000030c0: movw         r1, #0x3ec9
000030c4: strb.w       r0, [sb, r1]
000030c8: mov          r0, sl
000030ca: mov          r1, r7
000030cc: mov.w        r2, #0x200
000030d0: blx          #0x135c
000030d4: add.w        r0, sb, #0x2280
000030d8: mov          r1, r7
000030da: mov.w        r2, #0x200
000030de: blx          #0x135c
000030e2: add.w        r0, sb, #0x2480
000030e6: mov          r1, r7
000030e8: mov.w        r2, #0x200
000030ec: blx          #0x135c
000030f0: addw         r0, sb, #0x87c
000030f4: mov          r1, sl
000030f6: bl           #0x23e4
000030fa: mov          r0, r6
000030fc: mov          r1, sb
000030fe: bl           #0x2d90
00003102: cmp          r0, #0
00003104: beq.w        #0x335a
00003108: mov          r0, r6
0000310a: mov          r1, r5
0000310c: blx          #0x13b0
00003110: mov          r7, r0
00003112: cmp          r7, #0
00003114: beq.w        #0x336e
00003118: ldr          r0, [r5, #8]
0000311a: cbz          r0, #0x3186
0000311c: ldr          r1, [r0]
0000311e: cmp          r1, #1
00003120: bne          #0x3186
00003122: movw         sl, #0xc074
00003126: ldr.w        r1, [sb, #0x2d8]
0000312a: str.w        r1, [r0, sl]
0000312e: movw         r0, #0x3024
00003132: mov.w        r1, #0xc00
00003136: ldr          r4, [r5, #8]
00003138: mov.w        r2, #0x400
0000313c: str          r1, [r4, r0]
0000313e: movw         r0, #0x3028
00003142: add          r0, r4
00003144: add.w        r1, sb, #0x1480
00003148: blx          #0x1350
0000314c: movw         r0, #0x3428
00003150: add.w        r1, sb, #0x1880
00003154: add          r0, r4
00003156: mov.w        r2, #0x400
0000315a: blx          #0x1350
0000315e: movw         r0, #0x3828
00003162: add.w        r1, sb, #0x1c80
00003166: add          r0, r4
00003168: mov.w        r2, #0x400
0000316c: blx          #0x1350
00003170: ldr          r0, [r5, #8]
00003172: movw         r2, #0xc078
00003176: ldr.w        r1, [sb, #0x2d8]
0000317a: str.w        r1, [r0, sl]
0000317e: ldr          r0, [r5, #8]
00003180: ldr.w        r1, [sb, #0x2d8]
00003184: str          r1, [r0, r2]
00003186: ldr          r0, [r5, #0xc]
00003188: movw         r1, #0x3020
0000318c: mov.w        r2, #0xc00
00003190: mov.w        sl, #0x100
00003194: add.w        r4, sb, #0x880
00003198: str          r2, [r0, r1]
0000319a: movw         r1, #0x3018
0000319e: movs         r2, #4
000031a0: strh         r2, [r0, r1]
000031a2: movw         r1, #0x301a
000031a6: movs         r2, #0xc
000031a8: strh.w       sl, [r0, r1]
000031ac: movw         r1, #0x301c
000031b0: str          r2, [r0, r1]
000031b2: movw         r1, #0x3024
000031b6: add          r0, r1
000031b8: mov          r1, r4
000031ba: mov.w        r2, #0xc00
000031be: blx          #0x1350
000031c2: ldr          r0, [r5, #0x18]
000031c4: cmp          r0, #0
000031c6: beq.w        #0x338c
000031ca: movw         r1, #0x3ea8
000031ce: movw         r2, #0x57d8
000031d2: ldr.w        r1, [sb, r1]
000031d6: movw         sb, #0x67e0
000031da: str          r1, [r0]
000031dc: ldr          r0, [r5, #0x18]
000031de: movw         r1, #0x3114
000031e2: ldr          r1, [r6, r1]
000031e4: movw         fp, #0x77e0
000031e8: vldr         s0, [pc, #0x1f8]
000031ec: str          r1, [r0, r2]
000031ee: movw         r1, #0x57dc
000031f2: movw         ip, #0x77e4
000031f6: ldr          r0, [r5, #0x18]
000031f8: movw         lr, #0x885c
000031fc: vldr         s2, [pc, #0x1e8]
00003200: movw         r6, #0x8860
00003204: str.w        r8, [sp, #0x14]
00003208: str.w        sl, [r0, r1]
0000320c: movs         r0, #0
0000320e: movw         sl, #0x67e4
00003212: movs         r1, #0
00003214: vmov         s4, r1
00003218: movw         r3, #0x57e0
0000321c: adds         r1, #1
0000321e: vcvt.f32.s32 s4, s4
00003222: ldr.w        r8, [r5, #0x18]
00003226: add.w        r2, r8, r0
0000322a: add          r2, r3
0000322c: movw         r3, #0x57e4
00003230: vdiv.f32     s4, s4, s0
00003234: vstr         s4, [r2]
00003238: ldr.w        r2, [r4, #0x400]
0000323c: bfc          r2, #0xc, #0x14
00003240: vmov         s6, r2
00003244: vcvt.f32.s32 s6, s6
00003248: ldr          r2, [r5, #0x18]
0000324a: add          r2, r0
0000324c: add          r2, r3
0000324e: vdiv.f32     s6, s6, s2
00003252: vstr         s6, [r2]
00003256: ldr          r2, [r5, #0x18]
00003258: add          r2, r0
0000325a: add          r2, sb
0000325c: vstr         s4, [r2]
00003260: ldr.w        r2, [r4, #0x800]
00003264: bfc          r2, #0xc, #0x14
00003268: vmov         s6, r2
0000326c: vcvt.f32.s32 s6, s6
00003270: ldr          r2, [r5, #0x18]
00003272: add          r2, r0
00003274: add          r2, sl
00003276: vdiv.f32     s6, s6, s2
0000327a: vstr         s6, [r2]
0000327e: ldr          r2, [r5, #0x18]
00003280: add          r2, r0
00003282: add          r2, fp
00003284: vstr         s4, [r2]
00003288: ldr          r2, [r4]
0000328a: bfc          r2, #0xc, #0x14
0000328e: vmov         s6, r2
00003292: vcvt.f32.s32 s6, s6
00003296: ldr          r2, [r5, #0x18]
00003298: add          r2, r0
0000329a: add          r2, ip
0000329c: vdiv.f32     s6, s6, s2
000032a0: vstr         s6, [r2]
000032a4: ldr          r2, [r5, #0x18]
000032a6: add          r2, r0
000032a8: add          r2, lr
000032aa: vstr         s4, [r2]
000032ae: ldr.w        r2, [r4, #0x400]
000032b2: adds         r4, #4
000032b4: bfc          r2, #0xc, #0x14
000032b8: vmov         s4, r2
000032bc: vcvt.f32.s32 s4, s4
000032c0: ldr          r2, [r5, #0x18]
000032c2: add          r2, r0
000032c4: adds         r0, #8
000032c6: add          r2, r6
000032c8: cmp.w        r0, #0x800
000032cc: vdiv.f32     s4, s4, s2
000032d0: vstr         s4, [r2]
000032d4: bne          #0x3214
000032d6: ldr.w        r8, [sp, #0x14]
000032da: b            #0x338c
000032dc: movw         r0, #0x3ec4
000032e0: ldr.w        r0, [sb, r0]
000032e4: cbz          r0, #0x332e
000032e6: ldr          r3, [r0]
000032e8: cbz          r3, #0x332e
000032ea: mov          r0, sb
000032ec: mov          r1, r6
000032ee: movs         r2, #0
000032f0: blx          r3
000032f2: cbz          r0, #0x3348
000032f4: ldr.w        r0, [sb, #0x878]
000032f8: cbz          r0, #0x3306
000032fa: ldr.w        r0, [sb, #0x82c]
000032fe: movw         r1, #0x3eb0
00003302: str.w        r0, [sb, r1]
00003306: movw         r0, #0x3ea8
0000330a: ldr.w        r0, [sb, r0]
0000330e: cmp          r0, #0
00003310: bne.w        #0x30fa
00003314: movw         r0, #0x3e94
00003318: ldr.w        r0, [sb, r0]
0000331c: cmp          r0, #5
0000331e: bne          #0x33b2
00003320: addw         r0, sb, #0x87c
00003324: add.w        r1, sb, #0x2080
00003328: b            #0x30f6
0000332a: movs         r7, #1
0000332c: b            #0x338c
0000332e: ldr          r1, [pc, #0xd4] ; 0x1c80
00003330: mov.w        r7, #0x7b8
00003334: ldr          r2, [pc, #0xd0] ; 0x1e9b
00003336: ldr          r3, [pc, #0xd4] ; 0x21db
00003338: add          r1, pc
0000333a: add          r2, pc
0000333c: strd         r7, r0, [sp]
00003340: add          r3, pc
00003342: movs         r0, #6
00003344: blx          #0x11c4
00003348: ldr          r1, [pc, #0xc4] ; 0x1c66
0000334a: movw         r0, #0x7bc
0000334e: ldr          r2, [pc, #0xc4] ; 0x1ce2
00003350: ldr          r3, [pc, #0xc4] ; 0x21c5
00003352: add          r1, pc
00003354: add          r2, pc
00003356: add          r3, pc
00003358: b            #0x336a
0000335a: ldr          r1, [pc, #0x9c] ; 0x1c54
0000335c: mov.w        r0, #0x810
00003360: ldr          r2, [pc, #0x98] ; 0x2153
00003362: ldr          r3, [pc, #0x9c] ; 0x21b3
00003364: add          r1, pc
00003366: add          r2, pc
00003368: add          r3, pc
0000336a: str          r0, [sp]
0000336c: b            #0x3384
0000336e: ldr          r0, [r4, #0x10]
00003370: movw         r7, #0x81a
00003374: ldr          r1, [pc, #0x74] ; 0x1c3e
00003376: ldr          r2, [pc, #0x78] ; 0x215f
00003378: ldr          r3, [pc, #0x78] ; 0x2199
0000337a: add          r1, pc
0000337c: add          r2, pc
0000337e: strd         r7, r0, [sp]
00003382: add          r3, pc
00003384: movs         r0, #6
00003386: blx          #0x11c4
0000338a: movs         r7, #0
0000338c: mov          r0, r8
0000338e: blx          #0x1308
00003392: ldr          r0, [pc, #0xb8] ; 0x4b54
00003394: ldr.w        r1, [sp, #0x618]
00003398: add          r0, pc
0000339a: ldr          r0, [r0]
0000339c: ldr          r0, [r0]
0000339e: subs         r0, r0, r1
000033a0: itttt        eq
000033a2: moveq        r0, r7
000033a4: addeq.w      sp, sp, #0x618
000033a8: addeq        sp, #4
000033aa: popeq.w      {r4, r5, r6, r7, r8, sb, sl, fp, pc}
000033ae: blx          #0x1344
000033b2: add          r7, sp, #0x18
000033b4: add.w        r1, sb, #0x2080
000033b8: mov          r2, r7
000033ba: bl           #0x27e8
000033be: addw         r0, sb, #0x87c
000033c2: mov          r1, r7
000033c4: b            #0x30f6
000033c6: nop          
000033c8: ldr          r7, [pc, #0x2c0] ; 0xed2db580
000033ca: movs         r0, r0
000033cc: subs         r4, r2, #7
000033ce: movs         r0, r0
000033d0: movs         r0, #0xfa
000033d2: movs         r0, r0
000033d4: movs         r5, #0x2f
000033d6: movs         r0, r0
000033d8: subs         r6, r6, #7
000033da: movs         r0, r0
000033dc: movs         r5, #0x94
000033de: movs         r0, r0
000033e0: movs         r5, #0x53
000033e2: movs         r0, r0
000033e4: movs         r0, r0
000033e6: muls         r7, r7, r7
000033e8: and          r5, r0, #0xff000000
000033ec: adds         r6, r7, #0
000033ee: movs         r0, r0
000033f0: movs         r1, #0x5f
000033f2: movs         r0, r0
000033f4: movs         r1, #0x99
000033f6: movs         r0, r0
000033f8: adds         r4, r2, #1
000033fa: movs         r0, r0
000033fc: movs         r1, #0x53
000033fe: movs         r0, r0
00003400: movs         r1, #0xb3
00003402: movs         r0, r0
00003404: adds         r0, r0, #2
00003406: movs         r0, r0
00003408: subs         r3, r3, #2
0000340a: movs         r0, r0
0000340c: movs         r1, #0xdb
0000340e: movs         r0, r0
00003410: adds         r6, r4, #1
00003412: movs         r0, r0
00003414: adds         r2, r4, #3
00003416: movs         r0, r0
00003418: movs         r1, #0xc5
0000341a: movs         r0, r0
0000341c: subs         r6, r2, #5
0000341e: movs         r0, r0
00003420: movs         r3, #0x25
00003422: movs         r0, r0
00003424: movs         r4, #0xb1
00003426: movs         r0, r0
00003428: subs         r2, r7, #5
0000342a: movs         r0, r0
0000342c: movs         r4, #0x60
0000342e: movs         r0, r0
00003430: movs         r4, #0xd9
00003432: movs         r0, r0
00003434: subs         r4, r2, #6
00003436: movs         r0, r0
00003438: movs         r4, #0x5a
0000343a: movs         r0, r0
0000343c: movs         r4, #0xf3
0000343e: movs         r0, r0
00003440: subs         r6, r5, #6
00003442: movs         r0, r0
00003444: movs         r5, #0x26
00003446: movs         r0, r0
00003448: movs         r5, #0xd
0000344a: movs         r0, r0
0000344c: ldr          r3, [pc, #0x150] ; 0x4810eeb4
0000344e: movs         r0, r0
