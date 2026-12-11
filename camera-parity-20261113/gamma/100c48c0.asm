100c48c0: push.w       {r4, r5, r6, r7, fp, lr}
100c48c4: add.w        fp, sp, #0x10
100c48c8: sub          sp, #0x18
100c48ca: mov          r5, r3
100c48cc: mov          r7, r0
100c48ce: cbz          r5, #0x100c4914
100c48d0: ldr          r6, [sp, #0x30]
100c48d2: cbz          r6, #0x100c4914
100c48d4: ldr          r3, [sp, #0x34]
100c48d6: cbz          r3, #0x100c4914
100c48d8: ldr          r4, [sp, #0x38]
100c48da: cbz          r4, #0x100c4914
100c48dc: cmp          r4, r5
100c48de: blo          #0x100c4914
100c48e0: strd         r1, r2, [r7]
100c48e4: strd         r5, r6, [r7, #8]
100c48e8: str          r3, [r7, #0x10]
100c48ea: bl           #0x100c4a08
100c48ee: movs         r3, #0
100c48f0: strd         r4, r3, [sp, #0xc]
100c48f4: mov          r4, sp
100c48f6: strd         r3, r5, [sp]
100c48fa: str          r6, [sp, #8]
100c48fc: ldm.w        r4, {r0, r1, r2, r3}
100c4900: add.w        r5, r7, #0x14
100c4904: stm.w        r5, {r0, r1, r2, r3}
100c4908: movs         r0, #0
100c490a: ldr          r3, [r4, #0x10]
100c490c: str          r3, [r5, #0x10]
100c490e: add          sp, #0x18
100c4910: pop.w        {r4, r5, r6, r7, fp, pc}
100c4914: ldr          r0, [pc, #4] ; 0xfffffefa
100c4916: add          sp, #0x18
100c4918: pop.w        {r4, r5, r6, r7, fp, pc}
