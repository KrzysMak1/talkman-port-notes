00021340: ldr          r3, [pc, #0xb8] ; 0x235f2
00021342: push         {r0, r1, r2, r4, r5, r6, r7, lr}
00021344: mov          r5, r0
00021346: add          r3, pc
00021348: ldr          r3, [r3]
0002134a: mov          r6, r3
0002134c: ldr          r2, [r3]
0002134e: cmp          r2, #2
00021350: bls          #0x21368
00021352: ldr          r1, [pc, #0xac] ; 0x18b7b
00021354: movs         r0, #0xfb
00021356: ldr          r2, [pc, #0xac] ; 0x13c16
00021358: ldr          r3, [pc, #0xac] ; 0x1fa72
0002135a: str          r0, [sp]
0002135c: movs         r0, #3
0002135e: add          r1, pc
00021360: add          r2, pc
00021362: add          r3, pc
00021364: blx          #0x6bac
00021368: movs         r2, #0x24
0002136a: movs         r1, #0
0002136c: mov          r0, r5
0002136e: add.w        r7, r5, #0x10
00021372: blx          #0x6c60
00021376: ldr          r1, [pc, #0x94] ; 0x18cb7
00021378: adds         r0, r5, #4
0002137a: movs         r4, #0
0002137c: add          r1, pc
0002137e: blx          #0x7314
00021382: mov          r0, r7
00021384: blx          #0x6bb8
00021388: ldr          r2, [pc, #0x84] ; 0x23658
0002138a: mov          r1, r4
0002138c: str          r4, [r5, #0x1c]
0002138e: mov          r3, r5
00021390: add          r2, pc
00021392: ldr          r2, [r2]
00021394: mov          r0, r5
00021396: blx          #0x72e4
0002139a: ldr          r1, [pc, #0x78] ; 0x18c9d
0002139c: mov          r4, r0
0002139e: ldr          r0, [r5]
000213a0: add          r1, pc
000213a2: blx          #0x72f0
000213a6: cmp          r4, #0
000213a8: bge          #0x213d0
000213aa: ldr          r1, [pc, #0x6c] ; 0x18b1f
000213ac: movw         r3, #0x10d
000213b0: stm.w        sp, {r3, r4}
000213b4: ldr          r2, [pc, #0x64] ; 0x17d26
000213b6: movs         r0, #6
000213b8: ldr          r3, [pc, #0x64] ; 0x1fa16
000213ba: add          r1, pc
000213bc: add          r2, pc
000213be: add          r3, pc
000213c0: blx          #0x6bac
000213c4: mov          r0, r7
000213c6: blx          #0x6be8
000213ca: mov.w        r0, #-1
000213ce: b            #0x213f6
000213d0: mov          r0, r7
000213d2: blx          #0x6be8
000213d6: ldr          r1, [r6]
000213d8: cmp          r1, #2
000213da: bls          #0x213f4
000213dc: ldr          r1, [pc, #0x44] ; 0x18aef
000213de: mov.w        r5, #0x112
000213e2: ldr          r2, [pc, #0x44] ; 0x13b81
000213e4: movs         r0, #3
000213e6: ldr          r3, [pc, #0x44] ; 0x1f9e6
000213e8: str          r5, [sp]
000213ea: add          r1, pc
000213ec: add          r2, pc
000213ee: add          r3, pc
000213f0: blx          #0x6bac
000213f4: mov          r0, r4
000213f6: add          sp, #0xc
000213f8: pop          {r4, r5, r6, r7, pc}
000213fa: nop          
000213fc: adds         r5, #0xf2
000213fe: movs         r2, r0
00021400: ldrh         r3, [r7, #0x1a]
00021402: movs         r1, r0
00021404: subs         r4, #0x16
00021406: movs         r1, r0
