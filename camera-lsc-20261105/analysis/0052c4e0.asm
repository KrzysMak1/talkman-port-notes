0052c4e0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0052c4e4: add.w        fp, sp, #0x1c
0052c4e8: sub          sp, #0x1c
0052c4ea: mov          r4, r1
0052c4ec: mov          r6, r2
0052c4ee: mov          r5, r0
0052c4f0: cbnz         r4, #0x52c4f6
0052c4f2: movs         r4, #0x1d
0052c4f4: b            #0x52c5ca
0052c4f6: movw         r3, #0x4208
0052c4fa: adds         r7, r4, r3
0052c4fc: adds         r3, #0x10
0052c4fe: add.w        r8, r4, r3
0052c502: movw         r3, #0x3598
0052c506: add          r3, r5
0052c508: movw         sb, #0x2f98
0052c50c: movw         sl, #0x2998
0052c510: str          r3, [sp, #0x10]
0052c512: str          r3, [sp]
0052c514: add.w        r3, r5, sb
0052c518: add.w        r2, r5, sl
0052c51c: mov          r1, r4
0052c51e: mov          r0, r5
0052c520: bl           #0x52c3d8
0052c524: movw         r1, #0x4204
0052c528: ldrb         r1, [r4, r1]
0052c52a: cbz          r1, #0x52c55c
0052c52c: ldr.w        r4, [r5, #0xd90]
0052c530: add          r1, sp, #0x10
0052c532: mov          r0, r4
0052c534: ldr          r4, [r4]
0052c536: ldr          r4, [r4, #0x3c]
0052c538: blx          r4
0052c53a: mov          r4, r0
0052c53c: cmp          r4, #0
0052c53e: bne          #0x52c5ca
0052c540: ldr          r1, [sp, #0x14]
0052c542: mov          r3, r8
0052c544: mov          r2, r7
0052c546: str          r1, [sp, #0xc]
0052c548: ldrb.w       r1, [sp, #0x10]
0052c54c: mov          r0, r5
0052c54e: str          r6, [sp]
0052c550: strb.w       r1, [sp, #8]
0052c554: add          r1, sp, #8
0052c556: bl           #0x52c5d4
0052c55a: b            #0x52c5b6
0052c55c: ldr.w        r3, [r5, #0xd90]
0052c560: add          r1, sp, #8
0052c562: mov          r0, r3
0052c564: ldr          r3, [r3]
0052c566: ldr.w        r3, [r3, #0x9c]
0052c56a: blx          r3
0052c56c: mov          r4, r0
0052c56e: cbnz         r4, #0x52c5ca
0052c570: ldr.w        r1, [r8, #0xc]
0052c574: ldr          r0, [sp, #8]
0052c576: movs         r4, #0
0052c578: cmp          r0, r1
0052c57a: bgt          #0x52c582
0052c57c: add.w        r2, r5, sb
0052c580: b            #0x52c5bc
0052c582: ldr.w        r2, [r8, #8]
0052c586: cmp          r0, r2
0052c588: bge          #0x52c598
0052c58a: bl           #0x502d7c
0052c58e: mov          r1, r6
0052c590: mov          r0, r5
0052c592: bl           #0x52bfec
0052c596: b            #0x52c5b6
0052c598: ldr          r1, [r7, #8]
0052c59a: cmp          r0, r1
0052c59c: bgt          #0x52c5a4
0052c59e: add.w        r2, r5, sl
0052c5a2: b            #0x52c5bc
0052c5a4: ldr          r2, [r7, #0xc]
0052c5a6: cmp          r0, r2
0052c5a8: bge          #0x52c5ba
0052c5aa: bl           #0x502d7c
0052c5ae: mov          r1, r6
0052c5b0: mov          r0, r5
0052c5b2: bl           #0x52c0e0
0052c5b6: mov          r4, r0
0052c5b8: b            #0x52c5ca
0052c5ba: ldr          r2, [sp, #0x10]
0052c5bc: mov.w        r3, #0x600
0052c5c0: mov.w        r1, r3
0052c5c4: mov          r0, r6
0052c5c6: bl           #0x55ae54
0052c5ca: mov          r0, r4
0052c5cc: add          sp, #0x1c
0052c5ce: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
