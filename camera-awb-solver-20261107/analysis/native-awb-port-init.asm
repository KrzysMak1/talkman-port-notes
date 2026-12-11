0001524c: ldr          r3, [pc, #0x100]
0001524e: push.w       {r4, r5, r6, r7, r8, sb, lr}
00015252: sub          sp, #0x1c
00015254: add          r3, pc
00015256: ldr          r3, [r3]
00015258: mov          sb, r1
0001525a: mov          r6, r0
0001525c: mov          r8, r3
0001525e: ldr          r2, [r3]
00015260: str          r2, [sp, #0x14]
00015262: cbnz         r0, #0x15268
00015264: movs         r5, #0
00015266: b            #0x15338
00015268: ldr          r1, [pc, #0xe8]
0001526a: ldr          r0, [r0, #0x10]
0001526c: add          r1, pc
0001526e: blx          #0x5028
00015272: mov          r5, r0
00015274: cmp          r0, #0
00015276: bne          #0x15264
00015278: movw         r0, #0x77dc
0001527c: blx          #0x4f68
00015280: mov          r4, r0
00015282: cmp          r0, #0
00015284: beq          #0x15264
00015286: movw         r2, #0x77dc
0001528a: mov          r1, r5
0001528c: add.w        r7, r4, #0x10
00015290: blx          #0x5040
00015294: mov          r1, r5
00015296: mov          r0, r7
00015298: blx          #0x4f74
0001529c: add.w        r0, r4, #0x2c80
000152a0: adds         r0, #0x3c
000152a2: blx          #0x5580
000152a6: str          r0, [r4, #0x14]
000152a8: cbnz         r0, #0x152b8
000152aa: mov          r0, r7
000152ac: blx          #0x4fa4
000152b0: mov          r0, r4
000152b2: blx          #0x4f14
000152b6: b            #0x15338
000152b8: ldr.w        r0, [sb]
000152bc: movw         ip, #0x2ce0
000152c0: str          r5, [r4, #8]
000152c2: movw         lr, #0x2ce4
000152c6: str          r0, [r4]
000152c8: movw         r1, #0x2cdc
000152cc: movw         sb, #0x2ce8
000152d0: movw         r3, #0x48a0
000152d4: strb         r5, [r4, r1]
000152d6: movw         r2, #0x48a2
000152da: str.w        r5, [r4, ip]
000152de: movs         r7, #1
000152e0: str.w        r5, [r4, lr]
000152e4: add.w        r0, r4, #0x2cc0
000152e8: str.w        r5, [r4, sb]
000152ec: mov.w        sb, #0x18
000152f0: strb         r7, [r4, r3]
000152f2: mov          r1, r5
000152f4: strb         r7, [r4, r2]
000152f6: movs         r5, #2
000152f8: mov          r2, sb
000152fa: adds         r0, #0x30
000152fc: blx          #0x5040
00015300: str          r4, [r6, #0x3c]
00015302: str          r5, [r6, #0x34]
00015304: ldr          r4, [pc, #0x50]
00015306: ldr          r0, [pc, #0x54]
00015308: ldr          r1, [pc, #0x54]
0001530a: ldr          r3, [pc, #0x58]
0001530c: ldr          r2, [pc, #0x58]
0001530e: ldr          r5, [pc, #0x5c]
00015310: add          r0, pc
00015312: add          r1, pc
00015314: add          r3, pc
00015316: add          r2, pc
00015318: add          r5, pc
0001531a: add          r4, pc
0001531c: str          r0, [r6, #0x48]
0001531e: mov          r0, r6
00015320: str          r1, [r6, #0x4c]
00015322: add          r1, sp, #4
00015324: str          r5, [r6, #0x58]
00015326: mov          r5, r7
00015328: str          r4, [r6, #0x40]
0001532a: str          r3, [r6, #0x50]
0001532c: str          r2, [r6, #0x54]
0001532e: str          r7, [sp, #4]
00015330: str.w        sb, [sp, #8]
00015334: bl           #0x131dc
00015338: ldr          r6, [sp, #0x14]
0001533a: mov          r0, r5
0001533c: ldr.w        r7, [r8]
00015340: cmp          r6, r7
00015342: beq          #0x15348
00015344: blx          #0x4ee4
00015348: add          sp, #0x1c
0001534a: pop.w        {r4, r5, r6, r7, r8, sb, pc}
0001534e: nop          
00015350: ldrb         r0, [r4, #3]
00015352: movs         r2, r0
00015354: bmi          #0x15298
00015356: movs         r1, r0
00015358: bl           #0x20135a
0001535c: ble          #0x1529a