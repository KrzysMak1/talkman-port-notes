0052b534: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
0052b538: add.w        fp, sp, #0x18
0052b53c: mov          r6, r0
0052b53e: ldr          r5, [r6, #4]
0052b540: movs         r4, #0
0052b542: movs         r7, #0
0052b544: ldrb.w       r3, [r5, #0xd94]
0052b548: cbz          r3, #0x52b584
0052b54a: ldr          r3, [r6]
0052b54c: ldr          r3, [r3, #0x14]
0052b54e: blx          r3
0052b550: mov          r4, r0
0052b552: cbnz         r4, #0x52b59a
0052b554: movs         r3, #0
0052b556: strb.w       r3, [sp]
0052b55a: ldr          r3, [r6, #4]
0052b55c: ldr          r0, [pc, #0x64] ; literal 0x8150000a
0052b55e: mov          r1, sp
0052b560: ldr.w        r2, [r3, #0xd90]
0052b564: bl           #0x43c318
0052b568: mov          r4, r0
0052b56a: cbnz         r4, #0x52b59a
0052b56c: ldrb.w       r3, [sp]
0052b570: mov          r0, r6
0052b572: cmp          r3, #1
0052b574: bne          #0x52b57c
0052b576: bl           #0x52b5c8
0052b57a: b            #0x52b580
0052b57c: bl           #0x52b66c
0052b580: mov          r4, r0
0052b582: b            #0x52b586
0052b584: strb         r7, [r5, #4]
0052b586: cbnz         r4, #0x52b59a
0052b588: mov          r0, r5
0052b58a: bl           #0x52be00
0052b58e: mov          r4, r0
0052b590: cbz          r4, #0x52b59a
0052b592: str.w        r7, [r5, #0xd98]
0052b596: str.w        r7, [r5, #0xe48]
0052b59a: ldr.w        r1, [r5, #0xd90]
0052b59e: movs         r3, #0
0052b5a0: add          r0, sp, #4
0052b5a2: strb.w       r7, [r5, #0xd95]
0052b5a6: strb.w       r7, [r5, #0xd97]
0052b5aa: str          r3, [sp, #4]
0052b5ac: bl           #0x43c2b0
0052b5b0: ldr          r3, [sp, #4]
0052b5b2: ldr          r1, [pc, #0x10] ; literal 0x8150000a
0052b5b4: movs         r2, #0
0052b5b6: mov          r0, r3
0052b5b8: ldr          r3, [r3]
0052b5ba: ldr          r3, [r3, #0xc]
0052b5bc: blx          r3
0052b5be: mov          r0, r4
0052b5c0: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
