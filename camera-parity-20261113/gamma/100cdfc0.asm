100cdfc0: push.w       {r4, r5, fp, lr}
100cdfc4: add.w        fp, sp, #8
100cdfc8: mov          r4, r0
100cdfca: ldr          r0, [r4, #0xc]
100cdfcc: cbz          r0, #0x100cdfda
100cdfce: movw         r3, #0x6010
100cdfd2: movt         r3, #0x1024
100cdfd6: ldr          r3, [r3]
100cdfd8: blx          r3
100cdfda: ldr          r0, [r4, #0x10]
100cdfdc: movs         r5, #0
100cdfde: str          r5, [r4, #0xc]
100cdfe0: cbz          r0, #0x100cdfee
100cdfe2: movw         r3, #0x6010
100cdfe6: movt         r3, #0x1024
100cdfea: ldr          r3, [r3]
100cdfec: blx          r3
100cdfee: ldr          r0, [r4, #0x14]
100cdff0: str          r5, [r4, #0x10]
100cdff2: cbz          r0, #0x100ce000
100cdff4: movw         r3, #0x6010
100cdff8: movt         r3, #0x1024
100cdffc: ldr          r3, [r3]
100cdffe: blx          r3
100ce000: ldr          r0, [r4, #0x18]
100ce002: str          r5, [r4, #0x14]
100ce004: cbz          r0, #0x100ce012
100ce006: movw         r3, #0x6010
100ce00a: movt         r3, #0x1024
100ce00e: ldr          r3, [r3]
100ce010: blx          r3
100ce012: movs         r3, #0
100ce014: str          r5, [r4, #0x18]
100ce016: strd         r3, r3, [r4]
100ce01a: strd         r3, r3, [r4, #8]
100ce01e: strd         r3, r3, [r4, #0x10]
100ce022: str          r3, [r4, #0x18]
100ce024: pop.w        {r4, r5, fp, pc}
