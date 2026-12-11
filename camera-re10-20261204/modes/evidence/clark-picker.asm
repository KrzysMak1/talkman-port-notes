00001710: push.w     {r4, r5, r6, r7, r8, sb, lr}
00001714: sub        sp, #0x64
00001716: mov        r5, r0
00001718: ldr        r0, [pc, #0x15c]
0000171a: ldr        r6, [pc, #0x164]
0000171c: mov        r8, r1
0000171e: add        r0, pc
00001720: add        r4, sp, #4
00001722: add        r6, pc
00001724: ldr        r0, [r0]
00001726: mov        r2, r6
00001728: ldr        r1, [r0]
0000172a: ldr        r0, [pc, #0x150]
0000172c: str        r1, [sp, #0x60]
0000172e: mov        r1, r4
00001730: add        r0, pc ; 00003b98 persist.camera.imx230.15fps
00001732: blx        #0xca0
00001736: mov        r0, r4
00001738: blx        #0xcac
0000173c: mov        r7, r0
0000173e: ldr        r0, [pc, #0x144]
00001740: mov        r1, r4
00001742: mov        r2, r6
00001744: add        r0, pc ; 00003bb6 persist.camera.imx230.new_4k
00001746: blx        #0xca0
0000174a: mov        r0, r4
0000174c: blx        #0xcac
00001750: mov        sb, r0
00001752: ldr        r0, [pc, #0x134]
00001754: mov        r1, r4
00001756: mov        r2, r6
00001758: add        r0, pc ; 00003bd3 persist.camera.imx230.4k_all
0000175a: blx        #0xca0
0000175e: mov        r0, r4
00001760: blx        #0xcac
00001764: ldr        r1, [r5]
00001766: movw       r2, #0x1734
0000176a: ldr        r1, [r1, #4]
0000176c: ldr        r1, [r1, r2]
0000176e: movs       r2, #0
00001770: strb       r2, [r1, #0xc]
00001772: ldr        r1, [r5, #4]
00001774: ldrb.w     r2, [r1, #0x1b8]
00001778: tst.w      r2, #0x10
0000177c: bne        #0x178a
0000177e: tst.w      r7, #0xff
00001782: ite        eq
00001784: moveq      r7, #0
00001786: movne      r7, #1
00001788: b          #0x17da
0000178a: ldr.w      r2, [r1, #0x188]
0000178e: uxth       r3, r2
00001790: cmp.w      r3, #0xf00
00001794: lsr.w      r2, r2, #0x10
00001798: it         ne
0000179a: cmpne.w    r3, #0x1000
0000179e: bne        #0x17b4
000017a0: cmp.w      r2, #0x870
000017a4: bne        #0x17b4
000017a6: ldr        r2, [r5]
000017a8: movw       r3, #0x1734
000017ac: ldr        r2, [r2, #4]
000017ae: ldr        r2, [r2, r3]
000017b0: movs       r3, #1
000017b2: strb       r3, [r2, #0xc]
000017b4: ldr        r2, [r5]
000017b6: movw       r3, #0x1734
000017ba: movs       r7, #3
000017bc: ldr        r2, [r2, #4]
000017be: ldr        r2, [r2, r3]
000017c0: movs       r3, #3
000017c2: ldrb       r2, [r2, #0xc]
000017c4: cmp        r2, #0
000017c6: it         eq
000017c8: moveq      r7, #2
000017ca: tst.w      r0, #0xff
000017ce: it         ne
000017d0: movne      r7, r3
000017d2: tst.w      sb, #0xff
000017d6: it         eq
000017d8: moveq      r7, #2
000017da: str.w      r7, [r8]
000017de: ldr.w      r0, [r1, #0x1c4]
000017e2: cbz        r0, #0x1806
000017e4: ldr.w      r0, [r1, #0x188]
000017e8: uxth       r1, r0
000017ea: lsrs       r0, r0, #0x10
000017ec: cmp.w      r1, #0xf00
000017f0: beq        #0x182e
000017f2: cmp.w      r1, #0x1000
000017f6: it         eq
000017f8: cmpeq.w    r0, #0x870
000017fc: bne        #0x183e
000017fe: uxtb.w     r0, sb
00001802: cbnz       r0, #0x183a
00001804: b          #0x183e
00001806: cbnz       r7, #0x1844
00001808: vmov.f32   s0, #3.000000e+01
0000180c: ldr        r0, [r5, #4]
0000180e: vldr       s2, [r0, #0x3c]
00001812: vcmpe.f32  s2, s0
00001816: vmrs       apsr_nzcv, fpscr
0000181a: ittt       eq
0000181c: vldreq     s2, [r0, #0x38]
00001820: vcmpeeq.f32 s2, s0
00001824: vmrseq     apsr_nzcv, fpscr
00001828: beq        #0x1872
0000182a: movs       r7, #0
0000182c: b          #0x1844
0000182e: tst.w      sb, #0xff
00001832: beq        #0x183e
00001834: cmp.w      r0, #0x870
00001838: bne        #0x183e
0000183a: movs       r7, #6
0000183c: b          #0x1840
0000183e: movs       r7, #5
00001840: str.w      r7, [r8]
00001844: ldr        r1, [pc, #0x44]
00001846: movs       r0, #4
00001848: ldr        r2, [pc, #0x44]
0000184a: ldr        r3, [pc, #0x48]
0000184c: add        r1, pc ; 000035c0 mm-camera-sensor
0000184e: add        r2, pc
00001850: str        r7, [sp]
00001852: add        r3, pc ; 00003c09 imx230_sensor_pick_resolution
00001854: blx        #0xc7c
00001858: ldr        r0, [pc, #0x3c]
0000185a: ldr        r1, [sp, #0x60]
0000185c: add        r0, pc
0000185e: ldr        r0, [r0]
00001860: ldr        r0, [r0]
00001862: subs       r0, r0, r1
00001864: ittt       eq
00001866: moveq      r0, #0
00001868: addeq      sp, #0x64
0000186a: popeq.w    {r4, r5, r6, r7, r8, sb, pc}
0000186e: blx        #0xc88
00001872: movs       r7, #2
