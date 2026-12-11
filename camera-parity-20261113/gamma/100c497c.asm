100c497c: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
100c4980: add.w        fp, sp, #0x18
100c4984: sub          sp, #0x18
100c4986: mov          r7, r1
100c4988: mov          r8, r2
100c498a: mov          sb, r0
100c498c: cbz          r7, #0x100c49fa
100c498e: cbz          r2, #0x100c49fa
100c4990: cbz          r3, #0x100c49fa
100c4992: ldr          r6, [sp, #0x38]
100c4994: cbz          r6, #0x100c49fa
100c4996: cmp          r6, r7
100c4998: blo          #0x100c49fa
100c499a: movs         r2, #0x17
100c499c: str          r2, [r0]
100c499e: movs         r2, #0
100c49a0: strd         r2, r1, [r0, #4]
100c49a4: strd         r8, r3, [r0, #0xc]
100c49a8: bl           #0x100c4a08
100c49ac: movs         r3, #0
100c49ae: mov          r4, sp
100c49b0: strd         r3, r7, [sp]
100c49b4: strd         r6, r3, [sp, #0xc]
100c49b8: str.w        r8, [sp, #8]
100c49bc: ldm.w        r4, {r0, r1, r2, r3}
100c49c0: add.w        r5, sb, #0x14
100c49c4: stm.w        r5, {r0, r1, r2, r3}
100c49c8: ldr          r3, [r4, #0x10]
100c49ca: str          r7, [sp, #4]
100c49cc: str          r6, [sp, #0xc]
100c49ce: str          r3, [r5, #0x10]
100c49d0: mov          r4, sp
100c49d2: mul          r3, r8, r6
100c49d6: add.w        r5, sb, #0x28
100c49da: str          r3, [sp]
100c49dc: lsr.w        r3, r8, #1
100c49e0: str          r3, [sp, #8]
100c49e2: movs         r3, #0
100c49e4: str          r3, [sp, #0x10]
100c49e6: ldm.w        r4, {r0, r1, r2, r3}
100c49ea: stm.w        r5, {r0, r1, r2, r3}
100c49ee: movs         r0, #0
100c49f0: ldr          r3, [r4, #0x10]
100c49f2: str          r3, [r5, #0x10]
100c49f4: add          sp, #0x18
100c49f6: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
100c49fa: ldr          r0, [pc, #8] ; 0xfffffefa
100c49fc: add          sp, #0x18
100c49fe: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
