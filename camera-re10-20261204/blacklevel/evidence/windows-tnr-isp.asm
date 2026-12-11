==== func 00410870 len 1870
00410870: push.w     {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00410874: add.w      fp, sp, #0x1c
00410878: bl         #0x4018dc
0041087c: sub.w      sp, sp, #0x3e8
00410880: mov        r6, r1
00410882: movs       r3, #0
00410884: movs       r4, #0
00410886: str        r3, [sp, #0x20]
00410888: strd       r3, r3, [sp, #0x10]
0041088c: strd       r4, r3, [sp, #0x30]
00410890: str        r3, [sp, #0x18]
00410892: str        r3, [sp, #0x2c]
00410894: strd       r3, r4, [sp, #0x3c]
00410898: cmp        r6, #0
0041089a: mov        r8, r0
0041089c: str        r0, [sp, #0x38]
0041089e: beq.w      #0x410fa6
004108a2: cmp        r0, #0
004108a4: beq.w      #0x410fa6
004108a8: ldr.w      r3, [r1, #0x8e4]
004108ac: add        r0, sp, #0x60
004108ae: movs       r2, #0x54
004108b0: str        r3, [sp, #0x24]
004108b2: ldr.w      r3, [r1, #0x8ec]
004108b6: movs       r1, #0
004108b8: str        r3, [sp, #0x28]
004108ba: bl         #0x401fe0
004108be: add        r0, sp, #0xb8
004108c0: movs       r2, #0x54
004108c2: movs       r1, #0
004108c4: bl         #0x401fe0
004108c8: add        r0, sp, #0x198
004108ca: mov.w      r2, #0x240
004108ce: movs       r1, #0
004108d0: bl         #0x401fe0
004108d4: ldr        r3, [r6, #0x20]
004108d6: ldrh       r2, [r6, #0x18]
004108d8: ldr.w      r1, [pc, #0x7d0] ; =0x42ea64 (6.14523e-39 as float)
004108dc: ldr.w      r0, [pc, #0x7c8] ; =0x43b158 (6.2166e-39 as float)
004108e0: str        r3, [sp]
004108e2: ldrh       r3, [r6, #0x1a]
004108e4: bl         #0x407ec0
004108e8: ldr        r3, [r6, #0x78]
004108ea: ldrh.w     r2, [r6, #0x70]
004108ee: ldr.w      r1, [pc, #0x7b4] ; =0x42ea9c (6.1453e-39 as float)
004108f2: ldr.w      r0, [pc, #0x7ac] ; =0x43b3b8 (6.21745e-39 as float)
004108f6: str        r3, [sp]
004108f8: ldrh.w     r3, [r6, #0x72]
004108fc: bl         #0x407ec0
00410900: add        r1, sp, #0x198
00410902: mov        r0, r6
00410904: bl         #0x413ecc
00410908: ldr.w      r3, [r6, #0x8e4]
0041090c: mov        r5, r0
0041090e: ldr.w      sl, [sp, #0x31c]
00410912: ldr.w      sb, [sp, #0x25c]
00410916: ldr        r7, [sp, #0x19c]
00410918: str        r5, [sp, #0x1c]
0041091a: cbz        r3, #0x410958
0041091c: ldr.w      r3, [r6, #0x8ec]
00410920: cbz        r3, #0x410958
00410922: movs       r3, #1
00410924: str        r3, [sp, #0x40]
00410926: add.w      r3, sl, sb
0041092a: add        r3, r7
0041092c: add.w      r3, r3, r3, lsl #1
00410930: lsls       r3, r3, #6
00410932: addw       r2, r3, #0x7b4
00410936: ldr.w      r3, [r6, #0x8e0]
0041093a: cmp        r3, r2
0041093c: blo        #0x41094c
0041093e: ldr.w      r3, [r6, #0x8e8]
00410942: cmp        r3, #0xa0
00410944: bne        #0x41094c
00410946: movs       r3, #1
00410948: str        r3, [sp, #0x30]
0041094a: b          #0x410958
0041094c: ldr.w      r1, [pc, #0x74c] ; =0x42ead4 (6.14538e-39 as float)
00410950: ldr.w      r0, [pc, #0x744] ; =0x43b058 (6.21624e-39 as float)
00410954: bl         #0x407ec0
00410958: movs       r2, #2
0041095a: movs       r1, #1
0041095c: cmp        r5, #0
0041095e: bne.w      #0x410b90
00410962: add.w      r3, sl, sb
00410966: add        r4, sp, #0x3d8
00410968: adds       r5, r3, r7
0041096a: add.w      r3, sb, r7
0041096e: mov.w      r8, #0
00410972: add.w      r8, r8, #1
00410976: movs       r0, #2
00410978: cmp.w      r8, #1
0041097c: strb       r2, [r4]
0041097e: beq        #0x41099e
00410980: cmp        r8, r0
00410982: beq        #0x41098a
00410984: strb       r5, [r4, #2]
00410986: mov        r3, sl
00410988: b          #0x4109a2
0041098a: ldr        r2, [r6, #0x14]
0041098c: strb       r3, [r4, #2]
0041098e: mov        r3, sb
00410990: cmp        r2, #0
00410992: bgt        #0x410998
00410994: cmp        r2, #5
00410996: bge        #0x4109a2
00410998: movs       r0, #1
0041099a: strb       r1, [r4]
0041099c: b          #0x4109a2
0041099e: strb       r7, [r4, #2]
004109a0: mov        r3, r7
004109a2: add        r3, r0
004109a4: subs       r1, r3, #1
004109a6: cbnz       r0, #0x4109aa
==== func 00413018 len 658
00413018: push.w     {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0041301c: add.w      fp, sp, #0x28
00413020: str        r3, [sp, #8]
00413022: mov        r6, r2
00413024: mov        r7, r1
00413026: mov        r8, r0
00413028: cmp        r0, #0
0041302a: beq.w      #0x41329c
0041302e: cmp        r7, #0
00413030: beq.w      #0x41329c
00413034: cmp        r6, #0
00413036: beq.w      #0x41329c
0041303a: ldr        r5, [sp, #0x34]
0041303c: cmp        r5, #0
0041303e: beq.w      #0x41329c
00413042: ldr.w      sl, [sp, #0x30]
00413046: cmp.w      sl, #0
0041304a: beq.w      #0x41329c
0041304e: ldrh       r4, [r6]
00413050: cmp        r4, #0
00413052: beq.w      #0x41329c
00413056: ldrh       r3, [r6, #2]
00413058: cmp        r3, #0
0041305a: beq.w      #0x41329c
0041305e: movs       r3, #0
00413060: strd       r3, r3, [r5, #0xc]
00413064: strd       r3, r3, [r5, #0x18]
00413068: strd       r3, r3, [r5, #0x20]
0041306c: strd       r3, r3, [r5, #0x4c]
00413070: str        r3, [r5, #0x54]
00413072: ldrh       r1, [r7]
00413074: mov        r0, sl
00413076: cbnz       r0, #0x41307a
==== func 004132bc len 664
004132bc: push.w     {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004132c0: add.w      fp, sp, #0x20
004132c4: movs       r7, #0
004132c6: mov        lr, r7
004132c8: mov        sl, r7
004132ca: str        r3, [sp]
004132cc: mov        r6, r2
004132ce: mov        r5, r1
004132d0: mov.w      r8, #2
004132d4: cbz        r0, #0x4132f0
004132d6: cbz        r5, #0x4132f0
004132d8: ldr        r4, [sp, #0x30]
004132da: cbz        r4, #0x4132f0
004132dc: ldrb.w     r2, [r1, #0xb8]
004132e0: ldr        r3, [sp, #0x2c]
004132e2: cbz        r2, #0x4132f6
004132e4: ldr        r3, [r3, #8]
004132e6: cbnz       r3, #0x4132f6
004132e8: ldr        r1, [pc, #0x26c] ; =0x43050c (6.15479e-39 as float)
004132ea: ldr        r0, [pc, #0x268] ; =0x43b998 (6.21956e-39 as float)
004132ec: bl         #0x407ec0
004132f0: movs       r0, #0xe
004132f2: pop.w      {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004132f6: ldr.w      r3, [r5, #0xb0]
004132fa: cmp        r3, #1
004132fc: beq        #0x413384
004132fe: cmp        r3, #2
00413300: beq        #0x413352
00413302: cmp        r3, #3
00413304: beq        #0x413338
00413306: ldr.w      r3, [r5, #0xb4]
0041330a: cbz        r3, #0x413326
0041330c: ldr        r3, [r5, #4]
0041330e: subs       r3, r3, #1
00413310: cmp        r3, r6
00413312: bls        #0x413394
00413314: add.w      r2, r5, r3, lsl #2
00413318: subs       r1, r3, r6
0041331a: ldr        r3, [r2, #0x64]
0041331c: subs       r2, r2, #4
0041331e: add        r7, r3
00413320: subs       r1, r1, #1
00413322: bne        #0x41331a
00413324: b          #0x413394
00413326: cbz        r6, #0x413394
00413328: mov        r2, r5
0041332a: mov        r1, r6
0041332c: ldr        r3, [r2, #0x64]
0041332e: adds       r2, r2, #4
00413330: add        r7, r3
00413332: subs       r1, r1, #1
00413334: bne        #0x41332c
00413336: b          #0x413394
00413338: ldr        r3, [r5, #4]
0041333a: subs       r3, r3, #1
0041333c: cmp        r3, r6
0041333e: bls        #0x413394
00413340: add.w      r2, r5, r3, lsl #2
00413344: subs       r1, r3, r6
00413346: ldr        r3, [r2, #0x64]
00413348: subs       r2, r2, #4
0041334a: subs       r1, r1, #1
0041334c: add        lr, r3
0041334e: bne        #0x413346
00413350: b          #0x413394
00413352: ldr.w      r3, [r5, #0xb4]
00413356: cbz        r3, #0x41336a
00413358: cbz        r6, #0x413394
0041335a: mov        r2, r5
0041335c: mov        r1, r6
0041335e: ldr        r3, [r2, #0x64]
00413360: adds       r2, r2, #4
00413362: add        r7, r3
00413364: subs       r1, r1, #1
00413366: bne        #0x41335e
00413368: b          #0x413394
0041336a: ldr        r3, [r5, #4]
0041336c: subs       r3, r3, #1
0041336e: cmp        r3, r6
00413370: bls        #0x413394
00413372: add.w      r2, r5, r3, lsl #2
00413376: subs       r1, r3, r6
00413378: ldr        r3, [r2, #0x64]
0041337a: subs       r2, r2, #4
0041337c: add        r7, r3
0041337e: subs       r1, r1, #1
00413380: bne        #0x413378
00413382: b          #0x413394
00413384: cbz        r6, #0x413394
00413386: mov        r2, r5
00413388: mov        r1, r6
0041338a: ldr        r3, [r2, #0x64]
0041338c: adds       r2, r2, #4
0041338e: subs       r1, r1, #1
00413390: add        lr, r3
00413392: bne        #0x41338a
00413394: ldrh       r3, [r0, #4]
00413396: ldr.w      sb, [sp, #0x28]
0041339a: strh.w     r3, [r4, #0x64]
0041339e: ldrh       r2, [r0, #4]
004133a0: mul        r3, r7, sb
004133a4: mla        r2, r2, lr, r3
004133a8: ldr        r3, [r0, #8]
004133aa: add        r2, r3
004133ac: ldr        r3, [sp]
004133ae: add.w      r3, r4, r3, lsl #2
004133b2: str        r2, [r3, #0x50]
004133b4: ldrb.w     r3, [r5, #0xb8]
004133b8: cbz        r3, #0x4133d8
004133ba: movs       r1, #0
004133bc: cbz        r6, #0x4133cc
004133be: mov        r2, r5
004133c0: mov        r0, r6
004133c2: ldr        r3, [r2, #0x64]
004133c4: adds       r2, r2, #4
004133c6: add        r1, r3
004133c8: subs       r0, r0, #1
004133ca: bne        #0x4133c2
004133cc: ldr        r3, [sp, #0x2c]
004133ce: ldr        r2, [sp, #0x34]
004133d0: ldr        r3, [r3, #8]
004133d2: mla        r3, r1, r2, r3
004133d6: str        r3, [r4, #0x78]
004133d8: ldr.w      r7, [r5, #0xb0]
004133dc: cbnz       r7, #0x4133e4
004133de: ldr.w      sl, [r5, #0xb4]
004133e2: b          #0x413414
004133e4: cmp        r7, #1
004133e6: bne        #0x4133f2
004133e8: ldr.w      r3, [r5, #0xb4]
004133ec: add.w      sl, r3, #4
004133f0: b          #0x413410
004133f2: cmp        r7, #2
004133f4: bne        #0x413402
004133f6: ldr.w      r3, [r5, #0xb4]
004133fa: movs       r2, #3
004133fc: sub.w      sl, r2, r3
00413400: b          #0x413414
00413402: cmp        r7, #3
00413404: bne        #0x413414
00413406: ldr.w      r3, [r5, #0xb4]
0041340a: movs       r2, #7
0041340c: sub.w      sl, r2, r3
00413410: mov.w      r8, #0x80
00413414: ldr.w      r3, [r5, #0xac]
00413418: mov        r0, r8
0041341a: add        r3, r8
0041341c: subs       r1, r3, #1
0041341e: cbnz       r0, #0x413422
