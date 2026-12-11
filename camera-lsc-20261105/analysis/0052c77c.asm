0052c77c: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
0052c780: add.w        fp, sp, #0x18
0052c784: ldr.w        lr, [r0, #4]
0052c788: mov          r8, r1
0052c78a: mov          r5, r1
0052c78c: mov          r4, lr
0052c78e: movs         r6, #0xff
0052c790: mov.w        sb, #0x800
0052c794: movw         r0, #0x7ff
0052c798: movw         r7, #0x1e18
0052c79c: ldrh         r2, [r5], #2
0052c7a0: ldrh         r3, [r5]
0052c7a2: subs         r3, r3, r2
0052c7a4: cmn.w        r3, sb
0052c7a8: bge          #0x52c7ac
0052c7aa: ldr          r3, [pc, #0xdc] ; literal 0xfffff800
0052c7ac: cmp          r3, r0
0052c7ae: it           gt
0052c7b0: movgt        r3, r0
0052c7b2: add.w        r3, r2, r3, lsl #12
0052c7b6: str          r3, [r4, r7]
0052c7b8: adds         r4, r4, #4
0052c7ba: subs         r6, r6, #1
0052c7bc: bne          #0x52c79c
0052c7be: mov          r1, lr
0052c7c0: mov          r2, r8
0052c7c2: movs         r4, #0xff
0052c7c4: movw         r5, #0x1618
0052c7c8: ldrh.w       r6, [r2, #0x200]
0052c7cc: ldrh.w       r3, [r2, #0x202]
0052c7d0: subs         r3, r3, r6
0052c7d2: cmn.w        r3, sb
0052c7d6: bge          #0x52c7da
0052c7d8: ldr          r3, [pc, #0xac] ; literal 0xfffff800
0052c7da: cmp          r3, r0
0052c7dc: it           gt
0052c7de: movgt        r3, r0
0052c7e0: add.w        r3, r6, r3, lsl #12
0052c7e4: str          r3, [r1, r5]
0052c7e6: adds         r1, r1, #4
0052c7e8: adds         r2, r2, #2
0052c7ea: subs         r4, r4, #1
0052c7ec: bne          #0x52c7c8
0052c7ee: mov          r1, lr
0052c7f0: mov          r2, r8
0052c7f2: movs         r4, #0xff
0052c7f4: movw         r5, #0x1a18
0052c7f8: ldrh.w       r6, [r2, #0x400]
0052c7fc: ldrh.w       r3, [r2, #0x402]
0052c800: subs         r3, r3, r6
0052c802: cmn.w        r3, sb
0052c806: bge          #0x52c80a
0052c808: ldr          r3, [pc, #0x7c] ; literal 0xfffff800
0052c80a: cmp          r3, r0
0052c80c: it           gt
0052c80e: movgt        r3, r0
0052c810: add.w        r3, r6, r3, lsl #12
0052c814: str          r3, [r1, r5]
0052c816: adds         r1, r1, #4
0052c818: adds         r2, r2, #2
0052c81a: subs         r4, r4, #1
0052c81c: bne          #0x52c7f8
0052c81e: ldrh.w       r2, [r8, #0x1fe]
0052c822: rsb.w        r3, r2, #0x1000
0052c826: cmn.w        r3, sb
0052c82a: bge          #0x52c82e
0052c82c: ldr          r3, [pc, #0x58] ; literal 0xfffff800
0052c82e: cmp          r3, r0
0052c830: it           gt
0052c832: movgt        r3, r0
0052c834: add.w        r2, r2, r3, lsl #12
0052c838: movw         r3, #0x2214
0052c83c: str.w        r2, [lr, r3]
0052c840: ldrh.w       r2, [r8, #0x3fe]
0052c844: rsb.w        r3, r2, #0x1000
0052c848: cmn.w        r3, sb
0052c84c: bge          #0x52c850
0052c84e: ldr          r3, [pc, #0x38] ; literal 0xfffff800
0052c850: cmp          r3, r0
0052c852: it           gt
0052c854: movgt        r3, r0
0052c856: add.w        r2, r2, r3, lsl #12
0052c85a: movw         r3, #0x1a14
0052c85e: str.w        r2, [lr, r3]
0052c862: ldrh.w       r2, [r8, #0x5fe]
0052c866: rsb.w        r3, r2, #0x1000
0052c86a: cmn.w        r3, sb
0052c86e: bge          #0x52c872
0052c870: ldr          r3, [pc, #0x14] ; literal 0xfffff800
0052c872: cmp          r3, r0
0052c874: it           gt
0052c876: movgt        r3, r0
0052c878: add.w        r2, r2, r3, lsl #12
0052c87c: movw         r3, #0x1e14
0052c880: str.w        r2, [lr, r3]
0052c884: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
