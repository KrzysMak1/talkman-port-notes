00019174: push         {r4, r5, r6, r7, lr}
00019176: sub          sp, #0x1c
00019178: cbz          r0, #0x19180
0001917a: cbz          r1, #0x19180
0001917c: cbz          r2, #0x19180
0001917e: cbnz         r3, #0x191a2
00019180: str          r1, [sp, #8]
00019182: movw         r5, #0x42d
00019186: str          r2, [sp, #0xc]
00019188: str          r3, [sp, #0x10]
0001918a: ldr          r1, [pc, #0xe4] ; 0xd61e
0001918c: ldr          r2, [pc, #0xe4] ; 0xf302
0001918e: ldr          r3, [pc, #0xe8] ; 0x15942
00019190: str          r0, [sp, #4]
00019192: movs         r0, #6
00019194: str          r5, [sp]
00019196: add          r1, pc
00019198: add          r2, pc
0001919a: add          r3, pc
0001919c: blx          #0x4fb8
000191a0: b            #0x191d0
000191a2: ldr          r3, [r1, #0xc]
000191a4: ldr          r4, [pc, #0xc4] ; 0x10008
000191a6: orr          r2, r3, #0x400
000191aa: ldr.w        r3, [r1, #0xe0]
000191ae: str          r2, [r1, #0xc]
000191b0: cmp          r3, r4
000191b2: beq          #0x191d4
000191b4: ldr          r2, [pc, #0xc4] ; 0x11420
000191b6: movw         r1, #0x435
000191ba: stm.w        sp, {r1, r3}
000191be: ldr          r1, [pc, #0xc0] ; 0xd5ee
000191c0: movs         r0, #6
000191c2: ldr          r3, [pc, #0xc0] ; 0x15912
000191c4: str          r4, [sp, #8]
000191c6: add          r1, pc
000191c8: add          r2, pc
000191ca: add          r3, pc
000191cc: blx          #0x4fb8
000191d0: movs         r0, #0
000191d2: b            #0x19266
000191d4: ldr.w        r6, [r1, #0xdc]
000191d8: cbnz         r6, #0x191f4
000191da: ldr          r1, [pc, #0xac] ; 0xd5cc
000191dc: movw         r0, #0x43b
000191e0: ldr          r2, [pc, #0xa8] ; 0x114c1
000191e2: ldr          r3, [pc, #0xac] ; 0x158f0
000191e4: str          r0, [sp]
000191e6: movs         r0, #6
000191e8: add          r1, pc
000191ea: add          r2, pc
000191ec: add          r3, pc
000191ee: blx          #0x4fb8
000191f2: b            #0x191d0
000191f4: str.w        r3, [r1, #0xe4]
000191f8: movs         r5, #0xa
000191fa: str.w        r5, [r1, #0xd8]
000191fe: add.w        r7, r6, #0x10000
00019202: mov          ip, r6
00019204: add.w        r3, r6, #0x4000
00019208: add.w        r5, r6, #0x8000
0001920c: add.w        r4, r6, #0xc000
00019210: adds         r0, #0x10
00019212: add.w        r6, r6, #0x8400
00019216: mov.w        r1, #0x100
0001921a: str          r1, [r7]
0001921c: ldr          r2, [r0, #-0x10]
00019220: adds         r0, #0x10
00019222: ldr.w        r7, [ip]
00019226: ubfx         r1, r2, #0, #0x17
0001922a: add          r1, r7
0001922c: str          r1, [ip], #4
00019230: ldr          r2, [r0, #-0x1c]
00019234: ldr          r7, [r3]
00019236: ubfx         r1, r2, #0, #0x17
0001923a: add          r1, r7
0001923c: str          r1, [r3], #4
00019240: ldr          r2, [r0, #-0x18]
00019244: ldr          r7, [r5]
00019246: ubfx         r1, r2, #0, #0x17
0001924a: add          r1, r7
0001924c: str          r1, [r5], #4
00019250: ldr          r2, [r0, #-0x14]
00019254: ldr          r7, [r4]
00019256: ubfx         r1, r2, #0, #0x17
0001925a: cmp          r5, r6
0001925c: add          r1, r7
0001925e: str          r1, [r4], #4
00019262: bne          #0x1921c
00019264: movs         r0, #1
00019266: add          sp, #0x1c
00019268: pop          {r4, r5, r6, r7, pc}
0001926a: nop          
0001926c: movs         r0, r1
0001926e: movs         r1, r0
00019270: bvs          #0x192b0
00019272: movs         r0, r0
00019274: ssat         r0, #1, r2
00019278: ldr          r2, [r0, r5]
0001927a: movs         r1, r0
0001927c: asrs         r0, r4, #0x10
0001927e: movs         r1, r0
00019280: bpl          #0x19260
00019282: movs         r0, r0
00019284: ldr          r2, [r2, r4]
00019286: movs         r1, r0
00019288: bpl          #0x19224
0001928a: movs         r0, r0
0001928c: asrs         r1, r0, #0x13
0001928e: movs         r1, r0
00019290: ldr          r0, [r6, r3]
00019292: movs         r1, r0
