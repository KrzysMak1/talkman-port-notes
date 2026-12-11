00001704: push.w       {r4, r5, r6, r7, r8, sb, lr}
00001708: sub          sp, #0x14
0000170a: mov          sb, r1
0000170c: cbz          r0, #0x1776
0000170e: cmp.w        sb, #0
00001712: it           ne
00001714: cmpne        r2, #0
00001716: beq          #0x1776
00001718: ldr          r6, [r2, #0x14]
0000171a: cbz          r6, #0x1798
0000171c: add.w        r8, sb, #0x10
00001720: mov          r0, r8
00001722: blx          #0x12e4
00001726: add.w        r0, sb, #0x1c
0000172a: ldm          r6!, {r1, r2, r3, r5, r7}
0000172c: stm          r0!, {r1, r2, r3, r5, r7}
0000172e: ldm.w        r6, {r1, r2, r3, r4, r5, r7}
00001732: stm          r0!, {r1, r2, r3, r4, r5, r7}
00001734: mov          r0, sb
00001736: blx          #0x12f0
0000173a: cbnz         r0, #0x1758
0000173c: ldr          r1, [pc, #0xb4] ; 0x3872
0000173e: movs         r7, #0x70
00001740: ldr          r2, [pc, #0xb4] ; 0x39e9
00001742: ldr.w        r0, [sb, #0x6c]
00001746: add          r1, pc
00001748: ldr          r3, [pc, #0xb0] ; 0x39ac
0000174a: add          r2, pc
0000174c: add          r3, pc
0000174e: strd         r7, r0, [sp]
00001752: movs         r0, #6
00001754: blx          #0x11c4
00001758: movw         r0, #0x312c
0000175c: ldr.w        r1, [sb, r0]
00001760: cbz          r1, #0x17b4
00001762: ldr.w        r0, [sb, #0x50]
00001766: cbz          r0, #0x17d6
00001768: mov          r0, sb
0000176a: blx          #0x12fc
0000176e: movs         r6, #1
00001770: str.w        r6, [sb, #0x48]
00001774: b            #0x17ce
00001776: ldr          r6, [pc, #0x74] ; 0x3962
00001778: movs         r5, #0x5f
0000177a: ldr          r1, [pc, #0x6c] ; 0x3838
0000177c: ldr          r3, [pc, #0x70] ; 0x3972
0000177e: add          r6, pc
00001780: add          r1, pc
00001782: strd         r5, r0, [sp]
00001786: add          r3, pc
00001788: strd         sb, r2, [sp, #8]
0000178c: movs         r0, #6
0000178e: mov          r2, r6
00001790: blx          #0x11c4
00001794: movs         r6, #0
00001796: b            #0x17de
00001798: ldr          r1, [pc, #0x70] ; 0x3816
0000179a: movs         r6, #0
0000179c: ldr          r2, [pc, #0x70] ; 0x396e
0000179e: movs         r0, #0x66
000017a0: ldr          r3, [pc, #0x70] ; 0x394e
000017a2: add          r1, pc
000017a4: add          r2, pc
000017a6: strd         r0, r6, [sp]
000017aa: add          r3, pc
000017ac: movs         r0, #6
000017ae: blx          #0x11c4
000017b2: b            #0x17de
000017b4: ldr          r1, [pc, #0x48] ; 0x37fa
000017b6: movs         r6, #0
000017b8: ldr          r2, [pc, #0x48] ; 0x39a7
000017ba: movs         r0, #0x75
000017bc: ldr          r3, [pc, #0x48] ; 0x3932
000017be: add          r1, pc
000017c0: add          r2, pc
000017c2: strd         r0, r6, [sp]
000017c6: add          r3, pc
000017c8: movs         r0, #6
000017ca: blx          #0x11c4
000017ce: mov          r0, r8
000017d0: blx          #0x1308
000017d4: b            #0x17de
000017d6: mov          r0, r8
000017d8: blx          #0x1308
000017dc: movs         r6, #1
000017de: mov          r0, r6
000017e0: add          sp, #0x14
000017e2: pop.w        {r4, r5, r6, r7, r8, sb, pc}
000017e6: nop          
000017e8: subs         r0, #0x38
000017ea: movs         r0, r0
000017ec: subs         r1, #0x62
000017ee: movs         r0, r0
000017f0: subs         r1, #0x72
000017f2: movs         r0, r0
000017f4: subs         r0, #0x72
000017f6: movs         r0, r0
000017f8: subs         r1, #0xe9
000017fa: movs         r0, r0
000017fc: subs         r1, #0xac
000017fe: movs         r0, r0
00001800: adds         r7, #0xfa
00001802: movs         r0, r0
00001804: subs         r1, #0xa7
00001806: movs         r0, r0
00001808: subs         r1, #0x32
0000180a: movs         r0, r0
0000180c: subs         r0, #0x16
0000180e: movs         r0, r0
00001810: subs         r1, #0x6e
00001812: movs         r0, r0
00001814: subs         r1, #0x4e
00001816: movs         r0, r0
