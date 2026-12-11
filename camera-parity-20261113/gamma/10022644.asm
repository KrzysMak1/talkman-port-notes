10022644: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
10022648: add.w        fp, sp, #0x1c
1002264c: bl           #0x10001d04
10022650: sub          sp, #0x68
10022652: mov          r7, sp
10022654: sub          sp, #0x10
10022656: strd         r2, r3, [r7, #4]
1002265a: mvn          r3, #1
1002265e: strd         r3, r3, [r7, #0x50]
10022662: ldr.w        r3, [r7, #0x90]
10022666: movw         r5, #0xb9f4
1002266a: movt         r5, #0x100d
1002266e: ldr.w        sl, [r7, #0x94]
10022672: str          r3, [r7, #0xc]
10022674: movw         r3, #0x9400
10022678: movt         r3, #0x100f
1002267c: mov          sb, r0
1002267e: movw         r0, #0x9598
10022682: movt         r0, #0x100f
10022686: ldr          r4, [r3]
10022688: mov          r8, r1
1002268a: tst.w        r4, #8
1002268e: str          r5, [r7, #0x48]
10022690: beq          #0x100226a4
10022692: ldrd         r0, r1, [r0]
10022696: movw         r2, #0x2df0
1002269a: movt         r2, #0x100d
1002269e: mov          r3, r5
100226a0: bl           #0x10005c90
100226a4: ldr.w        r3, [sb]
100226a8: mov          r0, sb
100226aa: movs         r6, #0
100226ac: ldr          r3, [r3, #0x18]
100226ae: blx          r3
100226b0: cbnz         r0, #0x100226da
100226b2: movw         r3, #0xd93
100226b6: ldr          r4, [pc, #0xcc] ; 0x8007139f
100226b8: movw         r2, #0x4278
100226bc: movt         r2, #0x100d
100226c0: str          r3, [sp]
100226c2: movw         r3, #0x8694
100226c6: movt         r3, #0x100d
100226ca: movw         r1, #0xffff
100226ce: movs         r0, #2
100226d0: str          r4, [sp, #8]
100226d2: str          r5, [sp, #4]
100226d4: bl           #0x10005d0c
100226d8: b            #0x10022cb0
100226da: ldr.w        r3, [sb]
100226de: mov          r0, sb
100226e0: ldr          r3, [r3, #0x18]
100226e2: blx          r3
100226e4: add.w        r1, r0, #0x20
100226e8: adds.w       r0, r7, #0x20
100226ec: bl           #0x1000d1d8
100226f0: ldr          r2, [r7, #0x20]
100226f2: cbz          r2, #0x100226fe
100226f4: ldr          r3, [r2]
100226f6: cmp          r3, #0
100226f8: it           ne
100226fa: movne        r3, #0
100226fc: bne          #0x10022700
100226fe: movs         r3, #1
10022700: cbz          r3, #0x10022706
10022702: ldr          r4, [pc, #0x80] ; 0x8007139f
10022704: b            #0x10022734
10022706: cbz          r2, #0x1002270c
10022708: ldr          r4, [r2]
1002270a: b            #0x1002270e
1002270c: movs         r4, #0
1002270e: ldr          r3, [r4, #0xc]
10022710: cbnz         r3, #0x1002271e
10022712: movw         r3, #0xf3e8
10022716: movt         r3, #0x1007
1002271a: ldr          r3, [r3]
1002271c: blx          r3
1002271e: ldr          r3, [r4, #0xc]
10022720: movw         r1, #0x8a7c
10022724: movt         r1, #0x100d
10022728: mov          r0, r3
1002272a: ldr          r3, [r3]
1002272c: ldr          r3, [r3, #0x10]
1002272e: blx          r3
10022730: cbnz         r0, #0x10022762
10022732: ldr          r4, [pc, #0x4c] ; 0x80004001
10022734: movw         r3, #0xd93
10022738: movw         r2, #0x4278
1002273c: movt         r2, #0x100d
10022740: str          r3, [sp]
10022742: movw         r3, #0x8694
10022746: movt         r3, #0x100d
1002274a: movw         r1, #0xffff
1002274e: movs         r0, #2
10022750: str          r4, [sp, #8]
10022752: str          r5, [sp, #4]
10022754: bl           #0x10005d0c
10022758: adds.w       r0, r7, #0x20
1002275c: bl           #0x1000d230
10022760: b            #0x10022cb0
10022762: ldr          r3, [r0, #0x50]
10022764: str          r3, [r7, #0x28]
10022766: ldr          r3, [r0, #0x54]
10022768: str          r3, [r7, #0x38]
1002276a: adds.w       r0, r7, #0x20
1002276e: bl           #0x1000d230
10022772: ldr          r2, [r7, #4]
10022774: vldr         s0, [pc, #4]
10022778: b            #0x10022788
1002277a: trap         
1002277c: movs         r0, r0
1002277e: lsrs         r0, r0
10022780: ands         r1, r0
10022782: strh         r0, [r0]
10022784: asrs         r7, r3, #0xe
10022786: strh         r7, [r0]
10022788: mov          r0, sb
1002278a: vldr         s1, [r2, #0x40]
1002278e: vmul.f32     s0, s1, s0
10022792: vcvt.s32.f32 s0, s0
10022796: vmov         r3, s0
1002279a: str          r3, [r7, #0x60]
1002279c: movs         r3, #1
1002279e: str          r3, [r7, #0x58]
100227a0: movs         r3, #0
100227a2: str          r3, [r7, #0x5c]
100227a4: ldrh         r3, [r2, #0xc]
100227a6: vmov         s0, r3
100227aa: ldrh         r3, [r2, #0x10]
100227ac: vcvt.f32.s32 s0, s0
100227b0: vstr         s0, [r7, #0x40]
100227b4: vmov         s0, r3
100227b8: ldr.w        r3, [sb]
100227bc: vcvt.f32.s32 s0, s0
100227c0: ldr          r3, [r3, #0x18]
100227c2: vstr         s0, [r7, #0x44]
100227c6: blx          r3
100227c8: cbnz         r0, #0x100227d4
100227ca: ldr.w        r0, [pc, #0x540] ; 0x8007139f
100227ce: movw         r2, #0xdaa
100227d2: b            #0x10022ca0
100227d4: ldr.w        r3, [sb]
100227d8: mov          r0, sb
100227da: ldr          r3, [r3, #0x18]
100227dc: blx          r3
100227de: add.w        r1, r0, #0x20
100227e2: adds.w       r0, r7, #0x18
100227e6: bl           #0x1000d1d8
100227ea: ldr          r2, [r7, #0x18]
100227ec: cbz          r2, #0x100227f8
100227ee: ldr          r3, [r2]
100227f0: cmp          r3, #0
100227f2: it           ne
100227f4: movne        r3, #0
100227f6: bne          #0x100227fa
100227f8: movs         r3, #1
100227fa: cbz          r3, #0x10022802
100227fc: ldr.w        r0, [pc, #0x50c] ; 0x8007139f
10022800: b            #0x10022832
10022802: cbz          r2, #0x10022808
10022804: ldr          r4, [r2]
10022806: b            #0x1002280a
10022808: movs         r4, #0
1002280a: ldr          r3, [r4, #0xc]
1002280c: cbnz         r3, #0x1002281a
1002280e: movw         r3, #0xf3e8
10022812: movt         r3, #0x1007
10022816: ldr          r3, [r3]
10022818: blx          r3
1002281a: ldr          r3, [r4, #0xc]
1002281c: movw         r1, #0x506c
10022820: movt         r1, #0x100d
10022824: mov          r0, r3
10022826: ldr          r3, [r3]
10022828: ldr          r3, [r3, #0x10]
1002282a: blx          r3
1002282c: cbnz         r0, #0x10022850
1002282e: ldr.w        r0, [pc, #0x4d8] ; 0x80004001
10022832: movw         r1, #0x8694
10022836: movt         r1, #0x100d
1002283a: mov          r3, r5
1002283c: movw         r2, #0xdaa
10022840: bl           #0x10005e40
10022844: mov          r4, r0
10022846: adds.w       r0, r7, #0x18
1002284a: bl           #0x1000d230
1002284e: b            #0x10022cb0
10022850: ldr          r3, [r0, #0x70]
10022852: str          r3, [r7, #0x20]
10022854: adds.w       r0, r7, #0x18
10022858: bl           #0x1000d230
1002285c: ldr          r3, [r7, #0xc]
1002285e: ldr          r4, [r3, #0x5c]
10022860: ldr.w        r3, [sb, #0xcc]
10022864: str          r4, [r7]
10022866: mov          r0, r3
10022868: ldr          r3, [r3]
1002286a: ldr.w        r3, [r3, #0x80]
1002286e: blx          r3
10022870: cmp.w        sl, #0
10022874: beq          #0x10022884
10022876: ldrb.w       r3, [sl, #4]
1002287a: cbz          r3, #0x10022884
1002287c: ldr.w        r4, [sl, #0x1c]
10022880: str          r4, [r7]
10022882: b            #0x100228b0
10022884: movw         r3, #0xf190
10022888: movt         r3, #0x1007
1002288c: ldr          r3, [r3]
1002288e: blx          r3
10022890: cmp          r0, #2
10022892: bne          #0x100228b0
10022894: ldr.w        r3, [sb, #0xcc]
10022898: mov          r0, r3
1002289a: ldr          r3, [r3]
1002289c: ldr.w        r3, [r3, #0x80]
100228a0: blx          r3
100228a2: movw         r3, #0xf184
100228a6: movt         r3, #0x1007
100228aa: ldr          r3, [r3]
100228ac: blx          r3
100228ae: str          r0, [r7]
100228b0: ldr.w        sl, [r7, #4]
100228b4: mov          r0, sb
100228b6: ldr.w        r3, [sl, #4]
100228ba: add.w        r3, r3, r3, lsl #2
100228be: lsls         r3, r3, #1
100228c0: str          r3, [r7, #0x18]
100228c2: movs         r3, #0
100228c4: str          r3, [r7, #0x10]
100228c6: ldr.w        r3, [sb]
100228ca: ldr          r3, [r3, #0x18]
100228cc: blx          r3
100228ce: cbnz         r0, #0x100228da
100228d0: ldr.w        r0, [pc, #0x438] ; 0x8007139f
100228d4: movw         r2, #0xdbf
100228d8: b            #0x10022ca0
100228da: ldr.w        r3, [sb]
100228de: mov          r0, sb
100228e0: ldr          r3, [r3, #0x18]
100228e2: blx          r3
100228e4: add.w        r1, r0, #0x20
100228e8: adds.w       r0, r7, #0x30
100228ec: bl           #0x1000d1d8
100228f0: ldr          r2, [r7, #0x30]
100228f2: cbz          r2, #0x100228fe
100228f4: ldr          r3, [r2]
100228f6: cmp          r3, #0
100228f8: it           ne
100228fa: movne        r3, #0
100228fc: bne          #0x10022900
100228fe: movs         r3, #1
10022900: cbz          r3, #0x10022908
10022902: ldr.w        r0, [pc, #0x408] ; 0x8007139f
10022906: b            #0x10022936
10022908: cbz          r2, #0x1002290e
1002290a: ldr          r4, [r2]
1002290c: b            #0x10022910
1002290e: movs         r4, #0
10022910: ldr          r3, [r4, #0xc]
10022912: cbnz         r3, #0x10022920
10022914: movw         r3, #0xf3e8
10022918: movt         r3, #0x1007
1002291c: ldr          r3, [r3]
1002291e: blx          r3
10022920: ldr          r3, [r4, #0xc]
10022922: movw         r1, #0x8aac
10022926: movt         r1, #0x100d
1002292a: mov          r0, r3
1002292c: ldr          r3, [r3]
1002292e: ldr          r3, [r3, #0x10]
10022930: blx          r3
10022932: cbnz         r0, #0x10022954
10022934: ldr          r0, [pc, #0x3d0] ; 0x80004001
10022936: movw         r1, #0x8694
1002293a: movt         r1, #0x100d
1002293e: mov          r3, r5
10022940: movw         r2, #0xdbf
10022944: bl           #0x10005e40
10022948: mov          r4, r0
1002294a: adds.w       r0, r7, #0x30
1002294e: bl           #0x1000d230
10022952: b            #0x10022cb0
10022954: ldr          r3, [r0, #0x50]
10022956: tst.w        r3, #1
1002295a: bne          #0x10022964
1002295c: ldrd         r4, r3, [r0, #0x70]
10022960: str          r3, [r7, #0x10]
10022962: b            #0x10022966
10022964: ldr          r4, [r7, #0x18]
10022966: adds.w       r0, r7, #0x30
1002296a: bl           #0x1000d230
1002296e: ldr.w        r3, [r8]
10022972: ldr.w        r2, [sl, #0x3c]
10022976: movw         r1, #0x7d68
1002297a: movt         r1, #0x100d
1002297e: ldr          r3, [r3, #0x1c]
10022980: mov          r0, r8
10022982: blx          r3
10022984: mov          sl, r0
10022986: cbz          r0, #0x100229ae
10022988: movw         r2, #0x56b0
1002298c: movt         r2, #0x100d
10022990: movw         r3, #0x8694
10022994: movt         r3, #0x100d
10022998: str          r0, [sp, #4]
1002299a: movw         r4, #0xdc9
1002299e: movw         r1, #0xffff
100229a2: movs         r0, #2
100229a4: str          r4, [sp]
100229a6: bl           #0x10005d0c
100229aa: mov          r0, sl
100229ac: b            #0x10022c84
100229ae: mov          r2, r4
100229b0: ldr.w        r4, [r8]
100229b4: ldr          r3, [r7, #0x10]
100229b6: movw         r1, #0x7d88
100229ba: movt         r1, #0x100d
100229be: ldr          r4, [r4, #0x20]
100229c0: mov          r0, r8
100229c2: blx          r4
100229c4: mov          sl, r0
100229c6: cbz          r0, #0x100229ee
100229c8: movw         r2, #0x56b0
100229cc: movt         r2, #0x100d
100229d0: movw         r3, #0x8694
100229d4: movt         r3, #0x100d
100229d8: str          r0, [sp, #4]
100229da: movw         r4, #0xdca
100229de: movw         r1, #0xffff
100229e2: movs         r0, #2
100229e4: str          r4, [sp]
100229e6: bl           #0x10005d0c
100229ea: mov          r0, sl
100229ec: b            #0x10022c84
100229ee: ldr          r3, [r7, #4]
100229f0: movw         r1, #0x7dac
100229f4: movt         r1, #0x100d
100229f8: mov          r0, r8
100229fa: ldr          r3, [r3, #0x24]
100229fc: cmp          r3, #3
100229fe: ldr.w        r3, [r8]
10022a02: it           eq
10022a04: moveq        r2, #1
10022a06: it           ne
10022a08: movne        r2, #0
10022a0a: ldr          r3, [r3, #0x1c]
10022a0c: blx          r3
10022a0e: mov          sl, r0
10022a10: cbz          r0, #0x10022a38
10022a12: movw         r2, #0x56b0
10022a16: movt         r2, #0x100d
10022a1a: movw         r3, #0x8694
10022a1e: movt         r3, #0x100d
10022a22: str          r0, [sp, #4]
10022a24: movw         r4, #0xdcb
10022a28: movw         r1, #0xffff
10022a2c: movs         r0, #2
10022a2e: str          r4, [sp]
10022a30: bl           #0x10005d0c
10022a34: mov          r0, sl
10022a36: b            #0x10022c84
10022a38: ldr.w        r4, [r8]
10022a3c: movw         r1, #0x7dc8
10022a40: movt         r1, #0x100d
10022a44: movs         r3, #8
10022a46: ldr          r4, [r4, #0x70]
10022a48: adds.w       r2, r7, #0x40
10022a4c: mov          r0, r8
10022a4e: blx          r4
10022a50: mov          sl, r0
10022a52: cbz          r0, #0x10022a7a
10022a54: movw         r2, #0x56b0
10022a58: movt         r2, #0x100d
10022a5c: movw         r3, #0x8694
10022a60: movt         r3, #0x100d
10022a64: str          r0, [sp, #4]
10022a66: movw         r4, #0xdcc
10022a6a: movw         r1, #0xffff
10022a6e: movs         r0, #2
10022a70: str          r4, [sp]
10022a72: bl           #0x10005d0c
10022a76: mov          r0, sl
10022a78: b            #0x10022c84
10022a7a: ldr          r3, [r7, #8]
10022a7c: movw         r1, #0x7de8
10022a80: movt         r1, #0x100d
10022a84: mov          r0, r8
10022a86: ldr.w        r2, [r3, #0x670]
10022a8a: ldr.w        r3, [r8]
10022a8e: ldr          r3, [r3, #0x1c]
10022a90: blx          r3
10022a92: mov          sl, r0
10022a94: cbz          r0, #0x10022abc
10022a96: movw         r2, #0x56b0
10022a9a: movt         r2, #0x100d
10022a9e: movw         r3, #0x8694
10022aa2: movt         r3, #0x100d
10022aa6: str          r0, [sp, #4]
10022aa8: movw         r4, #0xdce
10022aac: movw         r1, #0xffff
10022ab0: movs         r0, #2
10022ab2: str          r4, [sp]
10022ab4: bl           #0x10005d0c
10022ab8: mov          r0, sl
10022aba: b            #0x10022c84
10022abc: ldr.w        r3, [r8]
10022ac0: ldr          r2, [r7]
10022ac2: movw         r1, #0x7e0c
10022ac6: movt         r1, #0x100d
10022aca: ldr          r3, [r3, #0x1c]
10022acc: mov          r0, r8
10022ace: blx          r3
10022ad0: mov          sl, r0
10022ad2: cbz          r0, #0x10022afa
10022ad4: movw         r2, #0x56b0
10022ad8: movt         r2, #0x100d
10022adc: movw         r3, #0x8694
10022ae0: movt         r3, #0x100d
10022ae4: str          r0, [sp, #4]
10022ae6: mov.w        r4, #0xdd0
10022aea: movw         r1, #0xffff
10022aee: movs         r0, #2
10022af0: str          r4, [sp]
10022af2: bl           #0x10005d0c
10022af6: mov          r0, sl
10022af8: b            #0x10022c84
10022afa: ldr.w        r3, [sb, #0xcc]
10022afe: mov          r0, r3
10022b00: ldr          r3, [r3]
10022b02: ldr.w        r3, [r3, #0x80]
10022b06: blx          r3
10022b08: movw         r3, #0xf190
10022b0c: movt         r3, #0x1007
10022b10: ldr          r3, [r3]
10022b12: blx          r3
10022b14: ldr          r3, [r7, #0xc]
10022b16: adds.w       r2, r7, #8
10022b1a: str          r0, [r7, #8]
10022b1c: adds         r1, r3, #4
10022b1e: bl           #0x10021d80
10022b22: ldr.w        r3, [r8]
10022b26: movw         r1, #0x7e30
10022b2a: movt         r1, #0x100d
10022b2e: mov          r2, r0
10022b30: ldr          r3, [r3, #0xc]
10022b32: mov          r0, r8
10022b34: blx          r3
10022b36: mov          sl, r0
10022b38: cbz          r0, #0x10022b60
10022b3a: movw         r2, #0x56b0
10022b3e: movt         r2, #0x100d
10022b42: movw         r3, #0x8694
10022b46: movt         r3, #0x100d
10022b4a: str          r0, [sp, #4]
10022b4c: movw         r4, #0xdd1
10022b50: movw         r1, #0xffff
10022b54: movs         r0, #2
10022b56: str          r4, [sp]
10022b58: bl           #0x10005d0c
10022b5c: mov          r0, sl
10022b5e: b            #0x10022c84
10022b60: ldr.w        r4, [r8]
10022b64: movw         r1, #0x7e50
10022b68: movt         r1, #0x100d
10022b6c: movs         r3, #0x10
10022b6e: ldr          r4, [r4, #0x70]
10022b70: adds.w       r2, r7, #0x58
10022b74: mov          r0, r8
10022b76: blx          r4
10022b78: mov          sl, r0
10022b7a: cbz          r0, #0x10022ba2
10022b7c: movw         r2, #0x56b0
10022b80: movt         r2, #0x100d
10022b84: movw         r3, #0x8694
10022b88: movt         r3, #0x100d
10022b8c: str          r0, [sp, #4]
10022b8e: movw         r4, #0xdd3
10022b92: movw         r1, #0xffff
10022b96: movs         r0, #2
10022b98: str          r4, [sp]
10022b9a: bl           #0x10005d0c
10022b9e: mov          r0, sl
10022ba0: b            #0x10022c84
10022ba2: ldr.w        r4, [r8]
10022ba6: ldr          r2, [r7, #0x28]
10022ba8: ldr          r3, [r7, #0x38]
10022baa: ldr          r4, [r4, #0x20]
10022bac: movw         r1, #0x7e7c
10022bb0: movt         r1, #0x100d
10022bb4: mov          r0, r8
10022bb6: blx          r4
10022bb8: mov          sl, r0
10022bba: cbz          r0, #0x10022be2
10022bbc: movw         r2, #0x56b0
10022bc0: movt         r2, #0x100d
10022bc4: movw         r3, #0x8694
10022bc8: movt         r3, #0x100d
10022bcc: str          r0, [sp, #4]
10022bce: movw         r4, #0xdd4
10022bd2: movw         r1, #0xffff
10022bd6: movs         r0, #2
10022bd8: str          r4, [sp]
10022bda: bl           #0x10005d0c
10022bde: mov          r0, sl
10022be0: b            #0x10022c84
10022be2: ldr.w        r3, [r8]
10022be6: ldr          r2, [r7, #0x20]
10022be8: movw         r1, #0x65a8
10022bec: movt         r1, #0x100d
10022bf0: ldr          r3, [r3, #0x1c]
10022bf2: mov          r0, r8
10022bf4: blx          r3
10022bf6: mov          sl, r0
10022bf8: cbz          r0, #0x10022c20
10022bfa: movw         r2, #0x56b0
10022bfe: movt         r2, #0x100d
10022c02: movw         r3, #0x8694
10022c06: movt         r3, #0x100d
10022c0a: str          r0, [sp, #4]
10022c0c: movw         r4, #0xdd5
10022c10: movw         r1, #0xffff
10022c14: movs         r0, #2
10022c16: str          r4, [sp]
10022c18: bl           #0x10005d0c
10022c1c: mov          r0, sl
10022c1e: b            #0x10022c84
10022c20: ldr.w        r3, [sb, #0xdc]
10022c24: cbz          r3, #0x10022c9a
10022c26: movw         r3, #0xdd9
10022c2a: movw         r2, #0xba28
10022c2e: movt         r2, #0x100d
10022c32: str          r3, [sp]
10022c34: movw         r3, #0x8694
10022c38: movt         r3, #0x100d
10022c3c: movw         r1, #0xffff
10022c40: movs         r0, #4
10022c42: bl           #0x10005d0c
10022c46: ldr.w        r3, [r8]
10022c4a: ldr.w        r2, [r7, #0x98]
10022c4e: movw         r1, #0x7e9c
10022c52: movt         r1, #0x100d
10022c56: ldr          r3, [r3, #0x1c]
10022c58: mov          r0, r8
10022c5a: blx          r3
10022c5c: mov          r8, r0
10022c5e: cbz          r0, #0x10022c9a
10022c60: movw         r2, #0x56b0
10022c64: movt         r2, #0x100d
10022c68: movw         r3, #0x8694
10022c6c: movt         r3, #0x100d
10022c70: str          r0, [sp, #4]
10022c72: movw         r4, #0xdda
10022c76: movw         r1, #0xffff
10022c7a: movs         r0, #2
10022c7c: str          r4, [sp]
10022c7e: bl           #0x10005d0c
10022c82: mov          r0, r8
10022c84: bl           #0x100072f8
10022c88: movw         r1, #0x8694
10022c8c: movt         r1, #0x100d
10022c90: mov          r3, r5
10022c92: mov          r2, r4
10022c94: mov          r6, r0
10022c96: bl           #0x10005e40
10022c9a: movw         r2, #0xddf
10022c9e: mov          r0, r6
10022ca0: movw         r1, #0x8694
10022ca4: movt         r1, #0x100d
10022ca8: mov          r3, r5
10022caa: bl           #0x10005e40
10022cae: mov          r4, r0
10022cb0: movw         r3, #0x9400
10022cb4: movt         r3, #0x100f
10022cb8: ldr          r2, [r3]
10022cba: tst.w        r2, #8
10022cbe: beq          #0x10022cda
10022cc0: movw         r0, #0x9598
10022cc4: movt         r0, #0x100f
10022cc8: movw         r2, #0x31a8
10022ccc: movt         r2, #0x100d
10022cd0: mov          r3, r5
10022cd2: ldrd         r0, r1, [r0]
10022cd6: bl           #0x10005c90
10022cda: mov          r0, r4
10022cdc: add          sp, #0x78
10022cde: bl           #0x10001d1c
10022ce2: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
